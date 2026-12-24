# Implementation plan for console logging

**Branch** `feat-script-log` · **Feature** `002-console-logging` · **Date** 2026-12-23

[Specification](spec.md) · [Runtime decision](../../docs/decisions/welcome-script.md)

## Summary

An operator can opt in to recording one welcome interaction and later reconstruct
it from a local JSON file. With logging off the script leaves no history. With
logging on it records submitted input and script-owned output in order, excluding
the decorative banner. A recording fault warns once and stops that writer for the
run while the welcome interaction continues.

The specification defines the JSON feature introduced in 0.2.0. This plan
preserves the existing 0.3.0 display and independent human-readable text option.
The JSON acceptance scenarios use `-EnableLogging` alone. The additional
two-file scenarios verify compatibility with the later
[runtime decision](../../docs/decisions/welcome-script.md#optional-text-logging-030).
No version change, migration or application edit is part of this planning pass.

## Technical context

| Area | Decision |
| --- | --- |
| Language and runtime | Windows PowerShell 5.1 baseline and PowerShell 7 validation target. |
| Primary dependencies | Built-in PowerShell commands and .NET file and encoding APIs. The C# host adapter is test-only. No restore or third-party packages. |
| Storage | Append UTF-8 JSON lines to `Start-SolutionBootstrapper.log` beside the executed script. The optional companion uses `Start-SolutionBootstrapper.txt.log`. Each switch defaults off. |
| Testing | Native welcome and logging harnesses, isolated copies, controlled input, real redirected child processes and manual keyboard checks. |
| Target platform | Windows ConsoleHost and VS Code PowerShell extension host. Dot-sourcing, ISE and redirected ConsoleHost input remain unsupported. |
| Project type | One offline PowerShell CLI script. No build, server, network service or deployment. |
| Performance | On responsive local storage, wait without polling for at least 30 seconds and indefinitely until submission or cancellation. Return within one second of Enter. Refuse redirected input within five seconds. |
| Constraints | No elevation, execution-policy changes, dependency installs, alternate log paths or evaluated input. Keep prompts usable by keyboard and readable without color. |
| Scale and resources | One interaction at a time. Buffer only the current event, inspect at most one existing byte per append and hold no file handle while waiting. History grows until the operator removes it. Local filesystem stalls remain possible. |

## Constitution check

Apply [constitution 0.5.0](../../.specify/memory/constitution.md) and
[standards index 0.3.0](../../docs/standards/README.md) at the versions
recorded by Onyx Open Labs in the runtime decision, including data lifecycle
0.1.0. Adoption follows merge to `main`.

**Before research — PASS for the specified JSON design.** The existing CLI,
local storage and native verification tools cover the three stories. The design
requires explicit retention consent, structured diagnostics, compatibility
with the welcome contract and a testable failure boundary.

| Principle and applicable standards | Phase 1 design review |
| --- | --- |
| I. Architecture and dependencies | One entry point delegates to small internal capture, formatting and append functions. No runtime dependency on tests or new packages. |
| II. Focus and contracts | Preserve existing switches, JSON schema 1, stream routing and exit outcomes. Keep the 0.3.0 fixture aligned with the welcome contract. |
| III. Testing and delivery | Use a failing regression before any corrective change. Check exact ordering, redaction, disabled storage, append and recovery. Use real terminals for keyboard, timing and accessibility. |
| IV. Failure and data lifecycle | Existing bytes remain immutable. Stop the failed writer before warning. Preserve independent input failures. Document partial tails, sequential use and next-run recovery. |
| V. Logging | Structured JSON uses UTC, stable names, levels, session IDs, sequence and safe fields. Redact before rendering. Only JSON supplies the structured reconstruction contract. |
| VI. Security and configuration | Fixed sibling files in an operator-controlled folder, inherited permissions and exact ignore rules. Review free-text leakage, safe diagnostics, exports and backups. Never request secrets. |
| VII. Documentation and release | Keep usage, runtime decision and both contracts consistent. Record commands, host limits and evidence. Rolling back leaves history untouched. |

**After design — PASS for the specified JSON design.** No exception is required
for that scope. The optional text view omits required structured fields and
cannot substitute for JSON under the [logging standard](../../docs/standards/logging.md).
This plan grants no exception for using text alone as structured diagnostics.
The text option remains an independently selected rendering of the same events.

The CLI makes no external calls and has no authentication, business audit,
central collection, remote tracing, service availability or deployment
requirements. Session history is persistent local data. The operator manages
folder access, sharing, backups, retention and deletion between runs. Recovery
consists of correcting access or space and starting another enabled run.
No automatic repair, restore guarantee or concurrent writer coordination applies.

## Project structure

### Documentation for this feature

```text
specs/002-console-logging/
  spec.md
  plan.md
  research.md
  data-model.md
  contracts/console-logging.md
  quickstart.md
  checklists/requirements.md
  tasks.md
  validation.md
```

The existing task list, checklist and historical validation record are retained.
Spec Kit resolves this directory as `002-console-logging`. Git HEAD is
`feat-script-log`.

### Source code and supporting files

```text
src/Start-SolutionBootstrapper.ps1
tests/Test-WelcomeScript.ps1
tests/Test-ConsoleLogging.ps1
tests/ConsoleLoggingHost.cs
docs/decisions/welcome-script.md
specs/001-welcome-script/contracts/console.md
README.md
.gitignore
LICENSE
```

**Structure decision.** Keep presentation and host input in the entry point.
Send owned events to each active destination, sanitize before formatting,
and share the append boundary. The harness compiles its host adapter in memory
and runs isolated copies. Generated histories stay outside source control.

## Phase 0 research

[Research](research.md) resolves switch naming, capture boundaries, consent,
encoding, failure isolation and host validation. Windows PowerShell
5.1.26100.10248 and PowerShell 7.6.6 are installed. Both native harnesses
returned exit 0 on each during planning. The README's earlier statement that
PowerShell 7 automation is unverified is stale. Reconcile it when updating
usage guidance. No keyboard or extension-host checks were rerun in this pass.

## Phase 1 design and acceptance

Use the [data model](data-model.md), [CLI and file contract](contracts/console-logging.md)
and [quickstart](quickstart.md) together. The design follows three independently
verifiable operator outcomes.

| Story and requirements | Design and acceptance evidence |
| --- | --- |
| P1 capture, FR-004, FR-005, FR-007, FR-008 | Start before display. Keep blank lines, prompts, submitted content and safe errors in sequence. Complete only after acknowledgement. For SC-001 and SC-005 reconstruct every expected event from JSON and verify zero sensitive sentinel occurrences. |
| P2 choice, FR-001, FR-002, FR-010, FR-011 | Omission or false bypasses storage. For SC-002 verify zero new files and unchanged seeded bytes and modification times. Compare display and exit behavior, review operator guidance and check each switch independently. |
| P3 history, FR-003, FR-006, FR-009 | Append beside the script. For SC-003 preserve every seeded byte across two distinct sessions from different working directories. For SC-004 force creation and append failures, observe one JSON warning and zero retries after recovery, then prove next-run success. |

The text companion adds compatibility checks for local time and UTC offset,
prefixed multiline content, redaction and independent failures. If both files
fail, each warns once. Keep these checks separate from single-file SC-004.
See [validation history](validation.md) for earlier evidence and outstanding
host limitations. A design pass does not certify release readiness.
