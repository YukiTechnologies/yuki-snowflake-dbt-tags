{% macro set_query_tag(extra = {}) -%}
  {{ return(adapter.dispatch('set_query_tag', 'yuki_snowflake_dbt_tags')(extra=extra)) }}
{%- endmacro %}

{# Builds the query tag WITHOUT touching the session, so callers can compose it
   with other tagging packages and run a single `ALTER SESSION`. Returns a mapping
   with `query_tag` (the merged tag dict) and `original_query_tag` (the value to
   restore afterwards, with any Yuki PseudoWarehouse prefix already stripped). #}
{% macro build_query_tag(extra = {}) -%}
  {{ return(adapter.dispatch('build_query_tag', 'yuki_snowflake_dbt_tags')(extra=extra)) }}
{%- endmacro %}

{% macro default__build_query_tag(extra = {}) -%}
  {% set original_query_tag = get_current_query_tag() %}
  {% set clean_original_query_tag = '' %}
  {% set clean_original_query_tag_parsed = {} %}

  {% if original_query_tag %}
    {% set clean_original_query_tag = modules.re.sub('^(\\{[^}]*"PseudoWarehouse"[^}]*\\})(;;(.*))?$', '\\3', original_query_tag) or '{}' %}
  {% endif %}

  {% if clean_original_query_tag %}
    {% if fromjson(clean_original_query_tag) is mapping %}
      {% set clean_original_query_tag_parsed = fromjson(clean_original_query_tag) %}
    {% endif %}
  {% endif %}

  {# Get model level query tags #}
  {% set query_tag = config.get('query_tag', default={}) %}

  {% if query_tag is not mapping %}
  {% do log("yuki-snowflake-dbt-tags warning: the query_tag config value of '{}' is not a mapping type, so is being ignored. If you'd like to add additional query tag information, use a mapping type instead, or remove it to avoid this message.".format(query_tag), True) %}
  {% set query_tag = {} %} {# If the user has set the query tag config as a non mapping type, start fresh #}
  {% endif %}

  {# Add user session level and extra query tags #}
  {% do query_tag.update(clean_original_query_tag_parsed) %}
  {% do query_tag.update(extra) %}

  {# Resolve dbt job name: DBT_JOB_NAME -> DBT_CLOUD_JOB_ID -> UNNAMED_JOB #}
  {% set dbt_job_name = env_var('DBT_JOB_NAME', env_var('DBT_CLOUD_JOB_ID', 'UNNAMED_JOB')) %}

  {# Add Yuki query tags #}
  {% do query_tag.update({
    "dbt_job": dbt_job_name,
    "dbt_model": model.name,
    "dbt_enabled": env_var("DBT_YUKI_ENABLED", "true") | lower == "true",
    "dbt_target": target.name,
    "invocation_id": invocation_id,
    "run_cmd": flags.WHICH,
    "resource_type": model.resource_type,
  }) %}

  {# Add dbt Cloud context when available (set automatically in dbt Cloud runs) #}
  {% set dbt_cloud_project_id = env_var('DBT_CLOUD_PROJECT_ID', '') %}
  {% if dbt_cloud_project_id %}
    {% do query_tag.update({"dbt_cloud_project_id": dbt_cloud_project_id}) %}
  {% endif %}

  {% set dbt_cloud_environment_name = env_var('DBT_CLOUD_ENVIRONMENT_NAME', '') %}
  {% if dbt_cloud_environment_name %}
    {% do query_tag.update({"dbt_cloud_environment_name": dbt_cloud_environment_name}) %}
  {% endif %}

  {# Set full_refresh and materialization query tag for models only (not tests, seeds, etc.) #}
  {% if model.resource_type == 'model' %}
    {%- do query_tag.update(
      full_refresh=not is_incremental(),
      materialization=model.config.materialized
    ) -%}
  {% endif %}

  {{ return({"query_tag": query_tag, "original_query_tag": clean_original_query_tag}) }}
{% endmacro %}

{% macro default__set_query_tag(extra = {}) -%}
  {% set built = yuki_snowflake_dbt_tags.build_query_tag(extra=extra) %}
  {% set query_tag_json = tojson(built["query_tag"]) %}
  {{ log("Setting query_tag to '" ~ query_tag_json ~ "'. Will reset to '" ~ built["original_query_tag"] ~ "' after materialization.") }}
  {# Snowflake string literals treat backslash as an escape: double backslashes, then quotes, so the stored tag stays valid JSON. #}
  {% do run_query("alter session set query_tag = '{}'".format(query_tag_json | replace("\\", "\\\\") | replace("'", "''"))) %}
  {{ return(built["original_query_tag"])}}
{% endmacro %}

{% macro unset_query_tag(original_query_tag) -%}
  {{ return(adapter.dispatch('unset_query_tag', 'yuki_snowflake_dbt_tags')(original_query_tag)) }}
{%- endmacro %}

{% macro default__unset_query_tag(original_query_tag) -%}
  {% if original_query_tag %}
    {{ log("Resetting query_tag to '" ~ original_query_tag ~ "'.") }}
    {% do run_query("alter session set query_tag = '{}'".format(original_query_tag | replace("\\", "\\\\") | replace("'", "''"))) %}
  {% else %}
    {{ log("No original query_tag, unsetting parameter.") }}
    {% do run_query("alter session unset query_tag") %}
  {% endif %}
{% endmacro %}
