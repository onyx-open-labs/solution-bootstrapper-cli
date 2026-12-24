# Scaffold Standard Repository Folders

**Source**: https://onyxdigital.atlassian.net/wiki/x/C4C6m

## User Scenarios & Testing

### User Story 1 - Initialize a repository layout (Priority: P1)

After the welcome, a developer can initialize the common folder layout in their current working directory and get a guide to where repository assets belong.

**Why this priority** — This is the first repository setup action available from the bootstrapper.

**Independent test** — Launch with a disposable working directory, confirm the prompt, and inspect the resulting tree and guide.

1. **Given** an interactive welcome in an empty working directory, **when** the user enters `Y` or `Yes`, **then** the common folders and one guide under `docs/` are created and the console reports the result.
2. **Given** the same prompt, **when** the user presses Enter or submits any other response, **then** the command exits without scaffolding.
3. **Given** an already initialized or partially initialized directory, **when** the user confirms again, **then** missing items are added and existing content is preserved.
4. **Given** an unusable destination, **when** the user confirms, **then** the command reports a safe failure and leaves the calling shell available.

## Edge Cases

Trim whitespace and match affirmative responses case-insensitively. Ctrl+C, EOF, and unsupported input must never authorize writes. An existing file where a folder is required, a directory where the guide belongs, or a linked scaffold path is an actionable conflict. Access failures can leave newly created empty folders, and the user can retry after correcting the problem.

## Requirements

- **FR-001** The welcome MUST offer initialization of the current filesystem directory and require explicit confirmation.
- **FR-002** Confirmation MUST create the common folders and one Markdown guide that explains the purpose of each standard folder or group and its optional variants.
- **FR-003** Initialization MUST preserve existing content, add only missing scaffold items, and create no root-level files.
- **FR-004** Initialization MUST report unusable destinations or write failures without publishing a success result or raw exception details.

## Success Criteria

- **SC-001** An empty confirmed target contains every common folder and exactly one file under `docs/`.
- **SC-002** Declining, cancelling, or using redirected input leaves the target empty.
- **SC-003** Repeated runs preserve guide and existing file bytes, and a conflicting path causes a visible failure.

## Non-goals

- Solution or project generation, Git initialization, CI files, deployment assets, and optional toolkit installation.

## Change-level rules

- Support Windows PowerShell 5.1 and PowerShell 7 with the existing console input and optional logging mechanisms. Scaffold offline using the cited standard as the design source.

## Verification plan

Exercise confirmation, decline, repeat, conflict, cancellation, and redirected input through the normal script entry point. Run the existing welcome and logging checks with both supported runtimes. Record terminal results against the project quickstart.

## Assumptions

- The working directory is the destination. The common scaffold includes `.github/workflows/`, `docs/` and its six standard subfolders, `src/`, `tests/`, `build/`, and `deploy/`. The guide covers optional subfolders and alternatives that depend on later tooling or project choices.
- The generated guide is `docs/repository-structure.md`. A regular guide already at that path is preserved.
