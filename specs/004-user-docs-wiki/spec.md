# Feature Specification: User Documentation Wiki

**Feature Branch** `feat/user-docs-wiki`

**Created** 2026-12-24

**Status** Draft

**Input** Publish user documentation for the Solution Bootstrapper to the project's GitHub Wiki. Explain how to run and maintain the app. Include technical details only when users need them to complete those tasks.

## User Scenarios & Testing

### User Story 1 - Run the bootstrapper (Priority P1)

As a first-time user, I want to find the wiki from the project repository and follow its instructions so I can run the bootstrapper in the intended directory.

**Why this priority**  
Users need to choose the right directory and understand the prompt before they can use the bootstrapper confidently.

**Independent Test**  
Start at the project repository as an intended reader, open the wiki, and follow the instructions in a supported terminal with a disposable target directory.

**Acceptance Scenarios**

1. **Given** a reader with access to the project repository, **when** they follow the repository's documentation link, **then** they reach the published wiki and can find the run instructions.
2. **Given** a first-time user with a copy of the project, **when** they follow the run instructions, **then** they can identify a supported terminal, choose the intended working directory, and reach the bootstrapper prompt.
3. **Given** the bootstrapper prompt, **when** the user follows the documented choices to exit or confirm initialization, **then** they can predict which choice leaves the target untouched with logging off and which creates missing folders and the repository structure guide.

### User Story 2 - Troubleshoot and maintain the bootstrapper (Priority P2)

As a user responsible for a local copy, I want to know how to recover from common failures and manage optional diagnostic logs so I can keep using the bootstrapper.

**Why this priority**  
Users need a recovery path when a run fails and clear guidance on handling the logs they choose to create.

**Independent Test**  
Use the wiki to work through an unsupported terminal and a conflicting destination, then enable, locate, and remove a diagnostic log in a disposable copy.

**Acceptance Scenarios**

1. **Given** an unsupported terminal or a destination conflict, **when** the user finds the matching symptom in the wiki, **then** they can switch to a supported terminal or correct the destination and retry.
2. **Given** a user who needs diagnostics, **when** they follow the logging instructions, **then** they can enable either available format, locate its file, understand what it may retain, and remove it between runs when no longer needed.

### Edge Cases

- A user launches the script from one directory to initialize another. The guide identifies the current working directory as the target and shows how to select it before launching.
- The destination already contains files or a previous run was interrupted. The guide explains that existing files are preserved, identifies the generated guide, and explains when retrying fills in missing items.
- A user has only one supported runtime installed. The guide identifies which launch example applies to that runtime.
- A user needs to share a diagnostic log. The guidance calls out retained input and how to handle potentially sensitive contents before sharing.

## Requirements

### Functional Requirements

- **FR-001** The project MUST publish the user guide on its GitHub Wiki and provide a working link from the repository README. Readers with the project's intended access MUST be able to open the guide.
- **FR-002** The guide MUST explain the bootstrapper's purpose, supported terminals and runtimes, prerequisites, and how to launch it with the project's existing execution policy.
- **FR-003** The guide MUST show how to select the target directory, exit at the prompt, confirm initialization, and recognize the expected folders and the generated repository structure guide. It MUST explain what happens to existing files.
- **FR-004** The guide MUST describe recognizable symptoms and recovery steps for unsupported input, destination conflicts, and write failures. It MUST explain when a corrected run can add missing items.
- **FR-005** The guide MUST explain that logging is opt-in, how to enable and locate each available log format, what each format may retain, and how to manage log access, sharing, and cleanup.
- **FR-006** The guide MUST match the version it documents and limit technical detail to what readers need to run the bootstrapper, resolve a problem, or maintain a local copy.

## Success Criteria

### Measurable Outcomes

- **SC-001** A reader with the intended repository access reaches the published guide using one link from the README.
- **SC-002** A first-time reviewer using only the guide completes both documented prompt paths in a disposable directory. With logging off, exiting leaves the target untouched and confirming produces the documented folders and guide.
- **SC-003** A reviewer finds an actionable next step in the wiki for all three documented failure categories and can locate and remove a log for each available format.
- **SC-004** A documentation review confirms that every command and outcome matches the documented version and that every technical explanation supports an identifiable user task.

## Assumptions

- The guide covers the bootstrapper version the repository presents to users when the wiki is published.
- Maintenance means operating a local copy, troubleshooting runs, and managing diagnostic logs. Contributor workflows, application internals, and changes to the bootstrapper are outside this feature's scope.
- Publication requires an enabled project wiki and a publisher with write access. The wiki follows the project's intended visibility.
