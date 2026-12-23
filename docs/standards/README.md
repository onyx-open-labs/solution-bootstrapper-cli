# Onyx Engineering Standards

**Version:** 0.3.0 | **Reviewed:** 2026-12-23 | **Status:** Effective when merged to `main`

These standards apply to any project type, language or framework. .NET examples illustrate
the principles without prescribing that stack.

The standards in this directory contain the complete local baseline used by the constitution
and skill. Readers do not need access to private systems or internal documents.

## Guidance boundaries

- [Constitution](../../.specify/memory/constitution.md): enduring principles, gates and governance.
- This directory: detailed requirements and conventions for people and agents.
- [Onyx standards skill](../../.agents/skills/onyx-standards/SKILL.md): how to apply and
  verify relevant standards without introducing policy or expanding the task.
- Project decisions in docs/decisions/: adopted architecture, toolchain, platform and exceptions.

## Topic standards

| Standard |
| --- |
| [Repository and Architecture](repository-architecture.md) |
| [Coding and Naming](coding.md) |
| [Testing](testing.md) |
| [Error Handling](error-handling.md) |
| [Logging and Audit](logging.md) |
| [Security and Configuration](configuration-security.md) |
| [Documentation and AI Guidance](documentation-ai.md) |
| [Delivery and Review](delivery-review.md) |
| [Dependency and Supply Chain Security](dependency-supply-chain.md) |
| [Contracts and Compatibility](contracts-compatibility.md) |
| [Data Lifecycle and Migrations](data-migrations.md) |
| [Release and Operational Readiness](release-operations.md) |

Apply the added standards according to capability: dependencies include build tooling;
contracts include APIs, CLI behaviour and file formats; data migrations apply to persistent
state; release readiness follows the delivery type. Nonfunctional acceptance criteria are
covered in the release standard and apply during planning, not just before release.

## Authority and adoption

MUST and MUST NOT identify requirements in the proposed local baseline. SHOULD identifies
an expected default with a recorded reason for departure; MAY identifies an allowed option.
Rules apply only where the relevant capability exists. A skill cannot waive standards.

The adopting project must record any additional applicable organisational or regulatory
requirements in accessible repository documentation, or link to publicly available material.
Project constitutions, standards and instructions must comply with those recorded requirements.
Escalate conflicts to the responsible technical lead; departures require the relevant policy
owner's approval. A local decision alone cannot waive an external obligation.

Requirement levels define this local baseline.
Confirm MUST versus SHOULD during adoption, particularly audit applicability, dependency
review and delivery gates. Apply requirements proportionately to the affected capability.

When adopting this baseline for a project, record ownership, architecture, runtime/compiler/toolchain versions,
platform and applicable standard versions in a project decision. Define retention,
performance or coverage targets from requirements. Link adopted standards and the optional
skill from root AGENTS.md; compliance does not depend on skill invocation.

Shared standards and local copies must be versioned and updated deliberately. Keep project
choices separate from shared standards. Additional requirements must be documented locally
or reference publicly accessible content; do not introduce private-document dependencies.

## Baseline decisions

The [repository and architecture standard](repository-architecture.md) defines the local
conventions: AGENTS.md for agent guidance, architecture and layout suited to the ecosystem,
and GitHub Actions as the preferred automation platform. .NET solution files and layered
project names are examples for that stack. Existing
approved platforms may remain; adopting this baseline does not mandate migration.

The [security and configuration standard](configuration-security.md) provides baseline
safeguards, not a claim of comprehensive security or regulatory certification. Record any
additional project requirements and their verification in the repository.

The [constitution](../../.specify/memory/constitution.md) defines amendment and exception
governance. The constitution, standards and skill become adopted when their changes are
merged to `main`; no separate adoption approval or date is required. Changes on other
branches remain proposals until merged.
