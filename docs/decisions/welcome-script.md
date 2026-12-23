# Welcome script baseline

Date: 2026-12-23. Owner: Onyx Open Labs. Adoption follows merge to main.

Use one offline PowerShell script in src/ and a dependency-free behavioral harness in tests/.
No build, restore, storage, network services or deployment are required. The console contract
is in specs/001-welcome-script/contracts/console.md. Preserve LICENSE with the source.

Target Windows console hosts with Windows PowerShell 5.1 compatibility and PowerShell 7
as an additional validation target. Discovered local runtime: 5.1.26100.10248, ConsoleHost.
PowerShell 7 is unavailable locally and remains unverified. Dot-sourcing and hosts without
usable console input are unsupported. Do not modify execution policy.

Apply constitution 0.5.0 and standards index 0.3.0. Topic baselines: repository 0.2.0,
coding 0.2.0, testing 0.2.0, errors 0.1.2, logging 0.1.2, security 0.2.0,
documentation 0.1.2, delivery 0.3.0, contracts 0.1.0, dependencies 0.1.0, release 0.1.0.

Plain text is user interface output; input failures produce safe structured stderr diagnostics.
Console input is discarded rather than evaluated or logged. No identities, secrets,
persistent state, audits, service availability or remote correlation apply.
Use native parsing and child-process checks for failure and exact display; use real terminal
checks for keyboard interaction. No general test framework is justified for this scope.
Record actual outcomes and limitations in specs/001-welcome-script/validation.md.

Use Read-Host for host-aware input and Ctrl+C; recognize character 26 as Windows console EOF.
This replaces the initially researched Console.ReadLine after terminal verification.

Initial application version: 0.1.0, approved by the user. Use semantic versioning for application changes, independently of governance versions. The appVersion constant in src/Start-SolutionBootstrapper.ps1 defines the displayed version; keep the console contract and specification fixture aligned when it changes.
