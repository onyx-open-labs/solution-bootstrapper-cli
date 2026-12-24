# Scaffold Verification

Verified on 2026-12-24 in Windows PowerShell 5.1.26100.10248 and PowerShell 7.6.11.

## Automated checks

| Command | Result |
| --- | --- |
| `powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1` | Passed. Exact welcome display and prompt, bounded redirected failure, and no scaffold writes. |
| `pwsh -NoProfile -File .\tests\Test-WelcomeScript.ps1` | Passed the same checks. |
| `powershell.exe -NoProfile -File .\tests\Test-ConsoleLogging.ps1` | Passed. Exact tree and guide, decline, cancellation, retry, preservation, safe conflicts and linked paths, and logging regressions. |
| `pwsh -NoProfile -File .\tests\Test-ConsoleLogging.ps1` | Passed the same checks. |

The redirected affirmative runs exited unsuccessfully in 0.594 seconds and 1.032 seconds respectively. Each test harness exited 0 on both runtimes.

## Terminal checks

Used Windows ConsoleHost sessions connected to a pseudoterminal and followed the [welcome quickstart](../001-welcome-script/quickstart.md).

- On both runtimes, `& .\src\Start-SolutionBootstrapper.ps1` displayed one banner, greeting, and prompt. The sessions stayed paused through a 31-second observation and after typing `n` without Enter. Enter returned control to the caller in under one second. A separate PowerShell 7 run with empty Enter also returned normally.
- In separate `-NoProfile -File` launches from disposable target directories, Windows PowerShell 5.1 accepted `yes` and PowerShell 7 accepted `y`. Both exited 0 and generated 13 directories and exactly one file, `docs/repository-structure.md`. The caller checked these results and removed the disposable fixtures.
- Ctrl+C while waiting in separate console launches left both disposable destinations empty and both calling shells usable.

The Windows PowerShell ISE and VS Code extension hosts were not exercised for this change. Physical Ctrl+Z was not repeated. The automated harness covered the existing EOF handling with its controlled host.
