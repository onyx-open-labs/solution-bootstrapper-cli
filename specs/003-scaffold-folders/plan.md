# Scaffold Standard Repository Folders Plan

## Summary

Use the existing host-aware input read to offer directory initialization. An affirmative response runs an offline scaffold in the current PowerShell filesystem location. A fixed directory list and an embedded Markdown guide keep the bootstrapper distributable as a single PowerShell script.

## Project Structure

```text
src/Start-SolutionBootstrapper.ps1                   # changed: prompt and scaffold
tests/Test-WelcomeScript.ps1                         # changed: exact display fixture
tests/Test-ConsoleLogging.ps1                        # changed: prompt, logging and isolated scaffold cases
README.md                                            # changed: invocation and generated layout
docs/decisions/welcome-script.md                      # changed: runtime decision
specs/001-welcome-script/spec.md                     # changed: active version fixture
specs/001-welcome-script/quickstart.md                # changed: active terminal checks
specs/001-welcome-script/contracts/console.md          # changed: current interaction contract
specs/002-console-logging/contracts/console-logging.md # changed: current output and failure records
specs/003-scaffold-folders/validation.md              # new: executed evidence
```

Keep production code in the existing entry point and reuse the test host for deterministic input. The generated repository guide is an independent file in the user's destination.

## Interaction and Failure Handling

The welcome still performs one host-aware read. Only an affirmative response can enter scaffolding. Preflight the fixed paths before creating items, reject linked scaffold paths, and preserve existing directories and guides. Create directories in hierarchy order. Create the guide exclusively and remove this run's incomplete guide if a handled write fails. Report a safe diagnostic and leave any created directories available for retry.

## Constitution Check

- One offline script, with no new dependencies or infrastructure. Windows PowerShell 5.1 and PowerShell 7 remain supported.
- Existing input and logging paths retain their handling, with new output and scaffold failure events documented. Existing scope excludes deployments, workflow files, project files and migrations.
- Exercise observable success, decline, repeat and failure in isolated destinations. Verify keyboard behavior separately from controlled and redirected input.
- Use fixed relative paths and keep raw filesystem errors and target paths out of diagnostics. Preserve existing data even on known conflicts.
