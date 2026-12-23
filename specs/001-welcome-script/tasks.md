# Tasks: Welcome Script

**Input**: Design documents in specs/001-welcome-script/

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [console contract](contracts/console.md), [quickstart.md](quickstart.md)

**Validation**: Implement only the small dependency-free harness specified by the plan and constitution's behavior-verification requirement. Acceptance scenarios are defined in spec.md. Real terminal validation supplements automation; no framework, unit-test layer or coverage quota is introduced.

**Organization**: One P1 story, US1: Read and Dismiss the Welcome Message. Paths below are repository-relative. Implementation status is recorded below; T009 retains outstanding runtime/host acceptance checks.

## Format: `[ID] [P?] [Story] Description`

[P] marks tasks that can run concurrently after their stated prerequisites, using different files. [US1] labels every user-story task. Execute tasks in order unless an explicit parallel opportunity is described.

## Path Conventions

Production entry point: src/Start-SolutionBootstrapper.ps1. Validation harness: tests/Test-WelcomeScript.ps1. Feature evidence: specs/001-welcome-script/validation.md. Repository governance remains in AGENTS.md and docs/decisions/.

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Establish the documented layout and runtime context without adding dependencies.

- [X] T001 Record the actual host, installed runtime versions, Windows target, source/test layout, Onyx Open Labs ownership, constitution 0.5.0 and applicable standard versions from plan.md in docs/decisions/welcome-script.md; identify PowerShell 7 as unverified if unavailable, and create src/ and tests/ for the planned files without installing anything.

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Make local governance discoverable before implementation. No runtime infrastructure is needed for this feature.

- [X] T002 Create or carefully update AGENTS.md to index .specify/memory/constitution.md, docs/standards/README.md, .agents/skills/onyx-standards/SKILL.md and docs/decisions/welcome-script.md; preserve any existing guidance and state the selected native run/validation workflow without inventing commands.

**Checkpoint**: T001 and T002 complete; story work can begin. No database, identity, network, configuration service or entity layer applies.

## Phase 3: User Story 1 - Read and Dismiss the Welcome Message (Priority: P1) MVP

**Goal**: Display the literal ASCII header, publisher/licence/repository subheading, greeting and prompt; pause for Enter; finish safely or fail promptly when input is unavailable.

**Independent Test**: Run src/Start-SolutionBootstrapper.ps1 in a real supported console, compare content/order with spec.md, wait 30 seconds, type text without Enter, then press Enter and verify completion within one second with the existing shell still usable. Repeat with empty Enter and cancellation; verify the failure contract using the child-process harness.

### Contract Validation for User Story 1

- [X] T003 [US1] Create tests/Test-WelcomeScript.ps1 using native parser checks and a real child process of the runtime executing the harness; assert exact banner/subheading/greeting/prompt order, nonzero exit, a single JSON failure event with required fields and input.redirected reason, and completion within five seconds when stdin is redirected and left open. Include a separate redirected-newline case, asynchronous output draining to avoid pipe deadlocks, a bounded timeout and cleanup limited to the test child; capture and record its failing baseline before T004 starts and do not count redirected input as interactive success.

### Implementation for User Story 1

- [X] T004 [US1] Create src/Start-SolutionBootstrapper.ps1 with the exact six-line ASCII header in literal text, both publisher subheading lines, welcome message and separate Press Enter to exit. prompt in contracts/console.md order; preserve characters and leading spaces, output each element once and introduce no modules or external actions (FR-001, FR-002, FR-007, FR-008; SC-001).
- [X] T005 [US1] Add host/input eligibility checks and one blocking console line read in src/Start-SolutionBootstrapper.ps1 following data-model.md transient states and contracts/console.md; distinguish null EOF from empty Enter, ignore preceding submitted text, return normally on acknowledgement, allow host cancellation, and reject redirected stdin or hosts without usable console input before blocking without retries or automatic timeout (FR-003, FR-004, FR-006).
- [X] T006 [US1] Add one safe JSON failure event to stderr and a terminating script error in src/Start-SolutionBootstrapper.ps1 as defined by contracts/console.md, including UTC timestamp, Error level, actionable message, stable event/service/environment and reason fields; never include raw entered text or sensitive exception details, and preserve caller-shell survival without process termination APIs (FR-006; SC-004).
- [X] T007 [US1] Run tests/Test-WelcomeScript.ps1 under each installed supported runtime and record commands, versions, output, timing, failure-before-implementation evidence and final results in specs/001-welcome-script/validation.md; fix relevant defects in src/Start-SolutionBootstrapper.ps1 or tests/Test-WelcomeScript.ps1 and rerun affected checks, recording unavailable runtimes as blocked rather than passed.

**Checkpoint**: Automated failure/format checks pass on available runtimes; US1 is ready for real-terminal acceptance. No persisted data fields exist in data-model.md, so entity-field constraint citations are inapplicable.

## Phase 4: Polish & Cross-Cutting Concerns

**Purpose**: Document the delivered behavior and verify the complete interaction.

- [X] T008 [P] Update README.md with actual layout, runtime/console prerequisites, call-operator and -NoProfile -File launch commands, native harness commands, no-build/no-restore setup, Enter behavior, redirected-input limitations, GitHub link, MIT licence, ownership and links to the decision/validation guides; preserve useful existing content and do not change execution policy.
- [ ] T009 [P] Execute the real-terminal scenarios in specs/001-welcome-script/quickstart.md and record evidence in specs/001-welcome-script/validation.md: exact display, 30-second idle wait, text without Enter, empty Enter, text plus Enter, repeated runs, Ctrl+C, EOF, an unsupported-host run (Windows PowerShell ISE without console input, per quickstart.md), successful -File exit 0, unsuccessful -File exit and existing-shell survival after both acknowledgement and failure. Check keyboard-only readability without color. Record unavailable terminal/runtime cases as blocked; do not mark this task complete while material acceptance checks remain blocked.
- [X] T010 Review src/Start-SolutionBootstrapper.ps1 and tests/Test-WelcomeScript.ps1 for no runtime file/configuration writes, network/browser activity, elevation, policy changes, input evaluation, polling or unexpected post-acknowledgement actions; recheck FR-001 through FR-008 and SC-001 through SC-004, record applicability and review findings in specs/001-welcome-script/validation.md, and resolve defects within scope.
- [X] T011 Reconcile specs/001-welcome-script/quickstart.md and docs/decisions/welcome-script.md with implemented commands and evidence, recheck plan.md constitution gates and documentation links, and summarize completed, failed, skipped and blocked checks in specs/001-welcome-script/validation.md; do not claim PowerShell 7 compatibility was verified without running it, and leave release/publishing outside this feature.

## Dependencies & Execution Order

### Phase Dependencies

Setup T001 -> foundation T002 -> US1 T003-T007 -> polish T008-T011.

### User Story Dependencies

US1 is the only story and has no other story dependencies. All eight functional requirements belong to it. No model or service tasks are required.

### Within the Story

T003 depends on T002 and must capture its failing baseline before T004 starts. T004 depends on completion of T003. T005 depends on T004; T006 depends on T005. T007 depends on T003 and T006 and must pass before polish acceptance. T008 and T009 can run together after T007. T010 follows T008/T009; T011 follows T010. Do not let concurrent tasks write validation.md together; evidence writers T007, T009, T010 and T011 are sequential.

```text
T001 -> T002 -> T003 -> T004 -> T005 -> T006 -> T007
     -> [T008 || T009] -> T010 -> T011
```

### Requirement Coverage

| Requirement | Implement / verify |
| --- | --- |
| FR-001/002/007/008, SC-001 | T003, T004, T007, T009 |
| FR-003/004, SC-002/003 | T005, T009 |
| FR-005 | T004-T006, T010 |
| FR-006, SC-004 | T003, T005-T007, T009 |

### Parallel Opportunities

T003 through T007 are sequential to preserve the failing baseline and avoid production-file conflicts. T008 documentation can run alongside T009 acceptance once the implementation is stable. Parallel markers describe scheduling options and do not require spawning agents.

## Parallel Example: User Story 1

```text
After T007:
  T008: Update README.md.
  T009: Perform terminal acceptance and write validation.md.
```

## Implementation Strategy

### MVP First (User Story 1 Only)

Complete setup and foundation, then deliver US1 as the entire MVP: literal branding, licence/repo text, greeting, Enter pause, clean completion and safe input failure. Complete T007 before terminal acceptance. Demo only behavior actually verified; do not publish or deploy as part of these tasks.

### Incremental Delivery

Establish context, add display content, add input/failure behavior, run automated checks, then verify real terminal outcomes and finish documentation. The feature has no additional stories to add. A successful automated failure test does not replace the real interactive journey.

## Notes

- Do not create a database, application layers, package manifest, install step or persistent logging store.
- Respect existing execution controls and report blocked checks honestly.
- Preserve the supplied ASCII art exactly; do not redraw it during implementation.
- Check tasks only when their described work and evidence are complete.
