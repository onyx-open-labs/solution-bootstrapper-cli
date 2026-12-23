# Console Logging Validation

Date: 2026-12-23. Application version: 0.2.0. Environment: Windows, Windows PowerShell 5.1.26100.10248, ConsoleHost. Checks used the existing execution policy and ordinary file access. No installs, policy changes or network calls were made.

## Automated evidence

Commands run from the repository root after the final production/test changes:

```powershell
powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1
powershell.exe -NoProfile -File .\tests\Test-ConsoleLogging.ps1
```

Both returned exit 0. Welcome harness: exact display/order and safe JSON diagnostic passed for open redirected stdin and redirected newline; child failures took 0.854s and 0.784s respectively, within the five-second limit. The parser passed and default runs created no log in the isolated script directory.

Logging harness reported eight passing groups:

1. Create failure, one warning, no retry after access returns, next-run recovery.
2. Complete enabled interaction, ordered schema and exact reconstruction of displayed output.
3. Empty/Unicode and multiline content, sensitive input and warning-output redaction, fresh session identities, EOF/cancellation without a normal completion marker.
4. Serialization, append, flush and close failure injection after an actual persisted event; one safe warning, no subsequent boundary calls, previous bytes preserved.
5. Omitted/explicit-false invocation, absent/seeded file, unchanged bytes and modification time, matching display and disabled storage bypass.
6. Two-session append with immutable foreign/partial prefixes, missing newline and working-folder independence.
7. Actual directory-at-filename and exclusive-lock failures; access restored during input without recording resuming; following enabled invocation records normally.
8. Real child processes: default/unknown argument do not enable logging; enabled redirected-input failure preserves nonzero exit, exact stdout and safe input diagnostic while recording the authored error.

Controlled-host invocations set WarningPreference and ErrorActionPreference to Stop; logging degradation still returned normally. The test-only C# host adapter is compiled in memory by built-in Add-Type. Helpers are loaded from the parsed production function definitions in private test scope; full-script behavior runs through the actual isolated entry point under the controlled host. No public fault-injection parameters or production dependency on test code exist. Actual interactive input is verified separately below.

TDD evidence: the initial foundation check failed with `Logging state boundary is missing.` before implementation. After the recording boundary was added it passed. The first full enabled-session test then failed because no log existed before input/output integration; it passed after integration. Later boundary, privacy, default and history checks passed against the implemented foundation and are regression evidence, not claimed prior red results.

## Real-terminal evidence

Used native console PTY sessions, with Console.IsInputRedirected=False and Console.IsOutputRedirected=False verified before testing. Invoked isolated copies of the production script with LICENSE beside them. Session histories were inspected before cleanup; test folders and logs were then removed. These checks used actual Read-Host input, not piped stdin or the controlled-host adapter.

| Command / scenario | Observed result |
| --- | --- |
| Call operator with -EnableLogging in a small runner | Welcome/version displayed; typed `synthetic-terminal-Ω中` without Enter remained paused. At 53.8s since session start there were zero input or completion events. Enter completed in approximately 0.103s; caller printed `CALLER-USABLE: script returned normally`; runner exit 0. Unicode text appeared intact in the log. |
| Separate powershell.exe -NoProfile -File script -EnableLogging | Remained paused with no keyboard input for at least 32.9s. Empty Enter completed in approximately 0.088s, exit 0; log contained empty input and normal completion. |
| Enabled call-operator run, Ctrl+C | Host cancelled in approximately 0.067s; no normal completion or input record. Host-defined process result was 0. No bootstrap action or follow-up caller marker occurred after cancellation. |
| Enabled separate -File run, Ctrl+Z then Enter | Safe stderr diagnostic with reason input.closed and authored terminating error; exit 1 in approximately 0.154s. Log recorded EOF input and safe error, with no normal completion. |
| Fresh enabled call-operator run, empty Enter | Returned normally in approximately 0.074s, caller marker printed and exit 0; separate session identifier. |
| `powershell.exe -NoProfile -Command "& .\src\Start-SolutionBootstrapper.ps1; Write-Output 'DEFAULT-CALLER-USABLE'"` from repository root | Exact default welcome shown; empty Enter returned in approximately 0.066s and printed DEFAULT-CALLER-USABLE. src/Start-SolutionBootstrapper.log remained absent. |

Response timings are tool-observed elapsed time from submitted Enter/control sequence to process completion, approximate rather than benchmark results. The first two checks jointly establish waiting without submission and the separate no-input 30-second wait. Repeated terminal histories contained 15 events for successful sessions, 13 for the cancelled session and 16 for the EOF failure; each success had one completion and failed/cancelled sessions had none. Display was keyboard-operable and readable without reliance on color. Screen-reader behavior was not separately assessed.

## Review and compatibility

- Production remains one offline script. File work is limited to the fixed sibling log when enabled; no config changes, input evaluation, subprocess bootstrap actions, network access or dependencies were added.
- JSON schema version 1 includes required standard metadata, session/sequence, stream/type and redaction. Safe fixed descriptions avoid copying content into auxiliary message fields. Logging failures exclude raw exception text and machine paths.
- Designated sensitive content is redacted before serialization. The acknowledgement accepts arbitrary free text: automatic secret discovery is not promised, and usage explicitly warns against entering secrets/personal data. No secret prompt was introduced. All test values are synthetic.
- New files use UTF-8 without BOM. Existing bytes remain an opaque prefix. Partial final records are permitted after storage failure; no durability guarantee after power loss, no repair of old content and no concurrency guarantee.
- Folder ACLs are inherited, never widened. Operators own access, exports/backups, growth and deletion between runs. The exact generated source-log path is ignored by Git. The initial safe-directory restriction required read-only Git commands outside the sandbox with a command-scoped safe.directory value; global Git settings were not changed.
- Application version 0.2.0 and welcome fixtures/contracts/README are aligned. Default output changes only at the approved version line. Prior unconditional no-file/discard-input statements are updated to allow opt-in logging. Rollback leaves retained logs untouched; no migration is needed.
- Test-only ConsoleLoggingHost.cs is an additional helper file beyond the original one-harness-file sketch; it is needed to exercise real script input routing without making redirected stdin supported. It uses only installed runtime APIs and is never loaded by production.
- The spec-quality checklist was re-evaluated: 16/16 criteria remain satisfied; its reviewer-owned markers and historical notes were left unchanged as required by speckit-implement. This does not certify unexecuted runtime/host checks.

## Limits and unexecuted checks

- At the initial validation PowerShell 7 was unavailable. The retest below supersedes this runtime limitation for the checks actually repeated.
- Actual VS Code PowerShell extension host: not exercised through the terminal connection. The controlled adapter uses that host name to exercise its existing routing branch, which does not certify the real extension UI. Prior user confirmation of the earlier input fix is historical, not evidence for this feature.
- ISE UI / unsupported-host terminal acceptance: not executed in this session. Redirected-input refusal was verified separately with real processes. No new host support is claimed.
- Ctrl+C was verified in a separate runner process. Continuing an already-open interactive shell after Ctrl+C was not separately observed; normal host cancellation is retained without catch/finally completion logic.
- No actual disk exhaustion, power failure, simultaneous writer coordination or stalled-filesystem timeout test. Deterministic file/fault injection covers observable failure containment instead.
- No release, publication or deployment occurred. No extension configuration exists, so before/after implementation hooks did not apply.

## Retest with PowerShell 7 installed — 2026-12-23

Ran both quickstart harness commands under Windows PowerShell 5.1.26100.10248 and
PowerShell 7.6.6 from the repository root. All four commands returned exit 0; both
logging runs passed all eight groups. Welcome redirected-input failures completed in
1.114s/0.975s on 5.1 and 1.108s/0.984s on 7.6.6.

The first PowerShell 7 runs failed in test timestamp assertions: ConvertFrom-Json
materialized timestamps as DateTime, and reparsing their culture-formatted strings
failed. Both harnesses now construct DateTimeOffset directly for DateTime values
and retain string parsing for older runtimes. UTC-offset assertions remain enforced.
No production code changes were needed; both suites passed again on both runtimes.

Real PowerShell 7 ConsoleHost PTY checks confirmed stdin/stdout were not redirected.
A default call-operator invocation remained paused for more than 30 seconds, including
after synthetic text was typed without Enter; Enter returned exit 0 in approximately
0.072s and printed CALLER-USABLE. No source-directory log was created. A separate
-File invocation with -EnableLogging used an isolated source/LICENSE copy; empty Enter
returned exit 0 in approximately 0.073s. Its parsed log contained empty input followed
by normal completion. The known temporary copy and log were removed after inspection.

The earlier 5.1 terminal evidence remains historical; its terminal matrix was not
repeated. PowerShell 7 Unicode terminal entry, cancellation, EOF, enabled 30-second
wait, alternate working folder and post-cancellation shell checks were not repeated;
automated controlled-host coverage is not a substitute. Actual VS Code and ISE UI
checks remain unexecuted. Git inspection was blocked by repository ownership checks,
including with a command-scoped safe.directory option; no global Git configuration,
execution policy or dependencies were changed.

## ASCII header exclusion — 2026-12-23

The decorative ASCII header now displays directly without producing a log event.
Other output and input retain their existing recording behavior; prior records
are untouched. Contract, specification, model, quickstart and README reflect this.

The regression assertion first failed with `ASCII header leaked into the log.`
on PowerShell 7.6.6. After the change, Test-WelcomeScript.ps1 and
Test-ConsoleLogging.ps1 both returned exit 0 on Windows PowerShell
5.1.26100.10248 and PowerShell 7.6.6. Assertions verify the header remains displayed,
is absent from the log, and remaining displayed output is recorded exactly in order.
The welcome harness confirms unchanged console display. Real-terminal checks were
not repeated for this output-routing change; earlier host limitations still apply.
## Optional plain-text logging — 2026-12-23

App version 0.3.0 adds independent text recording without changing the JSON schema.
Both commands returned exit 0 on Windows PowerShell 5.1.26100.10248 and PowerShell 7.6.6:

- `powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1`
- `powershell.exe -NoProfile -File .\tests\Test-ConsoleLogging.ps1`
- `pwsh -NoProfile -File .\tests\Test-WelcomeScript.ps1`
- `pwsh -NoProfile -File .\tests\Test-ConsoleLogging.ps1`

The logging harness verifies text-only and combined recording, default omission, readable
UTC time/severity, input and completion, preserved append history, redaction, multiline
prefixes and text-file failure with continued JSON completion. Existing JSON behavior,
serialization/storage failures and redirected-input contracts also pass. The welcome
harness confirms the aligned version fixture, exact display and bounded failure paths.
No dependencies or execution-policy changes were made. No real-terminal keyboard checks
from the welcome quickstart were executed for this change; Enter, timed waiting, Ctrl+C,
EOF and ISE checks retain their earlier evidence and limitations. Controlled-host input
checks do not substitute for these terminal checks.

## Local text timestamps — 2026-12-23

Text timestamps now use the computer's configured local time zone, retaining HH:mm:ss.
JSON timestamps remain UTC. A regression assertion compares a text record against the
local clock across the recording interval. Both Test-ConsoleLogging.ps1 and
Test-WelcomeScript.ps1 returned exit 0 on Windows PowerShell 5.1.26100.10248 and
PowerShell 7.6.6 using the commands above. Real-terminal checks were not repeated;
this change only affects text-file timestamp rendering. No execution policy or dependencies changed.

## Local UTC offset — 2026-12-23

Text timestamps now use HH:mm:ss zzz, for example `22:04:01 +11:00 INFO`.
The offset follows the computer's local time zone and daylight-saving rules. Existing
entries are preserved; JSON stays UTC. Tests compare the entire time and offset prefix
against the local clock and verify the format on start and multiline error records.
Both Test-ConsoleLogging.ps1 and Test-WelcomeScript.ps1 passed (exit 0) on Windows
PowerShell 5.1.26100.10248 and PowerShell 7.6.6 with the commands recorded above.
Real-terminal keyboard checks were not repeated for this file-format-only change.

## Implementation acceptance — 2026-12-23

The existing 0.3.0 recorder matched the console contract. The acceptance pass
updated the README and extended the existing harness to cover both omitted and
explicit-false switches, cancelled reads without submissions, changed working
folders, and recording failures in both directions. Git check-ignore matched the
two exact source log paths. The requirements checklist passed all 16 items.

### Automated results

Run from the repository root under the existing execution policy:

| Command | Runtime | Result |
| --- | --- | --- |
| `powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1` | 5.1.26100.10248 | Exit 0. Redirected children exited 1 in 1.181 s and 1.128 s. |
| `powershell.exe -NoProfile -File .\tests\Test-ConsoleLogging.ps1` | 5.1.26100.10248 | Exit 0. All nine assertion groups passed. |
| `pwsh -NoProfile -File .\tests\Test-WelcomeScript.ps1` | 7.6.6 | Exit 0. Redirected children exited 1 in 0.942 s and 0.991 s. |
| `pwsh -NoProfile -File .\tests\Test-ConsoleLogging.ps1` | 7.6.6 | Exit 0. All nine assertion groups passed. |

The welcome harness verified the exact 0.3.0 display, safe stderr diagnostics
and the five-second limit for redirected input. The logging harness verified
JSON schema 1, the local time and offset in text, prefixed multiline text,
redaction and independent failures. JSON-only and text-only failure scenarios
produced one warning each and the healthy writer completed. With both writers
blocked, the harness observed exactly two warnings with different session IDs.

### ConsoleHost keyboard results

Native PTYs ran Windows PowerShell 5.1.26100.10248 and PowerShell 7.6.6 with
stdin and stdout confirmed unredirected. The checks followed both quickstarts.
Default call-operator runs used the repository entry point. Enabled runs and
the separate default `-File` checks used disposable copies with LICENSE.

| Scenario | Observed on both runtimes |
| --- | --- |
| Default call operator, typed text, then fresh empty Enter | Stayed paused for about 35 s and did not return on typing alone. Returned to the caller after Enter in under 0.1 s. The next invocation showed one fresh welcome and accepted empty Enter. |
| Default and JSON-enabled native `-File` invocations | Empty Enter exited 0 in each case. The JSON invocation from the copied script’s folder appended to the same log as the earlier invocation from the repository root. |
| JSON-enabled wait and Unicode | Stayed paused for about 35 s. At the intermediate inspection, both logs had 12 events and no input or completion event. Enter returned in under 0.1 s and preserved the synthetic Unicode response. JSON alone created no text file. |
| Text-only and combined runs | Text recorded local time with the observed `+11:00` offset, prefixed blank lines, empty input labels and completion. Both formats excluded the decorative banner. |
| Both switches explicitly false with existing logs | The welcome returned after Enter. Before and after snapshots matched both files’ bytes and UTC modification times. |
| Exclusive JSON lock, then both files locked | The first run warned once and completed the text session. The next run warned twice and neither writer added records. Both destinations completed on a fresh invocation after unlocking. Neither log contained a recording warning. |
| Ctrl+C in both default and JSON-enabled call-operator runs | Returned to the existing prompt and accepted a new command. The cancelled JSON session contained 12 events with no submission or completion. |
| Ctrl+Z followed by Enter in a JSON-enabled `-File` run | Exited 1. The 15-record session contained character 26, the safe `input.closed` diagnostic and the authored error. There was no completion. |

Each runtime produced four 14-record JSON success sessions with distinct IDs
and contiguous sequences, plus the EOF and cancelled sessions. Each text file
contained four complete sessions. Timing estimates are from the PTY and runner
markers. The welcome text was readable without color. PSReadLine reported a
sandbox denial when saving shell command history, and the shell still accepted
the post-cancellation commands. Source-directory histories retained their
observed sizes and timestamps. Only the disposable copies were removed.

### Specification evidence and limits

| Criterion | Result |
| --- | --- |
| SC-001 | Passed. Exact output and input ordering were asserted by the harness, with successful, empty and interrupted reads distinguished. |
| SC-002 | Passed. Omitted and false switches made no files and preserved seeded bytes and modification times for both destinations. |
| SC-003 | Passed. Foreign and partial prefixes survived two sessions invoked from different working folders, with separate session IDs and one destination beside the script. |
| SC-004 | Passed. Directory, lock and injected faults stopped the failed writer after one warning, preserved prior bytes and ordinary completion, and allowed recording on the next invocation. |
| SC-005 | Passed. The harness reconstructed the displayed welcome without the banner from ordered JSON and verified the submitted response and completion. Native sessions confirmed the same framing. |

The installed VS Code PowerShell extension host and ISE require manual GUI
terminal checks and were not exercised in this session. ISE’s
`host.unsupported` behavior therefore remains unverified in ISE itself.
Screen-reader output, actual disk exhaustion and power-loss durability were
not assessed. No execution-policy or dependency changes were needed.

## 2026-12-23 — Convergence implementation (T017–T022)

T017–T020 now assert the complete 14-event success fixture, including all 11
output calls, submission after the prompt and completion. Failure checks assert
submitted character 26 followed by the safe diagnostic and authored stderr error;
redirected reads have the same ordered errors without a submission or completion.
Append checks cover unterminated, CRLF, LF and partial seeds, exact separator
bytes, preservation of the entire first run after the second append, and two
complete sessions with distinct IDs across working folders.

Writer isolation checks inspect only the fresh healthy session. Injected JSON
serialization, open, append, flush and close boundaries count calls through later
input and completion and assert exactly one attempt, independently of warnings.
Each writer's omitted and explicitly false switch is checked with the other
writer enabled, both with an absent destination and seeded bytes and UTC
modification time.

T021 first failed on Windows PowerShell with `fi-FI changed literal timestamp
colons.` (exit 1). The regression restores the original thread culture in
`finally`. The formatter now parses UTC with invariant culture and formats local
time using invariant `HH':'mm':'ss zzz`. Local time-zone and daylight-saving
conversion still uses `ToLocalTime()`; JSON remains UTC schema 1. No schema,
switch, filename, application version or dependency changed.

Commands ran from the repository root under the existing execution policy:

| Command | Runtime | Result |
| --- | --- | --- |
| `powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1` | 5.1.26100.10248, ConsoleHost | Exit 0; redirected children exited 1 in 0.961 s and 1.018 s. |
| `powershell.exe -NoProfile -File .\tests\Test-ConsoleLogging.ps1` | 5.1.26100.10248, controlled host and child ConsoleHost | Exit 0; all ten assertion groups passed, including Finnish local clock and offset. |
| `pwsh -NoProfile -File .\tests\Test-WelcomeScript.ps1` | 7.6.6, ConsoleHost | Exit 0; redirected children exited 1 in 0.820 s and 0.886 s. |
| `pwsh -NoProfile -File .\tests\Test-ConsoleLogging.ps1` | 7.6.6, controlled host and child ConsoleHost | Exit 0; all ten assertion groups passed, including Finnish local clock and offset. |

These strengthen automated evidence for SC-001 through SC-005; they do not
establish real extension-host keyboard behavior. Earlier dated terminal evidence
above is retained as historical evidence.

**T022 remains blocked and unchecked.** `code.cmd` and `powershell_ise.exe` are
installed, but neither actual GUI host was exercised. The available Computer Use
skill's `docs/guidance.md`, under “Non-negotiable Windows Automation Safety”, says
“Do not run Windows terminal commands via UI automation directly or indirectly”
and “Do not automate terminal applications such as Windows Terminal, Command
Prompt, or Windows PowerShell.” Therefore no VS Code extension-host or ISE command,
30-second wait, Enter timing, cancellation, EOF or caller-usability observation
is claimed for this pass. Follow both quickstarts manually in those hosts and
append runtime, host, timing and outcomes before marking T022 complete. The
controlled host's name is a test adapter, not evidence of an actual VS Code host.

The requirements checklist passed 16/16 without edits. `.gitignore` was inspected
and covers both exact generated source log paths plus applicable temporary/editor
patterns; no other technology-specific ignore file is needed for this native
PowerShell project. Git status/diff/check-ignore were blocked by Git's unsafe
repository ownership error even with a command-scoped exact-path `safe.directory`
setting; no global Git setting was changed. `.specify/extensions.yml` was absent
at pre- and post-execution checks, so no extension hooks were dispatched.
Only isolated harness histories were created and cleaned up. Operator histories,
execution policy and installed dependencies were left as configured. Actual disk
exhaustion, power-loss durability and screen-reader output were not assessed.

## 2026-12-23 — T022 verification follow-up

All four quickstart harness commands returned exit 0 from the repository root
under the existing execution policy.

| Command | Runtime | Observed result |
| --- | --- | --- |
| `powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1` | 5.1.26100.10248 | Both redirected children exited 1 as expected in 1.335 s and 1.210 s. |
| `powershell.exe -NoProfile -File .\tests\Test-ConsoleLogging.ps1` | 5.1.26100.10248 | All ten assertion groups passed. |
| `pwsh -NoProfile -File .\tests\Test-WelcomeScript.ps1` | 7.6.6 | Both redirected children exited 1 as expected in 1.299 s and 1.165 s. |
| `pwsh -NoProfile -File .\tests\Test-ConsoleLogging.ps1` | 7.6.6 | All ten assertion groups passed. |

T022 remains open. VS Code PowerShell extension 2025.4.0 and the Windows
PowerShell ISE executable were found locally. The Computer Use skill's
Windows automation safety guidance prohibits running terminal commands through
the UI. Neither host was exercised. The extension-host wait, Enter timing,
cancellation, EOF and caller-usability checks, along with the ISE
`host.unsupported` result and timing, still require manual observations using
the [logging](quickstart.md) and [welcome](../001-welcome-script/quickstart.md)
quickstarts.


## 2026-12-23 — Phase 8 implementation and verification

Before the T023 fix, the full logging harness failed with exit 1 on Windows
PowerShell 5.1.26100.10248 and PowerShell 7.6.6 when the current thread culture
was set to `fi-FI` before invoking the harness. The baseline assertion reported
`Text timestamp does not match the local clock.` Its expected time used Finnish
dot separators, while the recorded time used literal colons.

The assertion now formats the expected local clock and UTC offset using
invariant culture and literal colons. The existing Finnish regression remains
in place. The verification wrapper restored the original thread culture in
`finally` after each Finnish run.

| Host and runtime | Command or invocation | Result |
| --- | --- | --- |
| ConsoleHost, Windows PowerShell 5.1.26100.10248 | `powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1` | Exit 0. Redirected children exited 1 in 0.855 s and 0.934 s. |
| ConsoleHost and controlled host, Windows PowerShell 5.1.26100.10248 | `powershell.exe -NoProfile -File .\tests\Test-ConsoleLogging.ps1` | Exit 0. All ten assertion groups passed. |
| ConsoleHost, PowerShell 7.6.6 | `pwsh -NoProfile -File .\tests\Test-WelcomeScript.ps1` | Exit 0. Redirected children exited 1 in 0.773 s and 0.770 s. |
| ConsoleHost and controlled host, PowerShell 7.6.6 | `pwsh -NoProfile -File .\tests\Test-ConsoleLogging.ps1` | Exit 0. All ten assertion groups passed. |
| Both runtimes and the controlled host | `-NoProfile -Command` with the current thread culture set to `fi-FI` before `& .\tests\Test-ConsoleLogging.ps1` | Exit 0 on both runtimes. All ten assertion groups passed on each. |

T022, T024 and T025 remain open. The installed VS Code PowerShell extension
(2025.4.0) and Windows PowerShell ISE were identified. The Computer Use skill's
Windows automation guidance prohibits running terminal commands through the UI.
The actual extension-host keyboard and timing checks and the ISE
`host.unsupported` check therefore remain unexecuted. Earlier ConsoleHost
keyboard observations are recorded above. The requirements checklist passed
16 of 16 items. The two exact source log ignore rules were inspected directly
because Git rejected repository access due to ownership.
