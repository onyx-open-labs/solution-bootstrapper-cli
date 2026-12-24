# Console Contract: Welcome Script

## Entry Point and Support

Entry point: src/Start-SolutionBootstrapper.ps1, invoked normally with the call operator or a separate PowerShell process using -NoProfile -File. No application arguments or configuration are required. `-EnableLogging` and `-EnableTextLogging` are optional and defined in the [logging contract](../../002-console-logging/contracts/console-logging.md). Dot-sourcing is not a supported invocation.

Supported environment: Windows console terminals and the VS Code PowerShell extension host using Windows PowerShell 5.1 or PowerShell 7. Do not modify execution policy. Hosts without usable console input and redirected stdin fail promptly, even when a redirected stream contains a newline. These input conditions define eligibility; detecting every noninteractive invocation flag is not promised.

## Display and Interaction

1. Output the six ASCII header lines from [spec.md](../spec.md) without interpolation or character changes.
2. Output a blank line, then the exact subheading from that specification, including `Version: 1.0.0`, a blank line, publisher/licence, and GitHub URL. <!-- x-release-please-version -->
3. Immediately after the GitHub URL, output a horizontal rule of 72 hyphens with no intervening blank line, then a blank line and the exact welcome message on its own line.
4. Output a blank line, then `Initialize the standard repository folders in the current directory? [y/N]`.
5. For supported input, wait for a line terminator. Empty Enter exits. Affirmative responses run the [scaffold](../../003-scaffold-folders/contracts/scaffold.md). Other text followed by Enter exits. Text without Enter leaves the script paused.

Output is ordinary console text; a terminal may offer its own link detection. The script does not open the repository or access the network. Preserve leading spaces and line breaks; trailing whitespace and platform newline encoding are not significant. On narrow terminals wrapping is host behavior; do not rewrite the art.

## Results and Errors

- Successful acknowledgement: return normally. A separate -File process exits 0; normal invocation in an existing shell leaves it running.
- Unavailable input, unsupported host, end of input or a console-read exception: terminate the script with a terminating error, leaving the existing shell open. A separate -File process exits nonzero (expected 1). Do not use process termination to close the calling shell.
- Explicit Ctrl+C: allow normal host cancellation. Exact cancellation exit code is host-defined and is not a portable contract.
- An affirmative response is required for filesystem scaffolding. Enabled logging appends local diagnostic history under the logging contract. The interaction runs offline.

On handled input failure write one compact JSON diagnostic to stderr before terminating. Required fields: timestamp (UTC ISO 8601), level (Error), message (safe and actionable), event.name (bootstrapper.input.failed), service.name (solution-bootstrapper-cli), environment (local). Add a stable reason field such as input.redirected, host.unsupported, input.closed or input.read.failed. The message tells the user to run in an interactive console and press Enter. Do not log submitted characters, machine paths, stack traces or raw exception text in that event. PowerShell's terminating-error presentation is host controlled and separate from the structured event.

## Verification and Compatibility

Map FR-001/002/007/008 to exact display/order checks; FR-003/004 to waiting and acknowledgement checks; FR-005 to effect review; FR-006 to real redirected-input failure and unsupported-host handling. Future changes to display text, ordering, input semantics or failure outcomes require contract review. No pre-existing application consumers or migration are known.



Input compatibility: use Read-Host without an additional prompt after displaying the Enter
instruction. Empty or null cmdlet output acknowledges successfully. Recognize Windows Ctrl+Z
as input.closed. Keep stdin-redirection refusal for ConsoleHost; the VS Code extension host
routes input through its own UI and must not be rejected based on the process stdin flag.
