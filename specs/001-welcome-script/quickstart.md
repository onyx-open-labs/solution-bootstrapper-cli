# Quickstart Validation: Welcome Script

See [welcome validation](validation.md) for historical checks and [scaffold validation](../003-scaffold-folders/validation.md) for the current prompt and runtime results.
See [the 0.4.0 User Guide terminal walkthrough](../004-user-docs-wiki/quickstart.md#implementation-evidence) for the keyboard-driven documentation checks.

## Prerequisites

Use Windows with Windows PowerShell 5.1 or PowerShell 7 in an interactive console, an ordinary user account and a terminal wide enough for the [ASCII header](spec.md). Run commands from the repository root under its existing execution policy. No install, build, restore, credentials or configuration is needed. Keep LICENSE with the source.

## Automated Validation After Implementation

```powershell
powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1
pwsh -NoProfile -File .\tests\Test-WelcomeScript.ps1
```

Run each command only where that runtime is installed; record any missing runtime as unverified. The harness parses the production script using that runtime, then launches a real child process with redirected stdin, captures stdout/stderr and checks failure within five seconds, nonzero exit, safe JSON event fields and the required welcome content/order. Use a bounded test timeout and clean up only the test child if it hangs. It must not accept a piped newline as a substitute for an interactive-success test.

## Interactive Acceptance

In each supported runtime run:

```powershell
& .\src\Start-SolutionBootstrapper.ps1
```

Verify [console contract](contracts/console.md) display text and order against [spec.md](spec.md). Wait 30 seconds without input: the script must remain paused. Type text without Enter: it must remain paused. Press Enter: it must finish within one second and leave the shell usable. Repeat with immediate empty Enter, then repeat again to confirm a fresh interaction with one header and greeting each time.

Use a disposable filesystem directory for an affirmative check. Invoke the script by its full path, enter `yes`, and confirm that the listed folders and `docs/repository-structure.md` exist. A separate `-File` process should exit 0. A new empty target is suitable for a separate decline or cancellation check.

In a separate run, cancel with Ctrl+C and verify no bootstrap operation occurs and the existing shell remains usable. In a separate -File launch, verify normal acknowledgement exits 0. Do not use dot-sourcing for these checks.

## Unsupported-Host Acceptance

If Windows PowerShell ISE is available, invoke the script from its console pane with the same call-operator command above. ISE lacks the required console input: verify that the script reports an actionable failure with reason host.unsupported, finishes unsuccessfully within five seconds, and leaves ISE usable. It must not attempt a blocking read. Record the host/version, elapsed time and result; if ISE is unavailable, record this scenario as blocked rather than passed. Redirected-input checks remain separate automated scenarios. Input availability defines eligibility; there is no guarantee to detect every noninteractive invocation flag.

## Review and Record Evidence

Verify that declining or cancelling with logging disabled leaves the target untouched. Review the affirmative changes against the [scaffold contract](../003-scaffold-folders/contracts/scaffold.md). Check for configuration changes, external calls, evaluated input, execution-policy changes, and polling. Optional file logging is covered by the [logging quickstart](../002-console-logging/quickstart.md). Verify the licence matches LICENSE and the organisation URL is https://github.com/onyx-open-labs. Check keyboard-only use and readability without color.

Record runtime version, host, command, observed result, timing and skipped/blocked checks. Confirm no raw input or sensitive exception details appear in diagnostics. A missing runtime or unavailable interactive terminal is a verification limitation to report, not a passed check. No automated test framework or coverage quota is required for this feature.
