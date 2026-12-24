# Welcome Script Validation

Date: 2026-12-23. Environment: Windows, Windows PowerShell 5.1.26100.10248,
ConsoleHost; native process harness and terminal sessions supplied by the execution tool.
No dependencies installed and no execution policy changed (LocalMachine RemoteSigned).

## Baseline and Automated Checks

Before creating the production script, ran:

```powershell
powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1
```

Baseline failed with process exit 1: Production script is missing. T004 began only afterward.
After implementation, the same command passed parsing and both real child-process cases:
open redirected stdin and redirected newline. Exact output matches the spec, including art,
publisher/licence/repository text, greeting and prompt, with one safe JSON failure diagnostic.
Both cases exit 1 in under one second locally, below the five-second acceptance limit.
The final rerun outcome is recorded below. No piped-input run is counted as interactive success.

## Terminal Acceptance

- Exact content/order inspected in terminal output and asserted by the native harness.
- Final host-reader version remained paused with no input for more than 30 seconds.
- Typing text without Enter left the script waiting; Enter returned to the caller.
  Tool-observed completion after Enter was about 0.04 seconds, below the one-second target.
- Repeated launches rendered a fresh screen. Empty Enter in a separate -File launch exited 0
  (about 0.05 seconds after acknowledgement). Existing-shell invocation printed the subsequent
  CALLER_SURVIVED_FINAL marker, confirming control returned normally.
- Ctrl+C with the final reader returned to the PowerShell prompt; the subsequent
  SHELL_ALIVE_AFTER_CANCEL command executed successfully.
- Ctrl+Z plus Enter produced input.closed and a terminating script error; the subsequent
  SHELL_ALIVE_AFTER_FAILURE command executed successfully. No process termination API is used.
- A real embedded PowerShell host produced host.unsupported, failed in 0.481 seconds,
  and left the invoking process usable. This validates the unsupported-host path, but is
  not an ISE-specific test.
- Keyboard interaction and plain text work without color dependencies. Decorative art is
  accompanied by the readable welcome message. Screen-reader behavior was not independently tested.

Initial Console.ReadLine implementation did not release the wait promptly on Ctrl+C.
Replaced it with the host reader and repeated relevant checks. The host reader returns
character 26 on Ctrl+Z, so that value is handled explicitly as EOF. Research/decision
documentation records this evidence-based change.

The outer interactive PowerShell initially reported a sandbox-denied PSReadLine history-file
write; this was host history behavior, not an application write. History saving was disabled
for that temporary validation session. No system or user execution policy was changed.

## Review and Requirement Coverage

FR-001/002/007/008 and SC-001: exact display/order checks pass. FR-003/004 and SC-002/003:
real-terminal wait and acknowledgement checks pass on PowerShell 5.1. FR-006 and SC-004:
redirected-input, EOF and embedded-host failure checks pass. FR-005: production code review
shows no file/configuration writes, installation, network calls, browser launch or elevation.
Input is ignored, never executed or logged. There is no polling or post-acknowledgement action.
The harness creates only child processes, drains their output asynchronously and cleans up
its own child on timeout. Runtime behavior makes no persistent state changes.

Structured diagnostics include the local logging standard's required fields and stable reason.
PowerShell may additionally format its terminating error with a source location, as documented
in the console contract; the structured event excludes paths and raw exception details.
Licence matches LICENSE; the organisation URL is https://github.com/onyx-open-labs as requested. Constitution design gates remain satisfied;
full acceptance remains pending the verification gaps below. No publishing or release performed.

## Remaining Verification

- PowerShell 7: unavailable locally; no installation attempted, compatibility unverified.
- Windows PowerShell ISE: executable present, but its GUI-specific scenario was not exercised
  by these terminal sessions. Embedded-host evidence does not replace that named scenario.
- T009 remains unchecked until these material acceptance gaps are resolved. The implementation,
  available-runtime checks, documentation and review are complete; all-task completion is not claimed.
- Git status/diff unavailable because Git reports an unsafe repository ownership mismatch.
  No global safe.directory change was made. File review and local link checks were used instead.

Final harness rerun: PASS on Windows PowerShell 5.1; both redirected-input cases exited 1 within five seconds, exact display and diagnostic assertions passed.


## Reimplementation Check After Display Refinements

Re-ran implementation against the current specification. The first display assertion failed:
its top banner line now specifies two leading spaces, while the script retained one.
Updated the script to the current spec and reran the native harness successfully.
The layout includes the organisation URL, blank lines after the banner and URL,
a 72-hyphen rule, and a blank line before the Enter prompt. Both redirected-input
cases exit 1 within five seconds, with exact output and JSON diagnostic assertions passing.
The updated layout also completed a real terminal Enter run with exit 0 and a subsequent
caller marker. The final one-space alignment adjustment is verified by exact output tests.
PowerShell 7 remains unavailable; ISE-specific acceptance remains unverified, so T009 stays open.

App version display: 0.1.0 approved by the user and displayed immediately below the GitHub URL. Native parser, exact-display and redirected-input diagnostic checks pass on PowerShell 5.1.

## VS Code Compatibility Correction

Replaced direct Host.UI.ReadLine with Read-Host, accepted empty/null acknowledgement results,
and allowed the VS Code PowerShell extension host. ConsoleHost redirected-input checks still
pass, including exact formatting and JSON errors. A real Windows PowerShell 5.1 terminal
waited and accepted empty Enter, exited 0 and printed READ_HOST_CALLER_SURVIVED.
The VS Code session reported by the user is not attached to this test environment, so its
specific host/runtime behavior still requires confirmation there. PowerShell 7 remains
unavailable locally. Previous raw-reader EOF assumptions are superseded by the console
contract's cmdlet input rules.

## PowerShell 7 Empty-Input Comparison Correction

The user still observed input.closed after switching to Read-Host. The remaining EOF check
used string equality against character 26. PowerShell issue #14127 documents that this
comparison considers an empty string equal to character 26 on affected PowerShell 7 runtimes,
while Windows PowerShell 5.1 differs. Replaced it with a length-one and numeric character-code
check. Empty/null input cannot now enter the EOF branch. Native 5.1 parser, display and
redirected-input checks pass; a real empty-Enter terminal run completes successfully.
PowerShell 7/VS Code confirmation still requires the user's environment.
Reference: https://github.com/PowerShell/PowerShell/issues/14127

User confirmation: the exact EOF comparison fix resolved the VS Code integrated terminal failure. This is user-reported confirmation; local PowerShell 7 automated checks and ISE-specific acceptance remain unverified.

## Retest with PowerShell 7 installed — 2026-12-23

The welcome and logging harnesses now pass on both Windows PowerShell
5.1.26100.10248 and PowerShell 7.6.6 (all four quickstart commands exit 0).
A test-only timestamp compatibility correction was required for PowerShell 7's
DateTime JSON conversion; production behavior was unchanged. Real PowerShell 7
ConsoleHost input remained paused for more than 30 seconds and while text was typed
without Enter; Enter returned normally with a caller marker. A separate enabled
-File run accepted empty Enter and exited 0. See the detailed timings, logging
inspection and remaining terminal/host limits in
[the logging retest record](../002-console-logging/validation.md#retest-with-powershell-7-installed--2026-12-23).
This supersedes earlier statements that PowerShell 7 was unavailable, without
claiming the unexecuted ISE/VS Code or complete PowerShell 7 terminal matrix passed.

## 1.0.0 release preparation

Both `Test-WelcomeScript.ps1` and `Test-ConsoleLogging.ps1` exited 0 when run
with `-NoProfile -File` on Windows PowerShell 5.1.26100.10248 and PowerShell 7.6.11.
The welcome harness matched the 1.0.0 display and prompt and verified that both
redirected-input cases failed safely within 1.5 seconds on each runtime. The
logging harness covered creation, preservation and scaffold failure recovery.

In Windows pseudo-console sessions on both runtimes, `ConsoleHost` ran
`& .\src\Start-SolutionBootstrapper.ps1` from the repository root. Each displayed
`Version: 1.0.0`, reached the initialization prompt and returned to the caller
after empty Enter. Both wrapper processes exited 0. This terminal smoke check
covers the version, prompt and default exit. The full interactive matrix and
the VS Code and ISE hosts were unverified for 1.0.0.
