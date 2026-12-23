# Repository guidance

Read the [constitution](.specify/memory/constitution.md) and applicable
[Onyx standards](docs/standards/README.md) before making changes. Use the
[standards procedure](.agents/skills/onyx-standards/SKILL.md) and retain policy in those documents.

The [welcome script decision](docs/decisions/welcome-script.md) defines the runtime and layout.
Run from the repository root with `& .\src\Start-SolutionBootstrapper.ps1`.
Validate with `powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1`;
also use `pwsh -NoProfile -File .\tests\Test-WelcomeScript.ps1` where installed.
Record real terminal checks using [quickstart](specs/001-welcome-script/quickstart.md).
Do not change execution policy or install dependencies as a side effect of verification.
Keep changes focused and report blocked or unexecuted checks accurately.
