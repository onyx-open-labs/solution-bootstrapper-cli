# Console logging data model

One script invocation owns one state per destination. A file can contain many
sequential sessions. Each active state handles the same ordered console calls
but assigns its own identity and timestamps. See the
[contract](contracts/console-logging.md) for event names and rendering.

## Run-local session state

| Field | Meaning and constraints |
| --- | --- |
| `status` | Disabled, Active, Faulted or Completed. Disabled needs no other fields. |
| `session.id` | Fresh GUID string held as `sessionId` for one enabled destination and run. |
| `sequence` | Initially zero. Increment before each active attempt so the start event has sequence 1. |
| `warningEmitted` | Initially false. Set true on the first fault before reporting it to stderr. |
| `path` | Fixed sibling of the executed script. Never supplied by the caller or included in diagnostics. |
| `text` | Boolean selecting the human-readable rendering for the companion file. |

| Trigger | Result |
| --- | --- |
| Switch omitted or false | Disabled. Skip path construction, formatting and file access for this destination. |
| Switch true | Active before the session start attempt. |
| Start, output or input append succeeds | Stay Active. Sequence determines order even if clocks coincide. |
| Normal acknowledgement and successful completion append, flush and close | Completed. No further attempts. |
| First failed record operation, including start or completion | Faulted. Warn once. Skip all later attempts even if access returns. |
| Read failure, cancellation or forced termination | No normal end. Any active state expires with the invocation. |

Faulted and Completed are terminal for this run. The other destination has its
own transitions. A later invocation starts fresh regardless of the previous tail.
An application can succeed even when recording fails. After a close failure,
a complete line may already be visible despite the warning.

## Persisted event (schema version 1)

Each JSON line holds one object. Dotted keys are literal property names.

| Field | Type and validation |
| --- | --- |
| `schema.version` | Integer 1, independent of application version. |
| `timestamp` | UTC ISO 8601 string. |
| `level` | String, one of `Information`, `Warning` or `Error`. |
| `message` | Fixed safe description for the event. No free text or raw exception. |
| `event.name` | Stable lowercase dot-separated name from the contract. |
| `service.name` | String `solution-bootstrapper-cli`. |
| `environment` | String `local`. |
| `session.id` | GUID string shared by all JSON events in this session. |
| `sequence` | Positive integer increasing by one within a successfully recorded session. |
| `type` | String, one of `session`, `output` or `input`. |
| `content` | String required for input and output, including empty strings and embedded line breaks. |
| `stream` | Required for output only. Either `output` or `stderr`. |
| `redacted` | Boolean required for input and output. True requires `content` equal to `[REDACTED]`. |
| `outcome` | String `completed` only on normal completion. |
| `reason` | Input failure only. One of `input.redirected`, `host.unsupported`, `input.closed` or `input.read.failed`. |

Omit inapplicable fields. Replace designated content before serialization.
A literal marker typed as ordinary input still has `redacted` false. A submitted
empty line has one event with empty content. An interrupted read has none.
The session ID and sequence together identify the position of each event.
A session without a completion record provides no evidence of normal completion.

## Human-readable companion

The optional text file renders the same sanitized events into one or more
prefixed lines per event. Start and completion messages delimit a normal run.
It omits the structured session ID, sequence, date and redaction flag. Its
local clock and offset are display values. Use the JSON file for ordering,
correlation and reconstruction. The two destinations have no shared join key.

## Persistent log

Each switch selects one fixed append-only file. Preserve the entire existing
byte prefix, including partial and foreign content. New writes use the
[framing rules](contracts/console-logging.md#file-contract). Readers can skip
blank separators and flag malformed lines or unknown schemas independently.
Never reinterpret or rewrite old bytes to repair an incomplete session.

The operator owns the local history, any exports and backups. New files inherit
folder permissions. Access is never widened. Growth is unbounded until the
operator removes files between runs. Deletion loses that history and the next
enabled run creates a new file. No database, rotation, upload, migration or
automatic retention applies. Review compatibility before changing either format.
