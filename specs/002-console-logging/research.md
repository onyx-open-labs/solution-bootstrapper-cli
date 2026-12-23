# Console logging research

Phase 0 resolves the design questions in the [feature specification](spec.md).
The [runtime decision](../../docs/decisions/welcome-script.md) records JSON logging
in 0.2.0 and the independent text companion in 0.3.0. The current
[entry point](../../src/Start-SolutionBootstrapper.ps1) contains both.

## Which interface satisfies the specification?

**Decision.** Use `-EnableLogging` and `Start-SolutionBootstrapper.log` for the
structured history in FR-001 through FR-011. Keep schema version 1. Check the
current display against the [welcome contract](../001-welcome-script/contracts/console.md)
at app version 0.3.0. Record the text option separately for compatibility.

**Rationale.** The 0.2.0 reference in FR-010 identifies the release that introduced
JSON. The subsequent version adds a different file for people reading a session.
It renders local clock time and offset but omits the date, session ID, sequence
and other structured fields. Only JSON can establish SC-005. The
[logging standard](../../docs/standards/logging.md) requires structured diagnostics.
The text rendering cannot replace them or establish compliance on its own.

**Alternatives considered.** Reverting the display to 0.2.0 would break the current
fixture. Mixing text lines into JSON would break readers. Implicitly enabling JSON
for text users would persist an additional copy of input without their choice.

## Where should capture occur?

**Decision.** Record each owned output call, including blank lines and the prompt.
Send decorative art directly to the console. Record the result of `Read-Host` once
before checking for Windows EOF. Keep structured stderr and the authored
terminating message as separate outputs. Complete only after acknowledgement.

**Rationale.** The script owns a small, fixed interaction. The host controls
editing, cancellation and display of terminating errors. Recording at the call
boundary keeps ordering deterministic even when timestamps coincide. It also
distinguishes empty Enter from the absence of a submission.

**Alternatives considered.** A host transcript can collect unrelated activity
and host decorations. Redirecting streams misses submissions and would exercise
the unsupported redirected-input path in ConsoleHost. A completion handler in
`finally` could mark cancellation as success.

## How is input kept safe?

**Decision.** Treat acknowledgement as unevaluated free text. Replace designated
sensitive content with `[REDACTED]` before formatting either destination. Use
fixed event descriptions, allowlisted reasons and a safe warning. Keep both
switches off by default.

**Rationale.** This supersedes unconditional discard only for explicit recording.
A normal acknowledgement can contain whatever the operator types. Usage must
warn against secrets and personal information. Operators control folder access,
retention, copies and removal between runs. Verify the exact source-file ignore
rules in [.gitignore](../../.gitignore) and use only synthetic test data.

**Alternatives considered.** Pattern matching cannot guarantee detection of
arbitrary secrets. Filtering serialized output risks leaving sensitive copies in
other fields. Capturing raw exceptions would expose local details.

## How does history survive sequential runs?

**Decision.** Resolve fixed sibling paths from `$PSScriptRoot`. Use the installed
.NET file APIs to open or create each enabled file for reading and writing with
read sharing. Inspect at most its last byte, seek to the end, separate an
unterminated tail and append explicit BOM-free UTF-8. Flush and dispose per event.

**Rationale.** The tail check requires read access. It preserves arbitrary prior
bytes across PowerShell versions and keeps memory proportional to the current
event. No handle stays open during the wait for input. A partial or foreign
prefix can remain. Local storage can stall and flushing does not guarantee
durability after power loss.

**Alternatives considered.** Rewriting the file risks losing evidence and scales
with total history. Default encoding leaves the wire format implicit. Rotation,
repair and concurrent writer coordination exceed the sequential local use case.

## What happens after a recording error?

**Decision.** On the first failed record attempt, disable the affected writer
before issuing one safe JSON warning directly to stderr. Bypass the failed
serializer and do not attempt further writes, including completion. Recreate
state on the next invocation.

**Rationale.** This follows the [clarification](spec.md#clarifications).
For the single JSON destination there is exactly one warning. The later companion
has separate state, so losing one destination leaves the other operational.
A failed flush or close can leave a complete-looking last line.

**Alternatives considered.** Retrying after recovery creates gaps in the session.
Failing the welcome interaction makes optional diagnostics a prerequisite.
Redirecting to another folder violates the location and privacy contract.

## Which tests establish compatibility?

**Decision.** Use the two existing PowerShell harnesses and test-only
[controlled host](../../tests/ConsoleLoggingHost.cs). Combine real child processes
for redirected failure, controlled submissions for successful capture, isolated
storage failures and [real keyboard checks](quickstart.md#real-terminal-checks).

**Rationale.** Both harnesses passed during planning on Windows PowerShell
5.1.26100.10248 and PowerShell 7.6.6. The tests use isolated copies and built-in
`Add-Type`. A controlled host can restore access during a read but cannot prove
keyboard handling in a real terminal. The [validation history](validation.md)
records earlier terminal checks and their limits.

**Alternatives considered.** A piped newline cannot prove interactive success.
A production test switch, new test framework or actual disk exhaustion would add
risk without improving these checks.
