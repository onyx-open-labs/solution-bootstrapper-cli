# Research: Welcome Script

All planning unknowns are resolved. Decisions below are design choices, not claims of completed runtime testing.

## Runtime and Dependencies

**Decision**: Target Windows console hosts with Windows PowerShell 5.1 compatibility and PowerShell 7 validation. Use only built-in PowerShell/.NET facilities. Exclude ISE, embedded hosts and dot-sourced invocation from the supported interaction.

**Rationale**: The repository already uses PowerShell tooling, the user explicitly requests PowerShell, and the local runtime is Windows PowerShell 5.1.26100.10248. No pwsh command was discovered; PowerShell 7 validation must be recorded as blocked if it remains unavailable.

**Alternatives considered**: Requiring PowerShell 7 would add an installation prerequisite; adding a UI framework, launcher or cross-platform guarantee is unnecessary for this scope.

## Literal Display Content

**Decision**: Preserve the ASCII banner in a single-quoted here-string and emit the exact publisher/greeting content from the specification as plain text.

**Rationale**: The banner includes a backtick and backslashes; literal text avoids accidental interpolation or escape handling. Do not clear or recolor the terminal. Licence is MIT as verified in LICENSE, and the organisation URL is https://github.com/onyx-open-labs, selected by the user.

**Alternatives considered**: Individually escaped lines increase transcription risk; generated art or terminal styling changes the exact display contract.

**Source**: [Microsoft PowerShell quoting rules](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_quoting_rules?view=powershell-5.1).

## Input and Failure Boundaries

**Decision**: Check host suitability and Console.IsInputRedirected before waiting, then read a complete line with $Host.UI.ReadLine(). Accept an empty string as Enter; treat null or the Windows Ctrl+Z character as end of input. Reject redirected stdin even if data is available. Handle input failures at this boundary with no retry.

**Rationale**: A redirected stream may remain open indefinitely; checking before reading meets the prompt-failure requirement. Line input matches Enter acknowledgement and ignores preceding text without interpreting it. Ctrl+Z followed by Enter is an EOF case to verify on Windows consoles.

**Alternatives considered**: Reading an arbitrary key changes the specified interaction. Unconditional line reading can hang on an open pipe. A timer contradicts the indefinite pause requirement. A full terminal emulation layer adds needless scope.

**Sources**: [Console.ReadLine behavior](https://learn.microsoft.com/en-us/dotnet/api/system.console.readline?view=netframework-4.8.1), [Console.IsInputRedirected](https://learn.microsoft.com/en-us/dotnet/api/system.console.isinputredirected).

## Completion and Caller Survival

**Decision**: Return normally on acknowledgement; use a terminating script error after a handled failure diagnostic. Verify exit 0 on normal -File completion and nonzero on failed -File completion; verify normal call-operator invocation leaves the existing shell open. Do not call environment/process exit APIs. Cancellation remains host controlled.

**Rationale**: The script must signal failures to callers while preserving an existing terminal session. A terminating error avoids explicit process termination and provides PowerShell-native failure behavior.

**Alternatives considered**: A nonterminating error alone can incorrectly leave the process successful. Direct process termination can close the caller. Script exit has invocation-specific semantics and is unnecessary here.

**Source**: [PowerShell language keywords and exit semantics](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_language_keywords?view=powershell-5.1). Runtime-specific shell survival and error presentation still require acceptance checks.

## Diagnostics and Security

**Decision**: Plain display text is UI; failures additionally produce one JSON diagnostic on stderr, with the fields mandated by logging standard 0.1.2 and a stable reason. No success log, audit trail, files, external collection or user-input logging is needed.

**Rationale**: This applies the local structured-logging requirement without changing the welcome display or adding persistent effects. No sensitive assets, credentials, remote trust boundaries or privileged actions exist. Input is ignored, never executed.

**Alternatives considered**: Declaring logging entirely inapplicable would conflict with the standard; adding remote logging would conflict with the feature's offline/no-effects constraints.

## Verification Strategy

**Decision**: Use native parser validation and a dependency-free child-process harness for redirected-input failure and exact output ordering. Manually validate real terminal success, immediate Enter, text before Enter, 30-second pause, EOF, Ctrl+C, repeated invocation and shell survival in both runtime families.

**Rationale**: The genuine terminal is the primary user boundary. Redirected-input tests intentionally exercise failure and cannot prove successful acknowledgement. A small native harness supplies regression protection for the meaningful failure contract without a package dependency. Record omitted tests honestly.

**Alternatives considered**: Mock-only tests cannot establish terminal behavior. A simulated terminal stack or a general test framework is disproportionate for one read-and-display interaction. Timing targets are the specification's acceptance values, not measured results.

## Implementation Verification Adjustment

A real Windows PowerShell 5.1 terminal reproduction showed Console.ReadLine did not release
the blocked interaction promptly on Ctrl+C. Switched to the host line reader, which did.
The host returns character 26 for Ctrl+Z plus Enter, so recognize that as input.closed.
This preserves the user interaction while replacing the initially proposed input API.
PowerShell 7 behavior remains unverified. No new dependency or scope change is introduced.


## VS Code Input Compatibility Fix

A user reported input.closed in the VS Code integrated terminal despite successful standalone
execution. Direct host ReadLine and treating null as definitive EOF are unreliable for this
interaction. Use Read-Host without a prompt, accept empty/null output, and allow Visual Studio
Code Host in addition to ConsoleHost. Only ConsoleHost uses the stdin redirection guard;
the extension host routes its input independently. Input exceptions remain failures and
Ctrl+C remains host cancellation. This supersedes the earlier direct-host-reader decision.
Reference: https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/read-host
