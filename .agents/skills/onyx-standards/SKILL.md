---
name: onyx-standards
description: Apply local Onyx engineering standards when planning, implementing or reviewing changes in an Onyx repository of any project type, including its tooling and documentation.
---

# Onyx Standards

Apply relevant local standards to the requested change and report verification evidence.
The baseline and skill become adopted when their changes are merged to `main`. Treat
changes on other branches as proposals. The skill cannot waive requirements or authorise
additional work.

## Establish context

Read applicable repository instructions and the project constitution where present. Inspect
affected files, project settings and tests. Discover existing architecture and approved
commands rather than assuming a language, layered solution, SDK, test framework or CI
platform. Treat .NET conventions and commands as examples applicable only to that stack;
use the selected ecosystem’s supported layout and tooling.

Read the [standards index](../../../docs/standards/README.md) for authority and adoption.
Load only the topic files relevant to the task:

| Changes | Standard |
| --- | --- |
| Structure, references, dependencies, CI or Spec Kit assets | [Repository and architecture](../../../docs/standards/repository-architecture.md) |
| Code, naming, async behaviour or refactoring | [Coding](../../../docs/standards/coding.md) |
| Behaviour, defects or verification plans | [Testing](../../../docs/standards/testing.md) |
| API failures, retries, timeouts or jobs | [Error handling](../../../docs/standards/error-handling.md) |
| Diagnostics, correlation or audit | [Logging](../../../docs/standards/logging.md) |
| Trust boundaries, authentication, authorisation, configuration or inputs | [Security and configuration](../../../docs/standards/configuration-security.md) |
| README, comments or agent instructions | [Documentation and AI guidance](../../../docs/standards/documentation-ai.md) |
| Validation or pull requests | [Delivery and review](../../../docs/standards/delivery-review.md) |
| Dependencies, registries, build tools or advisories | [Dependency and supply chain security](../../../docs/standards/dependency-supply-chain.md) |
| Public APIs, CLI behaviour, events or file formats | [Contracts and compatibility](../../../docs/standards/contracts-compatibility.md) |
| Persistent state, retention, schemas or migrations | [Data lifecycle and migrations](../../../docs/standards/data-migrations.md) |
| Packaging, rollout, recovery, operations or nonfunctional criteria | [Release and operational readiness](../../../docs/standards/release-operations.md) |

Paths assume this skill lives at `.agents/skills/onyx-standards/` alongside repository
`docs/standards/`. If relocated without the standards, report missing resources rather
than inventing requirements. Keep policy in standards instead of duplicating it here.

## Apply within scope

For planning, identify affected boundaries, expected behaviour, applicable standards and
verification appropriate to impact. Surface conflicts or exceptions rather than silently
choosing a weaker rule. Identify whether contracts, persistent state, dependencies, trust
boundaries or release behaviour are affected. Assess applicable performance, reliability,
accessibility and resource requirements and how to verify material acceptance criteria.
Record relevant non-applicability briefly rather than applying every checklist to every task.

For implementation, follow supported existing patterns and make a focused change. For a
behavioural defect, prefer a failing reproduction test, the fix, then relevant regression
and related checks. Explain when upfront TDD or automation is impractical. Documentation-only
work does not require application tests merely because the skill includes testing guidance.

For reviews, inspect the actual diff and affected context. Report concrete findings with
file references, applicable rules, consequences and proportionate remedies. Separate adopted
requirements from recommendations and proposed changes. For affected capabilities, check
compatibility and migration evidence, dependency risk, access-control failures and recovery
readiness. Report absent project targets rather than inventing universal thresholds.
Review-only requests do not
authorise edits.

## Verify and report

Discover official commands from instructions, scripts and CI. Run appropriate checks for
affected behaviour, including approved restore/build/test steps when relevant to code or
project changes. Do not assume example commands work. Report blocked prerequisites, omitted
checks and actual outcomes without claiming unexecuted verification passed.

Report the outcome, meaningful evidence, compatibility implications and unresolved
assumptions or exceptions. Do not perform unrelated migrations, upgrades, deployments or
external writes as a side effect of applying this skill.
