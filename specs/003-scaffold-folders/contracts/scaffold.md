# Scaffold Console Contract

Run `Start-SolutionBootstrapper.ps1` from the target Windows filesystem directory in a supported interactive host. After the welcome, the prompt reads `Initialize the standard repository folders in the current directory? [y/N]`. The affirmative values are `y` and `yes`, ignoring case and surrounding whitespace. Other responses exit normally. Input failures retain the [welcome contract](../../001-welcome-script/contracts/console.md).

The common directories are `.github/workflows`, `docs/architecture`, `docs/design`, `docs/decisions`, `docs/operations`, `docs/api`, `docs/standards`, `src`, `tests`, `build`, and `deploy`, including their parents. The sole generated file is UTF-8 Markdown at `docs/repository-structure.md`. Success reports the relative path. An existing regular guide is preserved.

A scaffold failure writes a safe structured `bootstrapper.scaffold.failed` diagnostic to stderr and terminates the script, leaving the calling shell usable. Known path conflicts are detected before changes. After a partial operation, correct the failure and rerun to fill missing items. Logging remains independently opt-in and uses its existing destinations and formats.
