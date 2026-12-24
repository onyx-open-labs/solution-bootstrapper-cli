# User Documentation Wiki Validation

## Prerequisites

Use the source revision and app version cited by the guide. For local trials, use a disposable copy of the script and separately named disposable target directories. Use an interactive Windows PowerShell 5.1 or PowerShell 7 host under the existing execution policy. Use synthetic input when checking logs.

## Check the runtime baseline

From the repository root, run these existing harnesses with each installed runtime and record their results.

```powershell
powershell.exe -NoProfile -File .\tests\Test-WelcomeScript.ps1
powershell.exe -NoProfile -File .\tests\Test-ConsoleLogging.ps1
pwsh -NoProfile -File .\tests\Test-WelcomeScript.ps1
pwsh -NoProfile -File .\tests\Test-ConsoleLogging.ps1
```

The welcome harness checks parsing and redirected-input failure. The logging harness also checks prompt handling, scaffolding and failure recovery in controlled conditions. Record actual keyboard-driven results separately using the [real terminal guidance](../001-welcome-script/quickstart.md).

## Walk through the reviewed guide

| Scenario | Steps and expected outcome |
| --- | --- |
| Decline and initialize | Follow the documented directory selection and full-path invocation in an empty target with both log switches omitted. Press Enter and verify the directory stays empty and neither log appears beside the script. Relaunch, enter `yes` and compare the created tree and guide with the [scaffold contract](../003-scaffold-folders/contracts/scaffold.md). Rerun after adding a harmless marker to the existing guide and verify it is preserved. |
| Unsupported input | Launch from a separate process with redirected stdin, or exercise the unsupported-host scenario in the terminal guidance. Match the reported symptom to the wiki and verify that the suggested switch to interactive input reaches the prompt. |
| Destination conflict | Place a disposable file at an expected directory path. Confirm initialization, observe the error and check for no new scaffold items. Move the blocking file aside, retry and verify completion. |
| Write failure | In an isolated target prepared for the test, use a directory where the test account lacks write permission. Confirm, observe the reported failure, then select a writable target or restore the test directory's write access and retry. Check that existing files are preserved and missing items are filled. Record a blocked check if the fixture cannot be prepared safely. |
| Log formats and cleanup | Run the example for each switch independently with a synthetic acknowledgement. Confirm the corresponding file appears beside the script in the documented format and retains the expected input. Apply the guide's access and sharing checks, then delete each test log between runs. |
| Accuracy and readability | Compare each example and outcome with the pinned source and [publication contract](contracts/wiki-guide.md). Check that headings and descriptive links work when navigating by keyboard and that every section supports a reader task. |

## Verify publication

From the public GitHub repository README in a signed-out browser, follow the **User Guide** link once. Confirm the rendered title, version and task headings and verify that the page matches the reviewed Markdown. Record the README destination, wiki revision, app version and source revision, reader access used, and the results of each scenario. Mark any unavailable runtime, host or publication prerequisite as blocked.

## Planning evidence

On 2026-12-24 both harnesses passed against the local 0.4.0 script on Windows PowerShell 5.1.26100.10248 and PowerShell 7.6.11. The reader walkthrough, keyboard-operated terminal checks and published-page checks are pending delivery of the guide.

## Implementation evidence

On 2026-12-24 the README and script both reported app version **0.4.0**. The tested
script matches the [pinned public source](https://github.com/onyx-open-labs/solution-bootstrapper-cli/blob/450aec37728ccd96ee63623a7da2be9990c8329a/src/Start-SolutionBootstrapper.ps1)
at commit `450aec37728ccd96ee63623a7da2be9990c8329a`.

| Check | Observed result |
| --- | --- |
| Windows PowerShell 5.1.26100.10248, both commands above | Both harnesses exited 0. Redirected stdin produced exit 1 and the expected diagnostic in about 1.4 seconds per case. |
| PowerShell 7.6.11, both commands above | Both harnesses exited 0. Redirected stdin produced exit 1 and the expected diagnostic in about 1.1–1.2 seconds per case. |
| ConsoleHost on both runtimes, full-path launch with a space in the script and target paths | With input issued through the Windows pseudo-console, Enter left an empty target and created no logs. The separate `-NoProfile -File $scriptPath` process accepted `yes`, exited 0 and produced the exact documented tree. A second `yes` via the call operator preserved the existing guide byte for byte after adding a test marker. |
| ConsoleHost on PowerShell 7, `& .\src\Start-SolutionBootstrapper.ps1` from the repository root | The README quick start displayed 0.4.0 and reached the prompt. Enter completed successfully. |
| Unsupported input and path conflict | Both runtime harnesses verified redirected-input rejection. The ConsoleHost walkthrough reached the prompt. On PowerShell 7 a file at `src` produced the scaffold diagnostic before creating anything. Moving the file aside and retrying completed the scaffold and preserved that file. |
| Isolated write failure, PowerShell 7 ConsoleHost | A temporary deny rule for file creation on the disposable `docs` directory allowed folder creation but blocked the guide write. The script reported the scaffold diagnostic. Restoring the test directory's ACL and retrying created the guide and preserved an existing marker file. |
| JSON and text logs, PowerShell 7 ConsoleHost | Separate runs with the respective switches created only the named file beside a disposable script. Each contained the expected synthetic acknowledgement. Inspected the contents and access controls and removed each file between runs. |
| Wiki content and anonymous access | Published the reviewed Markdown via the wiki Git repository at revision `72d865130eeb32a52546cdca0a4766fe126fb821`. An unauthenticated request returned HTTP 200 at the [canonical User Guide URL](https://github.com/onyx-open-labs/solution-bootstrapper-cli/wiki/User-Guide). The rendered page exposed the version, pinned source link and all three task heading anchors. |
| Public README reader path | The local README contains one direct link to the verified wiki URL. The public `main` and `develop` READMEs still lack the link. The signed-out README walkthrough is pending delivery of the README change. |
| Keyboard navigation on GitHub | Blocked because browser control and Firefox access were unavailable. The signed-out HTML check confirmed the heading anchors and links. |

SC-002 passed in ConsoleHost on both runtimes. The local recovery and logging checks
for SC-003 passed, and the published content for SC-003 and SC-004 matched the reviewed
guide. SC-001 and the rendered keyboard walkthrough remain open. VS Code and ISE
walkthroughs, Ctrl+C and timed prompt waits were outside this guide walkthrough.
