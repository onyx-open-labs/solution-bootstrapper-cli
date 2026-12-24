# Implementation Plan for the User Documentation Wiki

**Branch** `feat/user-docs-wiki` · **Date** 2026-12-24 · [Feature specification](spec.md)

## Summary

Publish one versioned User Guide on the project's GitHub Wiki and link to it from the repository README. Review the Markdown in the repository and publish that reviewed copy through the wiki editor. Cover launching in the intended directory, both prompt outcomes, recovery from common failures, and optional diagnostic logs.

## Technical Context

The guide uses GitHub Wiki Markdown and describes the existing offline Windows PowerShell CLI. The planning baseline is app version 0.4.0 with Windows PowerShell 5.1 and PowerShell 7 in a supported interactive host. Pin the source revision at publication and retain the existing execution policy. GitHub hosts the page and its revision history. Onyx Open Labs owns the guide and publishes it using authorized repository access.

Verification combines the existing PowerShell harnesses, a first-time reader walkthrough in disposable directories, and an anonymous README-to-wiki check. One README link must reach the guide. Its headings and link text must make the run, troubleshooting and logging sections usable by keyboard. The documentation adds no runtime workload or resource requirements.

## Constitution Check

Reviewed against constitution 0.5.0 and the applicable Onyx standards before planning and after design.

| Principle | Assessment |
| --- | --- |
| I. Proportionate architecture | PASS. One reviewed Markdown source, one wiki page and one README link use the existing repository and GitHub. |
| II. Focused changes | PASS. The guide documents the existing CLI, generated files and logging contracts. No runtime or data migration is required. |
| III. Behaviour-focused testing | PASS. Use the existing harnesses and verify the reader path, prompt outcomes, recovery and logging as described in the quickstart. |
| IV. Safe failure and data integrity | PASS. Explain conflict preflight, possible partial writes and recovery after correcting the destination. Preserve existing wiki pages and use page history for recovery. |
| V. Observability | PASS. Document the current opt-in diagnostic files, retained input and logging-failure warning. |
| VI. Secure configuration and inputs | PASS. Use synthetic examples, preserve execution policy and verify readability using intended access. Keep diagnostic data and credentials out of the public guide. |
| VII. Accurate documentation | PASS. Compare every command and expected outcome with a pinned source revision. Record the wiki revision and the validation results. |

## Project Structure

```text
README.md                          # changed: direct link to the published guide
docs/user-guide.md                 # new: reviewed Markdown source for the wiki page
specs/004-user-docs-wiki/           # new: planning and validation artifacts
GitHub Wiki / User Guide           # new: published reader guide
```

Keep the README quick start and repository guidance. Place detailed walkthroughs and troubleshooting in the guide. Use [the research notes](research.md), [artifact model](data-model.md), [publication contract](contracts/wiki-guide.md) and [validation quickstart](quickstart.md) to review and deliver the change.

## Delivery Order

1. Confirm the reader-facing script revision and wiki settings. Draft the guide from the source and existing CLI contracts.
2. Review the content and run the local walkthrough in the quickstart. Capture command, host, version and observed results.
3. Publish the reviewed page, confirm its canonical URL and check reader access. Add the verified link near the README's Run section and check it on GitHub after delivery. Record the source revision, wiki revision and evidence.
4. For a publication error, restore the prior wiki revision when one exists, or correct the new page. If the link cannot resolve for intended readers, correct or revert the README link until access is restored.

## Screens

```screen readme Repository README
title: Run
text: User Guide (new) (1)
```

1: **Reader entry point.** One descriptive link opens the published guide.

```screen wiki GitHub Wiki
title: User Guide (new)
text: Documented version and source revision (new)
list: Run the bootstrapper | Troubleshoot a run | Manage diagnostic logs (new)
```

## Verify

- [ ] **Do** Open the repository README while signed out and follow the guide link. **See** The rendered guide opens in one click and shows its documented version.
- [ ] **Do** Follow the guide in a supported interactive host with a disposable target and logging off. **See** Enter leaves the target untouched and `yes` creates the documented layout.
- [ ] **Do** Follow troubleshooting for unsupported input, a path conflict and a write failure. **See** Each symptom has an actionable recovery step and a corrected retry fills missing items.
- [ ] **Do** Enable and clean up each log format in a disposable copy. **See** The named file is beside the script and the guide explains what it retains.
- [ ] **Do** Compare the commands with the pinned revision and navigate the rendered page by keyboard. **See** Commands and outcomes match, and task headings and links are easy to find.
