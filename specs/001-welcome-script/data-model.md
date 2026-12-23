# Data Model: Welcome Script

No domain entities, storage, identifiers, relationships, migrations or retained user data exist.

## Transient Interaction State

| State | Transition |
| --- | --- |
| Started | Display the immutable header, publisher subheading, welcome message and Enter instruction in contract order. |
| Ready to read | Check the console host and input availability before attempting a blocking read. Unsuitable input transitions to Failed. |
| Waiting | A non-null complete line, including an empty line, transitions to Completed. No automatic timeout. Cancellation terminates the interaction. |
| Completed | Return successfully to the caller with no further actions. |
| Failed | Emit one safe structured failure and terminate the script unsuccessfully, preserving an existing calling shell. |

Any submitted text is discarded, never evaluated, persisted or included in diagnostics. Immutable display content is defined in [spec.md](spec.md); observable behavior is defined in [contracts/console.md](contracts/console.md).
