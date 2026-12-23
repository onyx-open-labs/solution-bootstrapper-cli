# solution-bootstrapper-cli
A command-line tool for bootstrapping solutions.

Published by Onyx Open Labs under the [MIT License](LICENSE).
Current app version: **0.1.0** (semantic versioning; independent of engineering standards versions).
[Onyx Open Labs on GitHub](https://github.com/onyx-open-labs).

The current feature displays the Onyx ASCII banner, publisher and licence information,
organisation URL and welcome message, then waits for Enter. Solution generation is not yet implemented.

## Run

Use an interactive Windows console or the VS Code PowerShell extension terminal with Windows PowerShell 5.1 or PowerShell 7.
PowerShell 5.1 is verified locally; the user confirmed the VS Code input fix works.
PowerShell 7 automated validation remains unverified locally. No installation,
build, restore, credentials, configuration or administrator permissions are required.
Use your existing execution policy; these commands do not change it.

From the repository root:

```powershell
& .\src\Start-SolutionBootstrapper.ps1
```

Or launch a separate process using the runtime you have installed:

```powershell
powershell.exe -NoProfile -File .\src\Start-SolutionBootstrapper.ps1
# With PowerShell 7 installed:
pwsh -NoProfile -File .\src\Start-SolutionBootstrapper.ps1
```

Press Enter to finish. Text before Enter is ignored. There is no automatic timeout.
Use a terminal wide enough for the banner. The script does not open a new window,
create solutions, access the network, launch a browser or modify files or configuration.

Redirected stdin and hosts without usable console input (including ISE) are unsupported.
Input failures emit a JSON diagnostic to stderr and a terminating script error; a separate
`-File` process exits unsuccessfully. Normal completion exits 0. Call-operator invocation
leaves the existing shell running. Dot-sourcing is unsupported; Ctrl+C uses host cancellation.

## Validate and contribute

```powershell
powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1
# Also validate with PowerShell 7 where installed:
pwsh -NoProfile -File .\tests\Test-WelcomeScript.ps1
```

The harness checks parsing, exact display/order, bounded redirected-input failure and
structured diagnostics. Real terminal checks are described in the
[validation guide](specs/001-welcome-script/quickstart.md). See
[recorded evidence and limitations](specs/001-welcome-script/validation.md).

Production code is in `src/`, the native harness in `tests/`, feature artifacts in `specs/`,
and engineering guidance in `docs/standards/`. Read [AGENTS.md](AGENTS.md) and the
[baseline decision](docs/decisions/welcome-script.md) before contributing. Keep changes
focused and include relevant verification. Ownership and maintenance: Onyx Open Labs.
There are no hosted services or deployment steps for this feature; publishing and release
packaging are outside its scope. Keep LICENSE with redistributed source.
