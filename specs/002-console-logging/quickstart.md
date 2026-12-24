# Validate console logging

Run from the repository root on Windows as an ordinary user under the existing
execution policy. Use Windows PowerShell 5.1 and repeat with PowerShell 7 where
installed. No build, restore, installation or network access is needed.
Use **synthetic, non-sensitive input only**. Review the
[contract](contracts/console-logging.md) and [model](data-model.md).

## Automated checks

```powershell
powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1
powershell.exe -NoProfile -File .\tests\Test-ConsoleLogging.ps1
pwsh -NoProfile -File .\tests\Test-WelcomeScript.ps1
pwsh -NoProfile -File .\tests\Test-ConsoleLogging.ps1
```

Expect exit 0 from each harness. The welcome harness checks exact output and
safe failure within five seconds for redirected stdin with and without a newline.
The logging harness uses isolated copies, real child processes and a controlled
host compiled in memory from `tests/ConsoleLoggingHost.cs` with `Add-Type`.

| Acceptance | Evidence to inspect |
| --- | --- |
| SC-001, SC-005 | Ordered JSON, matching output apart from the banner, empty and Unicode content, multiline handling, redacted input and warning sentinels absent from the file, no completion on cancellation or EOF. |
| SC-002 | Omitted and false JSON switch with absent and seeded file. No creation or change to bytes, modification time or display. |
| SC-003 | Two distinct starts beside the copied script with identical seeded prefix, including foreign and incomplete tails. |
| SC-004 | Directory obstruction, exclusive lock and injected failures. One warning, no resumed recording after access returns, unchanged interaction and recovery on a new run. |
| 0.3.0 compatibility | Text alone and together with JSON, local time and offset, severity, redaction, multiline prefixes and continued JSON completion when text fails. |

Do not infer real terminal behavior, power-loss durability or successful disk
exhaustion tests from these results.

## Real terminal checks

Follow the [welcome quickstart](../001-welcome-script/quickstart.md) for default
behavior, supported hosts and unsupported-host checks. Repeat interactive checks
in ConsoleHost and the VS Code PowerShell extension host where available.
The controlled host and piped input cannot establish keyboard behavior.

Create a fresh folder for each test series. Keep the same shell throughout.
Run interactive commands individually so the next line is never submitted as
input. Leave existing source-directory histories alone.

```powershell
$PSVersionTable.PSVersion
$Host.Name
$folder = Join-Path $PWD.Path ('tmp-console-check-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $folder -ErrorAction Stop
Copy-Item -LiteralPath .\src\Start-SolutionBootstrapper.ps1, .\LICENSE -Destination $folder -ErrorAction Stop
$entry = Join-Path $folder 'Start-SolutionBootstrapper.ps1'
$json = Join-Path $folder 'Start-SolutionBootstrapper.log'
$text = Join-Path $folder 'Start-SolutionBootstrapper.txt.log'
& $entry
& $entry -EnableLogging:$false -EnableTextLogging:$false
Get-ChildItem -LiteralPath $folder -Filter '*.log'
```

Press Enter for each invocation. Expect identical welcomes and zero files
matching the filter. Next, enable JSON from outside the script directory.

```powershell
& $entry -EnableLogging
$events = @(Get-Content -LiteralPath $json -Encoding UTF8 | ForEach-Object { $_ | ConvertFrom-Json })
$events.Count
$events | Format-Table sequence, type, 'event.name', content, outcome
Test-Path -LiteralPath $text
```

Wait at least 30 seconds, then type `synthetic-Ω中` without Enter. The script
must still wait. Press Enter and check return within one second on responsive
local storage. Confirm the shell remains usable. Expect 14 events in the
[specified order](contracts/console-logging.md#events-and-order) and no text
file. Reconstruct the greeting, blank lines, prompt, response and completion
from JSON alone. Confirm the decorative art appears only on screen.

Run the following separately. Use empty Enter for each. Check the exit code
immediately after each native process.

```powershell
Push-Location -LiteralPath $folder
try {
    powershell.exe -NoProfile -File $entry -EnableLogging
    $LASTEXITCODE
}
finally { Pop-Location }
pwsh -NoProfile -File $entry -EnableLogging
$LASTEXITCODE
& $entry -EnableTextLogging
& $entry -EnableLogging -EnableTextLogging
Get-Content -LiteralPath $text -Encoding UTF8
Get-Content -LiteralPath $json -Encoding UTF8 | ForEach-Object { $_ | ConvertFrom-Json } |
    Group-Object -Property 'session.id' | Select-Object Name, Count
```

Expect exit 0, distinct JSON session IDs and an empty input event in each
new JSON session. Confirm the first session is intact after the working folder
changes and the new session is in the same file. Only the last two runs append
text. Check local clock, UTC
offset, prefixed blank lines, empty input label, no art and normal completion.

With both files present, verify disabled access leaves both unchanged.

```powershell
$bytes = @{Name='Bytes'; Expression={
    [Convert]::ToBase64String([IO.File]::ReadAllBytes($_.FullName))
}}
$before = Get-Item -LiteralPath $json, $text | Select-Object Name, LastWriteTimeUtc, $bytes
& $entry -EnableLogging:$false -EnableTextLogging:$false
$after = Get-Item -LiteralPath $json, $text | Select-Object Name, LastWriteTimeUtc, $bytes
Compare-Object $before $after -Property Name, LastWriteTimeUtc, Bytes
```

Press Enter and expect no differences. Repeat `& $entry -EnableLogging` in
separate runs for Ctrl+C and Windows Ctrl+Z followed by Enter. Inspect the last
session after each. Expect no completion in either case. Cancellation is
host-controlled. EOF records character 26 followed by the safe `input.closed`
diagnostic and authored error. Verify keyboard operation, caller usability
and legible instructions without relying on color.

## Additional failure checks

Use the same disposable files after both exist. Hold an exclusive lock on
JSON while enabling both destinations. Release it even if the invocation fails.

```powershell
$lock = [IO.File]::Open($json, 'Open', 'ReadWrite', 'None')
try {
    & $entry -EnableLogging -EnableTextLogging
    $otherLock = [IO.File]::Open($text, 'Open', 'ReadWrite', 'None')
    try { & $entry -EnableLogging -EnableTextLogging }
    finally { $otherLock.Dispose() }
}
finally { $lock.Dispose() }
& $entry -EnableLogging -EnableTextLogging
```

Press Enter each time. Expect one safe warning and a completed text session,
then two warnings with distinct IDs and no writes, then normal recording to
both files after release. Neither file should contain a recording warning.
Check the [warning contract](contracts/console-logging.md#privacy-and-failure)
for privacy and ordinary exit behavior. These checks supplement the harness.

## Evidence and cleanup

Record runtime, host, command, timing, warning counts, observed results and any
blocked or skipped scenarios in [validation.md](validation.md). Keep prior
evidence dated. Review the [README](../../README.md) for switch syntax, privacy,
append behavior and operator-managed deletion. Verify both generated source log
paths are ignored. Inspect the disposable folder and remove only that test
folder when finished. Never delete operator histories as part of validation.
