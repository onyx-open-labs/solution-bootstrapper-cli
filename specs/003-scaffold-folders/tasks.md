# Scaffold Standard Repository Folders Tasks

## Phase 1 — Setup

Use the installed PowerShell runtimes and existing test host.

## Phase 2 — Foundational

Reuse the current script entry point, input handling, and logging destinations.

## Phase 3 — User Story 1 — Initialize the layout

Files: `src/Start-SolutionBootstrapper.ps1`, `tests/Test-WelcomeScript.ps1`, `tests/Test-ConsoleLogging.ps1`

### Tests

**Wave 1**

- [x] **T001** [US1] Assert that default and redirected runs show the new prompt and that redirected input cannot write to the target (FR-001) · `tests/Test-WelcomeScript.ps1`

**⟶ Wait for Wave 1 to finish, then**

**Wave 2**

- [x] **T002** [US1] Drive the confirmed welcome and compare the layout and guide with the contract (FR-002) · `tests/Test-ConsoleLogging.ps1`

**⟶ Wait for Wave 2 to finish, then**

**Wave 3**

- [x] **T003** [US1] Drive decline, cancellation, and repeated confirmation against isolated destinations (FR-003) · `tests/Test-ConsoleLogging.ps1`

**⟶ Wait for Wave 3 to finish, then**

**Wave 4**

- [x] **T004** [US1] Confirm against blocked paths and assert safe failure and no completion event (FR-004) · `tests/Test-ConsoleLogging.ps1`

### Implementation

**⟶ Wait for Wave 4 to finish, then**

**Wave 5**

- [x] **T005** [US1] Integrate the scaffold and single generated guide with the welcome, input safeguards, and logs (FR-001–FR-004) · `src/Start-SolutionBootstrapper.ps1`

**Checkpoint** — Confirmed, skipped, repeated, and conflicting runs are independently reproducible.

## Phase 4 — Polish

**Wave 1**

- [x] **T006** Align invocation guidance, version fixture, console interfaces, and the terminal quickstart · `README.md`, `docs/decisions/welcome-script.md`, `specs/001-welcome-script/spec.md`, `specs/001-welcome-script/quickstart.md`, `specs/001-welcome-script/contracts/console.md`, `specs/002-console-logging/contracts/console-logging.md`

**⟶ Wait for Wave 1 to finish, then**

**Wave 2**

- [x] **T007** Run the native welcome and console logging/scaffold harnesses on both runtimes and record automated and terminal evidence for SC-001 through SC-003 · `specs/003-scaffold-folders/validation.md`

## Dependencies & Execution Order

Setup and foundational services already exist. Write the display check, add the scaffold behavior cases, then implement. Update the active usage and contracts before final verification.
