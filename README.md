# solution-bootstrapper-cli
A command-line tool for bootstrapping solutions.

Published by Onyx Open Labs under the [MIT License](LICENSE).
Current app version: **1.0.0** ([changelog](CHANGELOG.md)). <!-- x-release-please-version -->
[Onyx Open Labs on GitHub](https://github.com/onyx-open-labs).

The bootstrapper displays the Onyx welcome and offers to create the standard repository
folders in the current working directory.

## Run

See the [repository user guide](docs/user-guide.md) for help choosing a target directory,
troubleshooting a run, and managing diagnostic logs. The GitHub Wiki [User Guide](https://github.com/onyx-open-labs/solution-bootstrapper-cli/wiki/User-Guide)
currently identifies the 0.4.0 source revision.

Use an interactive Windows console or the VS Code PowerShell extension terminal with Windows PowerShell 5.1 or PowerShell 7.
Both automated harnesses have passed on Windows PowerShell 5.1 and PowerShell 7.
See the [validation record](specs/002-console-logging/validation.md) for terminal checks
and host limitations. No installation, build, restore, credentials, configuration or
administrator permissions are required.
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

Press Enter to finish, or enter `y` or `yes` to initialize the current directory. To scaffold a different
repository, change to its directory and call the script by its full path. The initializer adds missing
folders and generates `docs/repository-structure.md`, which explains the layout and optional folders.
Existing files are preserved, and the guide is the only scaffold file. A path conflict or write failure
reports an error. Correct the destination and rerun to fill missing items.

Submitted text is retained only when logging is enabled. The prompt waits without a timeout.
Use a terminal wide enough for the banner. Scaffolding runs offline. [Standard .NET Repository Structure](https://onyxdigital.atlassian.net/wiki/x/C4C6m)

Redirected stdin and hosts without usable console input (including ISE) are unsupported.
Input failures emit a JSON diagnostic to stderr and a terminating script error; a separate
`-File` process exits unsuccessfully. Normal completion exits 0. Call-operator invocation
leaves the existing shell running. Dot-sourcing is unsupported; Ctrl+C uses host cancellation.

## Optional debugging log

Version 0.3.0 adds an independent plain-text log for human troubleshooting:

```powershell
& .\src\Start-SolutionBootstrapper.ps1 -EnableTextLogging
# Write both formats:
& .\src\Start-SolutionBootstrapper.ps1 -EnableLogging -EnableTextLogging
# Explicitly disable text recording:
& .\src\Start-SolutionBootstrapper.ps1 -EnableTextLogging:$false
```

Text recording appends UTF-8 to `Start-SolutionBootstrapper.txt.log` beside the script.
Each line starts with local time, its UTC offset (using the computer's configured time zone and daylight-saving rules), and severity, for example
`09:15:01 +11:00 INFO Solution Bootstrapper started.` Levels include `INFO`, `WARN` and `ERROR`.
Multiline content gets a prefix on every line; input is labelled `Input:`. Error diagnostics
use readable messages. Both formats exclude the decorative banner and apply the same
redaction, access and retention guidance below. Both switches default to false. Each file
stops recording independently after its first failure and emits one safe stderr warning.
Existing JSON behavior and schema are preserved; no migration is required.

```powershell
& .\src\Start-SolutionBootstrapper.ps1 -EnableLogging
# Explicitly disabled (call-operator syntax works on Windows PowerShell 5.1):
& .\src\Start-SolutionBootstrapper.ps1 -EnableLogging:$false
# Separate process, enabled:
powershell.exe -NoProfile -File .\src\Start-SolutionBootstrapper.ps1 -EnableLogging
```

Omit either switch or pass it as `:$false` with the call operator to disable its file.
For a separate `-File` launch, omit the switch to disable recording. With JSON enabled,
console output (excluding the decorative ASCII header) and submitted
input are appended as structured JSON lines to `Start-SolutionBootstrapper.log` beside the
executed script (`src/` for this checkout), regardless of the working folder. Existing bytes
are preserved. Each session has its own identifier and a completion event after normal input.
Keystrokes, unrelated terminal activity and host-generated error decorations are not captured.

Do not enter secrets or personal data in free text while logging is enabled. Designated
sensitive interactions are recorded as `[REDACTED]`; the current acknowledgement is ordinary
free text and there is no automatic secret detection. Both files inherit folder access
permissions. Operators control access, sharing, backups and retention. Both logs grow without
automatic rotation. Delete either file between runs when no longer needed. Run only one session at a time.

If both enabled files fail, each emits one warning. Check folder access and free space before a new enabled run.
An incomplete or partially written session can remain after failure or cancellation; previous
records are preserved. See the [logging contract](specs/002-console-logging/contracts/console-logging.md).

Version 0.2.0 adds the optional logging switch and file format. Invocation without the switch
keeps the prior behavior apart from the displayed version. Rolling back to the prior script
does not read or rewrite retained logs; manage those files separately. No data migration is required.

## Validate and contribute

```powershell
powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1
powershell.exe -NoProfile -File .\tests\Test-ConsoleLogging.ps1
# Also validate with PowerShell 7 where installed:
pwsh -NoProfile -File .\tests\Test-WelcomeScript.ps1
pwsh -NoProfile -File .\tests\Test-ConsoleLogging.ps1
```

The harness checks parsing, exact display/order, bounded redirected-input failure and
structured diagnostics. Real terminal checks are described in the
[validation guide](specs/001-welcome-script/quickstart.md). See
[recorded evidence and limitations](specs/001-welcome-script/validation.md).
The logging harness uses isolated files and a controlled host for successful input, plus real
processes for redirected-input failures. Its validation guide and evidence are in
[logging quickstart](specs/002-console-logging/quickstart.md) and
[logging validation](specs/002-console-logging/validation.md). `tests/ConsoleLoggingHost.cs`
is a test-only host adapter compiled in memory by the built-in `Add-Type` command.

Production code is in `src/`, the native harness in `tests/`, feature artifacts in `specs/`,
and engineering guidance in `docs/standards/`. Read [AGENTS.md](AGENTS.md) and the
[baseline decision](docs/decisions/welcome-script.md) before contributing. Keep changes
focused and include relevant verification. Ownership and maintenance: Onyx Open Labs.
For development stages with automatic Codex model selection, use the
[Onyx workflow runner](.specify/workflows/onyx-development/README.md).
See [release automation](docs/operations/releases.md) for the GitHub release process.
Keep LICENSE with redistributed source.
