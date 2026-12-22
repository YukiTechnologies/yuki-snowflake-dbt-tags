# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.3.3] - 2026-12-18

### Fixed
- `set_query_tag` and `unset_query_tag` now escape backslashes and apostrophes in the `ALTER SESSION` literal. Before, Snowflake consumed the backslashes in escaped JSON quotes (storing invalid JSON), and an apostrophe failed the model.

## [0.3.2] - 2026-08-05

### Fixed
- `extra` is now annotated as `dict[string, any]` in `macros/schema.yml`. dbt's macro-argument validator accepts `dict` only with its two type parameters, so bare `dict` made every parse of a consuming project emit `Argument extra in the yaml for macro set_query_tag has an invalid type.` (and the same for `build_query_tag` since 0.3.1). Annotation only; no macro behavior changes.

## [0.3.1] - 2026-06-08

### Added
- New `build_query_tag(extra={})` macro that returns the merged query tag (`{"query_tag": ..., "original_query_tag": ...}`) **without** executing `ALTER SESSION`. Lets projects compose Yuki's tags with another query-tagging package in a single `ALTER SESSION` while keeping Yuki authoritative over `PseudoWarehouse` parsing/stripping. `set_query_tag` now delegates to it; its behavior is unchanged.
- README: new "Composing With Another Query-Tagging Package" section documenting the single-`ALTER SESSION` chaining pattern via `build_query_tag`.

## [0.3.0] - 2026-06-07

### Added
- Query tags now include `dbt_cloud_project_id` and `dbt_cloud_environment_name` when the corresponding `DBT_CLOUD_PROJECT_ID` / `DBT_CLOUD_ENVIRONMENT_NAME` environment variables are set (automatic in dbt Cloud deployment runs). Enables cost filtering and breakdown by dbt Cloud project and environment.

## [0.2.6] - 2026-02-17

### Changed
- `DBT_JOB_NAME` is no longer mandatory. Falls back to `DBT_CLOUD_JOB_ID` (automatic in dbt Cloud), then `UNNAMED_JOB`.
- Simplified integration test models to be more focused and minimal
- Streamlined CI workflow configuration following best practices from established dbt packages
- Removed unnecessary complexity from test SQL models

### Removed
- Removed SQLFluff configuration from pre-commit hooks
- Simplified linting setup since package contains minimal SQL files

## [0.2.5] - 2025-09-08

### Improved
- Streamlined project to minimal dbt Hub package structure
- Updated pre-commit configuration with latest SQLFluff version
- Improved GitHub Actions workflow syntax and reliability
- Simplified package structure removing non-essential files

### Fixed
- Fixed SQLFluff deprecated option errors in pre-commit hooks
- Corrected GitHub Actions workflow trigger syntax
- Removed redundant files and configurations

### Removed
- Removed examples/ folder for minimal package structure
- Removed complex development tooling files
- Removed tests/ and models/ directories (not needed for macro packages)
- Simplified configuration to focus on core functionality

## [0.2.3] - 2025-09-08

### Added
- Comprehensive GitHub Actions for automated testing
- Pre-commit hooks for code quality
- SQLFluff configuration for SQL linting
- Integration tests with proper structure
- Macro documentation using schema.yml
- Contributing guidelines
- Manual testing documentation and examples
- Version consistency checking script

### Changed
- Updated documentation with testing instructions
- Improved macro error handling
- Enhanced README with compatibility information

### Fixed
- dbt parse errors by removing deprecated `{% docs %}` blocks
- Test file syntax issues
- Package structure for dbt Hub compliance

### Technical
- Added `.github/workflows/` for CI/CD
- Added `.pre-commit-config.yaml` for code quality
- Added `.sqlfluff` for SQL formatting
- Added `macros/schema.yml` for proper documentation
- Added `scripts/check-version.sh` for release validation

## [0.2.2] - Previous Release
### Added
- Basic query tagging functionality
- Environment variable support
- Target name tracking

## [0.2.1] - Previous Release
### Added
- Initial package structure
- Core macros for query tagging

## [0.2.0] - Previous Release
### Added
- First public release
- Basic query tagging for Snowflake
