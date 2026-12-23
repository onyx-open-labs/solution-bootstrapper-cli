# Implementation Plan: Welcome Script

**Branch**: `001-welcome-script` (setup-plan reported feature context; Git branch not independently verified) | **Date**: 2026-12-23 | **Spec**: [spec.md](./spec.md)

## Summary

Deliver a single offline console script that displays the exact ASCII header, publisher and MIT licence reference, organisation URL, welcome message, and Enter prompt specified in the feature. Preserve literal formatting, wait for a complete input line, and return without closing the caller's terminal. Reject redirected or unavailable input promptly and report a safe structured failure. This plan defines design only; implementation and tasks are subsequent phases.

## Technical Context

**Language/Version**: Windows PowerShell 5.1 compatibility baseline; additional target PowerShell 7 on Windows. Record exact tested versions at implementation. Locally discovered runtime: 5.1.26100.10248; pwsh was not found.

**Primary Dependencies**: Built-in PowerShell and .NET console APIs only. No modules, packages, installer, or external services.

**Storage**: None; no files or configuration written at runtime.

**Testing**: Native PowerShell parser checks and a dependency-free child-process failure contract check; real interactive terminal validation for rendering, Enter, waiting and cancellation. No test framework needed for this small interaction.

**Target Platform**: Windows interactive console hosts and the VS Code PowerShell extension host; Windows PowerShell 5.1 and PowerShell 7. Redirected stdin and hosts without usable console input (including ISE) are unsupported interaction modes and must fail promptly. Eligibility is determined by console input availability, not by detecting every noninteractive invocation flag. Other operating systems are outside the initial validation matrix.

**Project Type**: Local CLI script.

**Performance Goals**: No automatic pause timeout; observe a 30-second wait, finish within one second after Enter, and fail unavailable-input runs within five seconds of invocation on the validation machine.

**Constraints**: Exact ASCII and publisher text; no administrator privileges, execution-policy changes, network traffic, browser launch, file writes, or input evaluation. Enter is the only acknowledgement; preceding text is ignored.

**Scale/Scope**: One local user per invocation; one welcome interaction. No solution generation or persistent state.

## Constitution Check

Gate evaluated before research and re-evaluated after design: PASS. No exceptions requested.

| Principle / applicable standard | Design and verification |
| --- | --- |
| I. Proportionate architecture | One script and one small validation script; no layers, service container or dependencies. |
| II. Focused changes | Scope is FR-001 through FR-008; the console contract records ordering and failure semantics. No established application contract is replaced. |
| III. Behaviour-focused testing | Automate parsing and real child-process failure behavior. Manual interactive evidence is proportionate because terminal rendering and genuine keyboard interaction are the feature; avoid a framework and fragile simulated terminal input. Cover success and failure on supported runtimes. |
| IV. Safe failure | Detect unsuitable input before blocking, handle console read errors at the boundary, never retry or swallow a read failure. No persistent state exists to recover. |
| V. Structured diagnostics | UI stays plain text. Failures emit one JSON event to stderr using the logging standard's fields; no input text or sensitive exception details. No files, audit store or central collection applies to this offline informational tool. |
| VI. Security | No credentials, elevation, dynamic execution or external operations; ignore entered text. Respect existing execution policy. Console input is the only external trust boundary. |
| VII. Documentation | Update README with actual prerequisites, supported hosts, run/validation commands, ownership (Onyx Open Labs), limitations and licence; do not claim unexecuted checks passed. |
| Standards and governance | Apply constitution 0.5.0 and standards index 0.3.0. Topic versions: repository 0.2.0, coding 0.2.0, testing 0.2.0, error handling 0.1.2, logging 0.1.2, security 0.2.0, documentation 0.1.2, delivery 0.3.0, contracts 0.1.0, dependencies 0.1.0, release 0.1.0. Record these baseline/toolchain decisions in docs/decisions/welcome-script.md during implementation and link root agent guidance to standards. |
| Release and operations | Source checkout delivery only; no deployment/publishing. Preserve LICENSE. A future release needs version/source revision and release notes; no release is authorized by this plan. Availability, horizontal scaling, data migration, service health and production retention are inapplicable. |

Accessibility: plain readable text, keyboard-only acknowledgement, no color or animation dependence; the prose greeting communicates meaning independently of the decorative ASCII. Retain English wording and literal art. For full art visibility use a terminal at least as wide as the longest header line. No separate resource budget is justified for this one-shot interaction; verify no busy-loop polling and no writes/network operations by design review.

## Project Structure

### Documentation (this feature)

```text
specs/001-welcome-script/
  spec.md
  plan.md
  research.md
  data-model.md
  quickstart.md
  contracts/console.md
  checklists/requirements.md
```

### Source Code (repository root)

Planned implementation files (not created by this planning command):

```text
src/Start-SolutionBootstrapper.ps1
tests/Test-WelcomeScript.ps1
docs/decisions/welcome-script.md
AGENTS.md
README.md
```

**Structure Decision**: Keep the single production script in src and a native validation harness in tests. The harness launches the actual script for failure assertions; manual terminal checks cover the successful interaction. No compilation or dependency restore is required. README and a project decision document the adopted layout and toolchain; AGENTS.md indexes existing standards as required by local guidance.

## Complexity Tracking

No constitution violations or additional architecture. Test harness and decision documentation serve verification and governance requirements rather than adding runtime components.
