# Feature Specification: Console Logging

**Feature Branch**: `feat-script-log` (existing branch; no branch hook configured)

**Created**: 2026-12-23

**Status**: Draft

**Input**: User description: "The script writes all console inputs and outputs to a log file for debugging. The log is enabled or disabled via an execution parameter (default is disabled). The log is created in the same folder as the executable. If a log file already exists, new logs will be appended to the existing file."

## Clarifications

### Session 2026-12-23

- Q: If writing to the log fails during a run, should the script stop recording for that run or retry on later console events? → A: Stop recording for the remainder of the run; warn once and continue normal operation.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Capture a debugging session (Priority: P1)

As an operator investigating a problem, I enable logging at startup to review console interactions afterward.

**Why this priority**: Recording the interaction provides the core debugging value.

**Independent Test**: Run with synthetic input and logging enabled, then compare the log with the console interaction.

**Acceptance Scenarios**:

1. **Given** no existing log, **When** an enabled run displays the welcome and accepts input, **Then** a log beside the script contains every displayed line except the decorative ASCII header and submitted input in order.
2. **Given** enabled logging, **When** blank input, multiline output or non-ASCII text occurs, **Then** the content is preserved and empty input is distinguishable from no input.
3. **Given** enabled logging, **When** errors or warnings appear, **Then** they are recorded and distinguishable from ordinary output and input.
4. **Given** a designated sensitive interaction, **When** it is recorded, **Then** a redaction indicator replaces its sensitive content.

---

### User Story 2 - Choose logging per run (Priority: P2)

As an operator, I choose whether to retain console interactions, with recording disabled unless explicitly enabled.

**Why this priority**: Operators need predictable control of persistent debugging records.

**Independent Test**: Run with logging omitted and explicitly disabled, with and without an existing log.

**Acceptance Scenarios**:

1. **Given** no log, **When** logging is omitted or disabled, **Then** no log is created.
2. **Given** an existing log, **When** logging is disabled, **Then** its bytes and modification time remain unchanged.
3. **Given** identical interactions, **When** logging is enabled or disabled, **Then** welcome text, input handling and exit outcomes remain the same, apart from logging-failure warnings.

---

### User Story 3 - Retain debugging history (Priority: P3)

As an operator, I want subsequent runs appended to the same log without losing earlier evidence.

**Why this priority**: Repeated sessions support investigation across runs.

**Independent Test**: Seed a log and perform two enabled runs from different working folders; verify the seed and both sessions remain beside the script.

**Acceptance Scenarios**:

1. **Given** an existing log, **When** another enabled run occurs, **Then** all existing bytes remain unchanged and new records follow them with distinguishable session boundaries.
2. **Given** a working folder different from the script folder, **When** logging is enabled, **Then** the log is still written beside the script.
3. **Given** an unwritable folder, locked log or exhausted storage, **When** recording fails, **Then** exactly one clear console warning identifies recording as unavailable or incomplete, recording stops for the remainder of the run, and the normal script interaction continues without further logging attempts even if storage becomes writable again.

### Edge Cases

- Empty submitted lines are recorded; keystrokes and edits before submission are not separate input events.
- Existing content without a trailing line break is preserved; appended records remain distinguishable.
- Write failures must not truncate existing content or silently redirect logging elsewhere.
- Normal completion closes a session. Cancellation or forced termination can leave an incomplete final session without invalidating earlier persisted records.
- The first create or write failure disables recording for the remainder of that run and produces exactly one console warning. Later events, including session completion, make no further logging attempts; a subsequent enabled run may attempt recording again.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The script MUST provide an execution parameter to enable or disable logging for that run, defaulting to disabled when omitted.
- **FR-002**: Disabled logging MUST create no log and MUST NOT modify an existing log.
- **FR-003**: Enabled logging MUST create or append to one consistently named log in the folder containing the executed script, independently of the working folder.
- **FR-004**: While recording remains active, enabled logging MUST record all script-owned console output, including prompts, blank lines, warnings and errors, and every submitted input line in interaction order, subject to FR-008. The decorative ASCII header and logging-failure warning are excluded.
- **FR-005**: Records MUST preserve multiline and non-ASCII content and distinguish an empty submitted line from no input event.
- **FR-006**: Appending MUST preserve all existing bytes and previous sessions. The script MUST NOT automatically clear, rotate or delete the log.
- **FR-007**: Records MUST identify time, session, input/output type and severity where applicable. Sessions MUST have a distinguishable start. Each successfully recorded session start MUST have a corresponding end on normal completion only if recording remains active.
- **FR-008**: Logs MUST exclude secrets and sensitive data. Designated sensitive interactions MUST retain a redacted event instead of sensitive content. Usage guidance MUST warn that arbitrary free-text input can be retained and must not contain secrets.
- **FR-009**: The first log create or write failure MUST produce exactly one clear console warning that recording is unavailable or incomplete and MUST disable recording for the remainder of that run. No further logging attempts or logging-failure warnings may occur in that run, even if storage recovers. A subsequent enabled run may attempt recording again. Logging failure alone MUST NOT cause script failure or change the normal interaction.
- **FR-010**: Logging MUST preserve existing welcome text, input semantics and exit outcomes, except for FR-009 warnings and the application version changing to 0.2.0.
- **FR-011**: Usage guidance MUST explain the parameter, default, location, append behavior, redaction boundaries and operator-managed deletion.

### Key Entities *(include if feature involves data)*

- **Session**: One execution with a distinguishable identity, start time and completion state.
- **Console event**: An ordered input or output event with time, session, content, type and applicable severity; sensitive content is redacted.
- **Log file**: The local persistent history containing appended sessions, owned and managed by the operator.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Enabled acceptance runs retain 100% of expected output and submitted input events in order, with designated sensitive test values redacted.
- **SC-002**: All default and explicitly disabled acceptance runs create zero logs and leave existing log bytes and modification times unchanged.
- **SC-003**: Two enabled runs preserve 100% of seeded file bytes and add two distinguishable sessions in the same file beside the script, including runs from another working folder.
- **SC-004**: Every create and append failure check produces exactly one recording warning and zero subsequent logging attempts in that run, including after storage recovers, while preserving the normal interaction and exit outcome. A subsequent enabled run with writable storage records normally.
- **SC-005**: A reviewer can reconstruct the welcome excluding its decorative ASCII header, submitted response and normal completion of a synthetic session using only its log.

## Assumptions

- Executable means the current script entry point. Packaged executables are outside scope.
- Capture covers script-owned output and completed input submissions, not unrelated terminal activity, command history or individual keystrokes.
- The current acknowledgement prompt requests no sensitive data. Automatic discovery of arbitrary secrets in free text is not assumed; designated sensitive prompts or fields require redaction before persistence.
- Planning will define the stable filename and exact parameter spelling; configurable paths are outside scope.
- Sessions are sequential; coordination of simultaneous writers is outside scope.
- Operators manage local access, retention and deletion while the script is stopped. Append-only growth is accepted; central collection, audit guarantees, backup and automatic retention are outside scope.
- Guaranteed capture during forced termination or power loss is outside scope.
- Existing runtime and host support remain in effect. Planning must reconcile the earlier discard-input decision, define the log contract under the structured logging standard, and address storage risks and compatibility.
- Implementation and changes to existing runtime decisions belong to later phases. No application behavior changes in this specification phase.
