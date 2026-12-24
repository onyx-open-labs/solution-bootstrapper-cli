# Tasks for the User Documentation Wiki

**Inputs** — [Specification](spec.md), [plan](plan.md), [research](research.md), [artifact model](data-model.md), [publication contract](contracts/wiki-guide.md), and [validation quickstart](quickstart.md).

**Task format** — A `[P]` task can run alongside other tasks in its wave. `[US1]` and `[US2]` identify the reader scenario. Each task names its delivery or verification path. The shared guide draft belongs to Phase 2. Story phases verify their own sections and return any corrections to that draft before publication.

## Phase 1 — Setup

**Files** — `specs/004-user-docs-wiki/research.md` (reference).

**Wave 1 — Establish the delivery baseline**

- [x] **T001** Confirm the reader-facing app version and pin the source tag or commit using `README.md` and `src/Start-SolutionBootstrapper.ps1`. Check wiki enablement, existing pages and publisher access against `specs/004-user-docs-wiki/research.md`. Record any publication blocker for T011. — verify: the version agrees across the two sources and the wiki prerequisites have known outcomes.

## Phase 2 — Foundational

**Files** — `docs/user-guide.md`.

**Wave 1 — Draft the versioned guide**

- [x] **T002** Create `docs/user-guide.md` with the covered app version, a link to the pinned source revision and headings for running, troubleshooting and logs, as defined in `specs/004-user-docs-wiki/data-model.md` under **Guide source** and in `specs/004-user-docs-wiki/contracts/wiki-guide.md` (FR-006). — verify: the source link identifies the revision from T001 and the headings map to reader tasks.

**⟶ Wait for Wave 1 to finish, then**

**Wave 2 — Write the run instructions**

- [x] **T003** Add the purpose, prerequisites, supported interactive hosts and Windows PowerShell 5.1 and PowerShell 7 launch instructions in `docs/user-guide.md`. Show how to select the working directory and invoke the script by full path under the existing execution policy using `specs/001-welcome-script/contracts/console.md` (FR-002). — verify: the examples reach the prompt in the selected target from each available supported runtime.

**⟶ Wait for Wave 2 to finish, then**

**Wave 3 — Explain prompt outcomes**

- [x] **T004** Document Enter to exit with logging off, `yes` to initialize, the expected folders and generated repository structure guide, and preservation of existing files in `docs/user-guide.md`, using `specs/003-scaffold-folders/contracts/scaffold.md` (FR-003). — verify: the examples distinguish the untouched target from the initialized target and explain what survives a rerun.

**⟶ Wait for Wave 3 to finish, then**

**Wave 4 — Write troubleshooting**

- [x] **T005** Document the symptoms and corrective steps for unsupported input, destination conflicts and write failures in `docs/user-guide.md`. Explain conflict preflight, possible partial writes and when a corrected retry fills in missing items using the console and scaffold contracts (FR-004). — verify: each failure has a recognizable symptom, an actionable recovery step and an expected retry outcome.

**⟶ Wait for Wave 4 to finish, then**

**Wave 5 — Write logging guidance**

- [x] **T006** Document both opt-in switches, log filenames and locations, format-specific retained data, log-write warnings, access restrictions, review before sharing, and deletion between runs in `docs/user-guide.md`, using `specs/002-console-logging/contracts/console-logging.md` (FR-005). — verify: a reader can enable each format independently, find the resulting file, identify what it retains and remove it.

## Phase 3 — User Story 1 · Run the bootstrapper (P1, MVP)

**Files** — `tests/Test-WelcomeScript.ps1` and `tests/Test-ConsoleLogging.ps1` (existing harnesses). The guide draft has its owner in Phase 2. The public reader-path check for FR-001 runs at T013.

**Goal** — A first-time reader can choose the target and run the documented version from a supported host.

**Independent test** — Follow the run section in a supported interactive terminal with a disposable target. Exit with Enter, then relaunch, confirm with `yes` and compare the result with the guide.

### Tests

**Wave 1 — Establish the runtime baseline**

- [x] **T007** [US1] Run the existing `tests/Test-WelcomeScript.ps1` and `tests/Test-ConsoleLogging.ps1` harnesses using the exact commands in `specs/004-user-docs-wiki/quickstart.md` for each installed supported runtime (FR-002, FR-003). — verify: parsing, unsupported input and the scaffold and logging checks agree with the pinned runtime baseline.

**⟶ Wait for Wave 1 to finish, then**

**Wave 2 — Follow the run instructions**

- [x] **T008** [US1] Use the supported-host, directory selection and decline/initialize scenarios in `specs/004-user-docs-wiki/quickstart.md` against the draft in disposable targets with logs off (FR-002, FR-003, SC-002). — verify: Enter leaves the target empty without log files, `yes` creates the documented layout and guide, and a rerun preserves a harmless marker in the existing guide.

**Checkpoint** — The run instructions are independently verified for a disposable target. The README-to-wiki path is verified after publication.

## Phase 4 — User Story 2 · Troubleshoot and maintain the bootstrapper (P2)

**Files** — `src/Start-SolutionBootstrapper.ps1` (runtime under test). Use separate disposable fixtures for recovery and logging. The guide draft has its owner in Phase 2.

**Goal** — A user can recover from a failed run and manage each optional diagnostic log.

**Independent test** — Follow the troubleshooting and logging sections with disposable targets and a disposable copy of the script using synthetic input.

### Tests

**Wave 1 — Check recovery and logs independently**

- [x] **T009** [P] [US2] Exercise unsupported input, a path conflict and a safely isolated write failure using `src/Start-SolutionBootstrapper.ps1` and the recovery scenarios in `specs/004-user-docs-wiki/quickstart.md` (FR-004, SC-003). — verify: switching to interactive input reaches the prompt, conflicts stop new scaffold writes, and correcting the destination lets the retry restore missing items while preserving existing files. Record any unavailable fixture as blocked.
- [x] **T010** [P] [US2] Use a separate disposable copy of `src/Start-SolutionBootstrapper.ps1` to exercise each opt-in log switch with synthetic input and follow the access, sharing and cleanup guidance in `specs/004-user-docs-wiki/quickstart.md` (FR-005, SC-003). — verify: each named file appears beside the test script, shows the documented retained input and can be removed between runs.

**Checkpoint** — The troubleshooting and log-management sections can be checked independently of the README link.

## Phase 5 — Polish and publication

**Files** — `README.md`, GitHub Wiki **User Guide**, and `specs/004-user-docs-wiki/quickstart.md` (delivery evidence).

**Wave 1 — Review and publish**

- [x] **T011** Review the draft against the pinned script, reader checks and `specs/004-user-docs-wiki/contracts/wiki-guide.md`, then publish the reviewed Markdown to GitHub Wiki **User Guide** using authorized access (FR-001, FR-006, SC-004). Preserve existing pages and add a Home link if initializing an empty wiki. Use the **Published guide** definition in `specs/004-user-docs-wiki/data-model.md` to capture the canonical URL and wiki revision. — verify: the rendered page matches the reviewed draft, every example supports a reader task, and signed-out readers can reach the canonical URL and navigate the headings and links by keyboard.

**⟶ Wait for Wave 1 to finish, then**

**Wave 2 — Link the published guide**

- [x] **T012** Add one descriptive **User Guide** link near **Run** in `README.md`, using the confirmed canonical destination and the **README entry** definition in `specs/004-user-docs-wiki/data-model.md` (FR-001). — verify: the local README link points directly to the verified wiki page and the quick start still works as written.

**⟶ Wait for Wave 2 to finish, then**

**Wave 3 — Validate delivery and record evidence**

- [ ] **T013** Verify SC-001–SC-004 using `specs/004-user-docs-wiki/quickstart.md`. Follow the public GitHub README link while signed out after delivery. Record actual results for the existing harnesses and each walkthrough, host and runtime, app version, source and wiki revisions, canonical URL and any blocked checks using the **Validation record** definition in `specs/004-user-docs-wiki/data-model.md`. Record keyboard-driven terminal checks using `specs/001-welcome-script/quickstart.md`. If publication verification fails, apply the recovery in `specs/004-user-docs-wiki/plan.md` (FR-001, FR-006). — verify: the link reaches the reviewed page in one click and the record distinguishes local results from published-page checks.

## Dependencies & Execution Order

- Setup T001 → Foundational T002 → T003 → T004 → T005 → T006.
- After the shared draft, US1 runs T007 → T008. US2 can run T009 and T010 independently in separate disposable copies and targets. US1 and US2 may overlap when their fixtures are isolated and each verifier keeps separate observations for T013.
- After both story checks and resolution of any guide corrections, Polish runs T011 → T012 → T013. Publication requires the prerequisites from T001. Finish the README link only after the canonical wiki page is verified.

## Implementation Strategy

Validate the run instructions first as the MVP reader slice. Then verify recovery and diagnostic log management independently. Deliver the complete reviewed page and README link together, using the wiki revision history or a corrected link if publication needs recovery.

## Phase 6: Convergence

- [ ] T014 Deliver the existing User Guide link in `README.md` to the public GitHub repository README, follow it in one click while signed out, and record the result and canonical destination in `specs/004-user-docs-wiki/quickstart.md` per FR-001, SC-001, US1/AC1, and T013 (missing)
- [ ] T015 Verify keyboard-only navigation of the published GitHub Wiki User Guide, including reaching the Run, Troubleshoot, and Manage diagnostic logs sections and focusing and activating the pinned source link. Record the browser, tested wiki revision, and actual results or blockers in `specs/004-user-docs-wiki/quickstart.md` per plan verification, T011, and T013 (partial)
