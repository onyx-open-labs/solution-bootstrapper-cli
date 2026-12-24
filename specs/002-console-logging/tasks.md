---

description: "Acceptance and compatibility tasks for console logging"
---

# Tasks: Console Logging

**Input** — [Plan](plan.md), [specification](spec.md), [research](research.md), [data model](data-model.md), [contract](contracts/console-logging.md), and [quickstart](quickstart.md).

The JSON feature is already implemented. Use the existing 0.3.0 implementation and harnesses as the baseline for this checklist. The [validation record](validation.md) contains earlier results. Reuse existing assertions and write a failing regression before any separately scoped behavior correction. Record passing baseline checks as observed.

## Phase 1 — Setup

- [X] T001 [P] Verify that `.gitignore` covers both fixed log paths under `src/` using the filenames in `specs/002-console-logging/contracts/console-logging.md`.
- [X] T002 [P] Verify that `tests/Test-ConsoleLogging.ps1` and `tests/ConsoleLoggingHost.cs` use isolated script copies, synthetic input, bounded child processes, and the test-only host adapter described in `specs/002-console-logging/quickstart.md`.

## Phase 2 — Foundational

- [X] T003 Check the shared destination initialization and lifecycle in `src/Start-SolutionBootstrapper.ps1` against [data-model.md](data-model.md#run-local-session-state) for `Run-local session state.status`, `Run-local session state.session.id`, `Run-local session state.sequence`, `Run-local session state.warningEmitted`, `Run-local session state.path`, and `Run-local session state.text`. Confirm the active and disabled paths, terminal transitions, and independent destination states.
- [X] T004 Check the implementation of the [persistent log model](data-model.md#persistent-log) in `src/Start-SolutionBootstrapper.ps1` against the framing and failure rules in `specs/002-console-logging/contracts/console-logging.md`. Review per-event append, bounded tail inspection, flush and disposal, direct safe warning, and failure isolation.

## Phase 3 — User Story 1, Capture a debugging session (P1, MVP)

**Goal** — Reconstruct a welcome interaction from opt-in JSON.

**Independent test** — Run with JSON enabled and synthetic input. Reconstruct the complete interaction in order, excluding the banner. Verify that designated sensitive values are absent and failed or cancelled reads have no completion record.

- [X] T005 [P] [US1] Verify the enabled-session contract assertions in `tests/Test-ConsoleLogging.ps1` for exact reconstruction, ordered events, blank and multiline content, Unicode, empty submissions, safe errors, and redaction. Check the distinction between an empty submission and no submission.
- [X] T006 [P] [US1] Trace the JSON event envelope implementation in `src/Start-SolutionBootstrapper.ps1` to [data-model.md](data-model.md#persisted-event-schema-version-1) for `Persisted event.schema.version`, `Persisted event.timestamp`, `Persisted event.level`, `Persisted event.message`, `Persisted event.event.name`, `Persisted event.service.name`, `Persisted event.environment`, `Persisted event.session.id`, `Persisted event.sequence`, and `Persisted event.type`.
- [X] T007 [US1] Trace capture, pre-render redaction, and completion in `src/Start-SolutionBootstrapper.ps1` to [data-model.md](data-model.md#persisted-event-schema-version-1) for `Persisted event.content`, `Persisted event.stream`, `Persisted event.redacted`, `Persisted event.outcome`, and `Persisted event.reason`. Follow owned output and Read-Host outcomes through the recorder and check banner exclusion and ordinary stream routing.

## Phase 4 — User Story 2, Choose logging per run (P2)

**Goal** — Give operators predictable control over retention.

**Independent test** — Omit the switch and pass explicit false with absent and seeded logs. Verify zero creation, identical bytes and modification times, and unchanged welcome and exit outcomes.

- [X] T008 [P] [US2] Verify omitted and explicit-false switch scenarios in `tests/Test-ConsoleLogging.ps1`, including each destination independently, absent and seeded files, and unchanged bytes and modification times. Trace the disabled path in `src/Start-SolutionBootstrapper.ps1` to confirm it bypasses file access.
- [X] T009 [P] [US2] Verify the exact welcome fixture and bounded redirected-input failure checks in `tests/Test-WelcomeScript.ps1` against `specs/001-welcome-script/contracts/console.md`. Compare enabled and disabled outcomes using the logging harness results without treating redirected input as a successful acknowledgement.
- [X] T010 [P] [US2] Reconcile logging usage and the stale PowerShell 7 validation statement in `README.md` with `specs/002-console-logging/contracts/console-logging.md` and `specs/002-console-logging/validation.md`. Cover explicit false syntax, independent switches, fixed paths, append behavior, free-text privacy, and operator-managed deletion.

## Phase 5 — User Story 3, Retain debugging history (P3)

**Goal** — Preserve existing history and contain a recording fault.

**Independent test** — Seed a file and run twice from different working folders. Verify the exact original prefix and two distinct sessions beside the script. Force create and append failures, observe one warning per failed destination and no more attempts in that run, then prove a new run can record.

- [X] T011 [P] [US3] Review seeded-prefix, distinct-session and working-folder assertions in `tests/Test-ConsoleLogging.ps1`. Check coverage for a missing trailing LF and an opaque foreign or partial tail.
- [X] T012 [US3] Review create and append failure assertions in `tests/Test-ConsoleLogging.ps1` and the controlled recovery boundary in `tests/ConsoleLoggingHost.cs`. Verify one safe warning for a lone failed JSON writer, preserved prior bytes and ordinary outcomes, no resumed writes after mid-run recovery, and success on the next invocation. Check both directions of writer isolation and the two-warning contract when both writers fail.
- [X] T013 [P] [US3] Check the retention, partial-write recovery, sequential-use, and rollback guidance in `docs/decisions/welcome-script.md` against `specs/002-console-logging/contracts/console-logging.md`. Confirm that rollback leaves histories intact and the operator manages access and deletion between runs.

## Phase 6 — Polish and cross-cutting verification

- [X] T014 Run the four harness commands in `specs/002-console-logging/quickstart.md` using Windows PowerShell and PowerShell 7 where installed. Verify JSON schema 1 and the 0.3.0 display fixture, plus text-only and combined runs, local UTC offsets, multiline prefixes, redaction, and independent failures. Record results in `specs/002-console-logging/validation.md`.
- [X] T015 Run the real-terminal scenarios in `specs/002-console-logging/quickstart.md` and `specs/001-welcome-script/quickstart.md` in available hosts. Record waits, Enter, cancellation, EOF, exit behavior, and unavailable hosts in `specs/002-console-logging/validation.md`. Use synthetic input and preserve existing histories. Keep execution policy and installed dependencies as configured.
- [X] T016 Review recorded evidence against SC-001 through SC-005 in `specs/002-console-logging/spec.md` and note any unresolved checks in `specs/002-console-logging/validation.md`. Preserve dated results and distinguish automated evidence from keyboard observations.

## Dependencies and execution order

```text
T001 + T002 -> T003 -> T004
T004 -> US1 (T005 || (T006 -> T007))
T004 -> US2 (T008 || T009 || T010)
T004 -> US3 (T011 -> T012, T013 independently)
US1 + US2 + US3 -> T014 -> T015 -> T016
```

All three stories use the existing recorder, and their acceptance fixtures are independent. Execute in priority order when working alone. Coordinate any changes to the shared harness or entry point before rerunning checks.

## Parallel examples by story

- **US1** — Review the capture assertions in T005 alongside the separate production envelope review in T006. Follow the event path in T007 after T006.
- **US2** — Review opt-out behavior and the welcome harness in T008 and T009 while updating README usage in T010.
- **US3** — Review append and recovery assertions in T011 then T012 while independently checking the runtime decision in T013.

## Implementation strategy

1. Complete setup, foundation, and US1 for the MVP. Demonstrate ordered, redacted JSON capture for one explicitly enabled session.
2. Verify per-run choice with US2 and retained history and fault recovery with US3.
3. Run the compatibility and terminal checks and reconcile the results with the specification. The scope keeps the existing app version, switches, schema, and runtime layout.

## Phase 7: Convergence

- [X] T017 Assert the complete 14-event JSON sequence in `tests/Test-ConsoleLogging.ps1`, including all 11 output calls in display order, the submission after the prompt and the final completion. Check that failed reads record the safe diagnostic and authored stderr error in order without completion, distinguishing submitted Ctrl+Z from no submission per T005, FR-004, SC-001 and SC-005 (partial)
- [X] T018 Check the exact CRLF boundary after unterminated seeds and the absence of an extra separator after LF in `tests/Test-ConsoleLogging.ps1`. Compare the first run's bytes after the second append and verify two complete sessions with distinct IDs beside the script across working folders per T011, FR-006 and SC-003 (partial)
- [X] T019 Isolate each recording failure in `tests/Test-ConsoleLogging.ps1` by checking only newly appended records for the healthy writer's fresh start and completion. Count calls at each injected failure boundary through subsequent input and completion to prove zero retries independently of warning counts per T012, FR-009 and SC-004 (partial)
- [X] T020 Exercise each omitted and explicitly false switch while the other writer is enabled in `tests/Test-ConsoleLogging.ps1`. Verify the disabled file stays absent or retains its seeded bytes and modification time while the enabled file records the current session per T008, FR-002 and SC-002 (partial)
- [X] T021 Add a failing `fi-FI` text timestamp regression in `tests/Test-ConsoleLogging.ps1` that restores the original culture. Format the local clock and offset in `src/Start-SolutionBootstrapper.ps1` using invariant `HH:mm:ss zzz` with literal colons, preserving local daylight-saving rules and UTC JSON. Rerun both harnesses on both runtimes and record results in `specs/002-console-logging/validation.md` per T014 and the plan's text compatibility decision (partial)
- [ ] T022 Run the logging and welcome quickstart keyboard checks in the actual VS Code PowerShell extension host and the unsupported-host check in Windows PowerShell ISE. Append dated host, runtime, commands, timing, outcomes and any specific blockers to `specs/002-console-logging/validation.md`, preserving prior evidence and operator histories per T015 and T016 (partial)

## Phase 8: Convergence

- [X] T023 CRITICAL Make the baseline local-clock assertion in `tests/Test-ConsoleLogging.ps1` independent of the caller's culture. Reproduce the failure with `fi-FI` active before the first clock check, then format expected local times with invariant culture and literal colons while retaining the UTC offset. Verify the harness under the default culture and `fi-FI` on Windows PowerShell 5.1 and PowerShell 7, restore the original culture and record results in `specs/002-console-logging/validation.md` per Constitution III, T014 and T021 (contradicts)
- [ ] T024 Complete the VS Code portion of T022 in the actual PowerShell extension host using both feature quickstarts and isolated synthetic histories. Record the host, runtime, commands, 30-second wait, typing before Enter, return within one second of Enter, cancellation, EOF, caller usability and logging outcomes in a dated entry in `specs/002-console-logging/validation.md`. Identify any blocked checks explicitly per T015, T016 and T022 (partial)
- [ ] T025 Complete the ISE portion of T022 from the Windows PowerShell ISE console pane following `specs/001-welcome-script/quickstart.md`. Verify the actionable `host.unsupported` failure within five seconds without a blocking read and confirm ISE remains usable. Append the date, host, runtime, command, elapsed time and outcome or specific blocker to `specs/002-console-logging/validation.md` per T015, T016 and T022 (partial)
