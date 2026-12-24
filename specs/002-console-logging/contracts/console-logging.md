# Console logging contract

## Invocation

The [welcome console contract](../../001-welcome-script/contracts/console.md)
defines the display, hosts and exits for `src/Start-SolutionBootstrapper.ps1`.
Recording is opt-in for this invocation only. Use synthetic data for checks.
**Never enter secrets or personal information while either option is enabled.**

| Switches enabled | Files beside the executed script | Recording warnings if every enabled file fails |
| --- | --- | --- |
| Neither | None accessed | 0 |
| `-EnableLogging` | `Start-SolutionBootstrapper.log` | 1 |
| `-EnableTextLogging` | `Start-SolutionBootstrapper.txt.log` | 1 |
| Both | Both files independently | 2 |

```powershell
& .\src\Start-SolutionBootstrapper.ps1
& .\src\Start-SolutionBootstrapper.ps1 -EnableLogging:$false -EnableTextLogging:$false
& .\src\Start-SolutionBootstrapper.ps1 -EnableLogging
& .\src\Start-SolutionBootstrapper.ps1 -EnableTextLogging
& .\src\Start-SolutionBootstrapper.ps1 -EnableLogging -EnableTextLogging
powershell.exe -NoProfile -File .\src\Start-SolutionBootstrapper.ps1 -EnableLogging
```

Use call-operator syntax for explicit false on Windows PowerShell 5.1. Omit
the switch to disable it in a separate `-File` launch. Unrecognized arguments
must never turn on recording. No path override or fallback destination exists.

## File contract

Resolve each enabled file from `$PSScriptRoot` regardless of the working folder.
An omitted or false switch means no reads, creation, changes to bytes or changes
to modification time for its file. Run one session at a time.

Preserve every existing byte. If a nonempty file ends in a byte other than LF,
append CRLF before the new data. Encode new records as UTF-8 without a BOM and
terminate with CRLF. JSON is compact, one object per line with embedded newlines
escaped. Text can span multiple lines. Old foreign or partial data stays intact.
See the [data model](../data-model.md) for required fields and types.

## Events and order

The JSON switch introduced in 0.2.0 supplies the structured record for the
[feature specification](../spec.md). Schema version 1 remains in effect.

| `event.name` | Type and level | When and what to record |
| --- | --- | --- |
| `bootstrapper.session.started` | session, Information | Sequence 1 before display. |
| `bootstrapper.console.output` | output, Information | Each ordinary output call including blank strings, the scaffold prompt, and the success confirmation after initialization. Use stream `output`. |
| `bootstrapper.console.input` | input, Information | One submitted string, including empty Enter. |
| `bootstrapper.input.failed` | output, Error | Safe compact input diagnostic as `content` with allowlisted `reason` and stream `stderr`. |
| `bootstrapper.scaffold.failed` | output, Error | Safe compact scaffold diagnostic as `content` with stream `stderr`. |
| `bootstrapper.console.output` | output, Error | Authored terminating message on `stderr` after a diagnostic. |
| `bootstrapper.session.completed` | session, Information | Once after normal exit or successful scaffolding while still active. Set `outcome` to `completed`. |

Any ordinary script-owned warning uses the output event with level `Warning`
and its stream. The decoration at the top of the welcome is displayed only.
Exclude keystrokes, edits, echoes, unrelated terminal activity, host error
decorations, stack traces and recording-failure warnings.

The default successful exit contains 14 records. Start precedes 11 output calls,
including four blank strings. One input and one completion follow. An affirmative run
adds a success output before completion. A scaffold failure logs its diagnostic and
terminating message without completion.
Group by `session.id` and order by `sequence`. For each ordinary output append
its content and a newline, preserving embedded breaks. Keep the submitted
response separate. Recording never echoes it back to the console.

Empty or null `Read-Host` output represents an empty acknowledgement. A single
character 26 is recorded as submitted, then produces `input.closed`. Redirection
in ConsoleHost, an unsupported host or a failed read produces no submission.
Handled failures generate the two error records above while active and terminate
the script. Ctrl+C follows host cancellation. Neither failure nor cancellation
generates completion. A normal `-File` invocation exits 0, handled input failure
exits nonzero and the host determines cancellation status.

## Privacy and failure

Replace designated sensitive input or output with `[REDACTED]` before either
format is rendered. Set the JSON redaction flag and keep raw values out of
messages and auxiliary fields. Ordinary acknowledgements are retained verbatim
without automatic secret detection. Input is never evaluated.

On the first recording failure for a destination, stop that writer before
emitting one compact JSON warning directly to stderr. This includes file creation,
opening, formatting, appending, flushing and closing. The warning bypasses both
recorders and the failed serializer. Caller warning preferences must not turn
degradation into a terminating error.

Include UTC `timestamp`, `level` of `Warning`, `event.name` of
`bootstrapper.logging.failed`, `service.name` of `solution-bootstrapper-cli`,
`environment` of `local`, the affected `session.id` and this `message`.

> Console logging is unavailable or incomplete for this run. Check access and free space beside the script before enabling logging again.

Do not include a path, exception text or submitted input. No retries or duplicate
warnings for that destination, even after recovery or during normal completion.
A healthy writer continues. Ordinary console output, input diagnostics and exit
outcomes remain unchanged. Earlier bytes survive, though a failed write can
leave a partial tail. Check access and space before a fresh enabled invocation.

## Plain-text companion (0.3.0)

`-EnableTextLogging` is an independent human-readable view. Each physical line
starts with `HH:mm:ss zzz LEVEL ` in the computer's local time zone with the
applicable UTC offset. Render Information as `INFO`, Warning as `WARN` and Error
as `ERROR`. Prefix blank and continuation lines too.

```text
09:15:01 +11:00 INFO Solution Bootstrapper started.
09:15:01 +11:00 INFO Press Enter to exit.
09:15:04 +11:00 INFO Input: synthetic
09:15:04 +11:00 INFO Solution Bootstrapper completed.
```

This excerpt omits intervening welcome lines. Use `Input: ` once at the beginning
of submitted content. Render ordinary output after redaction. For the input
diagnostic use `Unable to read console acknowledgement.` followed by the separate
authored terminating message. The text view omits structured identifiers and
cannot establish exact reconstruction.

## Compatibility and retention

The [runtime decision](../../../docs/decisions/welcome-script.md) preserves the
original JSON switch, filename and schema. Each enabled destination has a distinct
session ID, visible in its failure warning. Only JSON persists the ID in its file.
Rolling back leaves existing histories untouched. Omit switches unavailable in
the older version. No migration is needed.

Operators control folder access, growth, exports, backups and deletion between
runs. There is no automatic rotation, audit guarantee, upload or recovery of
lost data. Keep both generated histories out of source control.
