This guide covers Solution Bootstrapper **0.4.0**. Download or inspect the script at
the [source revision for version 0.4.0](https://github.com/onyx-open-labs/solution-bootstrapper-cli/blob/450aec37728ccd96ee63623a7da2be9990c8329a/src/Start-SolutionBootstrapper.ps1).
The welcome displays the app version when you run it.

## Run the bootstrapper

The bootstrapper displays a welcome and offers to create standard repository
folders and a Markdown guide in your current directory. It runs offline.

Use Windows with Windows PowerShell 5.1 or PowerShell 7 in an interactive Windows
console or the VS Code PowerShell extension terminal. Keep a local copy of the
script and choose an existing filesystem directory you can write to. Use your
existing PowerShell execution policy. The script needs no build, configuration,
credentials or administrator permissions.

In your PowerShell terminal, replace the example paths with your destination and
the full path to your copy of the script.

```powershell
Set-Location -LiteralPath 'C:\Work\My Repository'
Get-Location
$scriptPath = 'C:\Tools\solution-bootstrapper-cli\src\Start-SolutionBootstrapper.ps1'
& $scriptPath
```

`Get-Location` shows the directory the bootstrapper will initialize if you confirm.
Check it before launching. To start a separate process, use the command for your
installed runtime from an interactive Windows console after selecting the
directory and setting `$scriptPath`.

```powershell
# Windows PowerShell 5.1
powershell.exe -NoProfile -File $scriptPath

# PowerShell 7
pwsh -NoProfile -File $scriptPath
```

At `Initialize the standard repository folders in the current directory? [y/N]`:

- Press **Enter** to exit. With logging off, the target stays untouched.
- Type **yes** or **y** and press **Enter** to initialize the target. Other
  responses exit without creating the scaffold. The prompt waits for Enter.

A successful initialization reports `Repository folders are ready. See docs/repository-structure.md.`
The resulting layout includes these paths.

```text
.github/
  workflows/
docs/
  api/
  architecture/
  decisions/
  design/
  operations/
  standards/
  repository-structure.md
build/
deploy/
src/
tests/
```

The bootstrapper adds missing directories and creates `docs/repository-structure.md`
if needed. The guide explains the layout and optional folders. Existing files,
including an existing regular guide, are preserved when you run the script again.

## Troubleshoot a run

| What you see | How to recover |
| --- | --- |
| `Unable to read acknowledgement` or `bootstrapper.input.failed` | Open an interactive Windows console or the VS Code PowerShell extension terminal. Launch there without piping or redirecting input. Windows PowerShell ISE cannot supply the required input. |
| `Unable to initialize standard repository folders` or `bootstrapper.scaffold.failed`, with a file or link where the scaffold needs a directory, or a directory or link at the guide path | Compare your target with the layout above. Choose a different target or move the conflicting item aside if it is safe to do so. The bootstrapper checks for these conflicts before writing scaffold items. |
| The same initialization error in a target with clear scaffold paths | Check that the target is a writable Windows filesystem directory with enough free space. Choose a writable target or resolve the write failure with the directory owner. |

After correcting a scaffold failure, check the current directory and launch again
with `yes`. A write failure can leave directories from the interrupted attempt.
A corrected run adds the missing items and preserves existing files. A separate
`-File` process exits with a nonzero status on failure.

## Manage diagnostic logs

Logging is off by default. To diagnose a run, use either switch with the same
`$scriptPath` from the run instructions. Each example enables one format.

```powershell
& $scriptPath -EnableLogging
& $scriptPath -EnableTextLogging
```

| Switch | File beside the executed script | What it retains |
| --- | --- | --- |
| `-EnableLogging` | `Start-SolutionBootstrapper.log` | One JSON object per line, with session identifiers, timestamps, script output and diagnostics, and the submitted response. |
| `-EnableTextLogging` | `Start-SolutionBootstrapper.txt.log` | Readable script output and diagnostics with local time, UTC offset and severity. The submitted response appears after `Input:`. |

Look in the script folder even when your target is elsewhere. You can combine the
switches to append to both files. Omit both switches to turn logging off on your
next run. The decorative banner and unrelated terminal activity are excluded
from both formats.

Use synthetic text when testing. Either file can retain the acknowledgement
exactly as submitted, so avoid entering secrets or personal information. The
logs inherit access permissions from the script folder. Keep that folder
accessible only to the people who need it. Review the entire file before sharing
and share only the necessary, redacted excerpt. Keep the logs out of source control.

Both files grow as records are appended. Run one session at a time. Between
runs, delete either log from the script folder when you no longer need it.

If you see `Console logging is unavailable or incomplete for this run`, check write
access and free space beside the script before enabling logging again. The failed
file stops recording for that run and can contain a partial record. The prompt,
scaffold and any healthy log continue independently.
