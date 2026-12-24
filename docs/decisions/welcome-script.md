# Welcome script baseline

Date: 2026-12-23. Owner: Onyx Open Labs. Adoption follows merge to main.

Use one offline PowerShell script in src/ and a dependency-free behavioral harness in tests/.
No build, restore, network services or deployment are required. Storage is optional for local debugging. The console contract
is in specs/001-welcome-script/contracts/console.md. Preserve LICENSE with the source.

Target Windows console hosts with Windows PowerShell 5.1 compatibility and PowerShell 7
as an additional validation target. Discovered local runtime: 5.1.26100.10248, ConsoleHost.
PowerShell 7.6.6 is now installed; both automated harnesses and basic real-terminal acknowledgement checks pass (see the validation records). Dot-sourcing and hosts without
usable console input are unsupported. Do not modify execution policy.

Apply constitution 0.5.0 and standards index 0.3.0. Topic baselines: repository 0.2.0,
coding 0.2.0, testing 0.2.0, errors 0.1.2, logging 0.1.2, security 0.2.0,
documentation 0.1.2, delivery 0.3.0, contracts 0.1.0, dependencies 0.1.0, release 0.1.0.

Plain text is user interface output; input failures produce safe structured stderr diagnostics.
Console input is never evaluated; it is discarded by default and retained only by opt-in
console logging. No identities, requested secrets, audits, service availability or remote
correlation apply. Local debugging history is persistent state when enabled.
Use native parsing and child-process checks for failure and exact display; use real terminal
checks for keyboard interaction. No general test framework is justified for this scope.
Record actual outcomes and limitations in specs/001-welcome-script/validation.md.

Use Read-Host for host-aware input and Ctrl+C; recognize character 26 as Windows console EOF.
This replaces the initially researched Console.ReadLine after terminal verification.

Initial application version: 0.1.0, approved by the user. Use semantic versioning for application changes, independently of governance versions. The appVersion constant in src/Start-SolutionBootstrapper.ps1 defines the displayed version; keep the console contract and specification fixture aligned when it changes.

## Optional console logging (0.2.0)

The additive logging release uses app version 0.2.0. `-EnableLogging` appends UTF-8 JSON lines
to `Start-SolutionBootstrapper.log` beside the executed script; omission or explicit false
does not access the file. See the [logging contract](../../specs/002-console-logging/contracts/console-logging.md)
for schema and capture boundaries. This supersedes the original unconditional no-storage
and discarded-input assumptions. Apply data lifecycle standard 0.1.0 to this local history.

Keep a single script with small recording helpers and no logging dependency. Use explicit
input/output boundaries rather than a host transcript. Session IDs correlate records locally.
Designated sensitive content is redacted before serialization; arbitrary acknowledgement
text is retained without automatic secret discovery. Warn operators in usage guidance not
to submit secrets. Logs are ignored by source control and inherit script-folder ACLs.

Sequential sessions are supported. Operators own access, sharing, backups, unbounded file
growth and deletion between runs. No automatic rotation, central collection or audit guarantee.
Preserve prior bytes, including partial/foreign content. On first recording failure warn once
and stop recording for that run; a subsequent run can recover. Forced termination or storage
failure can leave a partial final record. Rollback to the prior script leaves logs untouched;
no migration is required. Do not alter existing file permissions or elevate to enable logging.

Record logging implementation checks in specs/002-console-logging/validation.md; keep earlier
welcome evidence as historical results. Controlled-host checks do not substitute for terminal
verification of Read-Host, Enter, cancellation and EOF.

## Optional text logging (0.3.0)

Add independent `-EnableTextLogging` for human troubleshooting in
`Start-SolutionBootstrapper.txt.log`. Reuse the recording and redaction boundary with
separate destination states so failures remain isolated. JSON retains its existing switch
and schema. Text uses local time in the computer's configured time zone, readable severity and messages with prefixed multiline
content. The same local retention, privacy and append rules apply. No dependencies,
migration, networking or access-control changes are needed. See the logging contract
and validation record for behavior and evidence.

## Repository folder initialization (0.4.0)

A single host-aware read now accepts `y` or `yes` to scaffold the current filesystem directory.
The script keeps its offline, single-file layout and creates the common directories and one
Markdown guide under `docs/`. Preflight detects path conflicts, and exclusive guide creation
preserves existing files. If a later operation fails, remaining folders can be added on retry.
See the [scaffold contract](../../specs/003-scaffold-folders/contracts/scaffold.md) and
[verification record](../../specs/003-scaffold-folders/validation.md).
