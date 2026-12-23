# Onyx Engineering Base Constitution

Reusable governance base for Onyx projects of any language, framework or application type. The constitution and supporting standards
take effect when their changes are merged to `main`. Changes on other branches remain proposals.
Applies to code, tests, configuration, documentation and supporting automation.
MUST and MUST NOT identify mandatory rules; SHOULD identifies a recommended default whose
departure requires a reason. Rules apply only to relevant capabilities.

## Core Principles

### I. Proportionate Architecture and Explicit Boundaries

Use the simplest architecture that meets requirements. Layers, abstractions and dependencies
MUST have a clear purpose. Separate core rules from infrastructure and presentation where those concerns exist.
Dependencies MUST follow the documented architecture; circular module dependencies and
production dependencies on test-only components are prohibited. No particular layer names,
project files or build system are required.

### II. Clear Code and Focused Changes

Code MUST communicate intent through domain names, cohesive responsibilities and explicit
dependencies. Changes MUST remain within agreed scope and preserve public behaviour unless
its modification is intended. Refactoring MUST preserve observable behaviour. Changes to
public contracts and persistent data MUST address compatibility, migration impact and recovery.

### III. Behaviour-Focused Testing

Behaviour changes MUST include appropriate automated tests, or a recorded justification and
alternative evidence where automation is impractical. Tests MUST verify observable behaviour
and remain deterministic, independent and repeatable. Critical workflows MUST cover success
and failure. TDD SHOULD be used wherever practical; coverage percentages MUST NOT replace
assessment of test quality.

### IV. Safe Failure and Data Integrity

Failures MUST be handled deliberately and remain diagnosable without exposing sensitive
implementation details. Exceptions MUST NOT be silently swallowed. Operations MUST preserve
consistent state and make partial failure visible. External calls MUST have explicit
timeouts; retries MUST be bounded, limited to transient failures and safe from unintended
duplicate effects.

### V. Structured, Correlated and Safe Observability

Applications MUST produce meaningful structured diagnostics and preserve available
correlation across boundaries. Logs MUST exclude secrets and sensitive data. Production
systems MUST define appropriate collection, retention and logging levels. Audit logging
MUST meet applicable security, business and compliance requirements.

### VI. Secure Configuration and Inputs

Secrets MUST remain outside source control and diagnostic output. Environment-specific
values MUST use configuration. Validate external inputs, enforce domain invariants and
apply secure defaults and least privilege. Security-sensitive changes MUST receive explicit
security consideration during review.

### VII. Accurate Documentation and Responsible AI Assistance

Documentation MUST reflect actual behaviour and remain current when usage, architecture,
deployment or support changes. Contributors and AI assistants MUST inspect relevant context,
follow applicable instructions and standards, and report assumptions, risks and verification
limits. AI assistance MUST NOT expand authorised scope or weaken execution controls.

## Applicable Engineering Standards

Detailed conventions are maintained in the [standards index](../../docs/standards/README.md).
Apply relevant adopted standards independently of whether an agent skill is invoked.
Use the [Onyx standards skill](../../.agents/skills/onyx-standards/SKILL.md) for the
procedure to select, apply and verify those standards.

Project adoption MUST identify applicable standard versions and project-specific architecture,
toolchain and operational constraints. Language-specific conventions apply only to the
selected stack; .NET examples illustrate the principles without prescribing a technology. Shared standards MUST remain separate from project
decisions and be updated deliberately. This base does not prescribe SDK versions, coverage
thresholds, performance budgets or retention periods without project requirements.

## Development Workflow and Quality Gates

Specifications, plans and tasks MUST comply with the adopted constitution. Planning MUST
identify applicable architecture, testing, reliability, observability, security and
documentation obligations and record justified exceptions. Projects MUST identify applicable
nonfunctional requirements and define measurable acceptance criteria with verification
proportionate to risk and impact.

Changes MUST provide verification evidence appropriate to their impact. Required build,
test and quality checks MUST pass before delivery unless an authorised, documented exception
applies. Report blocked, omitted and unexecuted checks accurately. Reviews MUST assess
behaviour, compatibility, applicable standards and documentation changes.

## Governance

Applicable organisational and regulatory requirements MUST be recorded in accessible local
documentation or referenced publicly available content. This constitution and local
standards MUST comply with those requirements. Project instructions may add specificity but MUST NOT
silently weaken a requirement. Skills provide procedures, not policy authority. The
responsible technical lead MUST resolve conflicts; departures from organisational
requirements also require approval from that policy's authorised owner.

Amendments MUST record the reason, affected rules, compatibility impact and transition work,
and update the version, amendment date and affected guidance. Adoption occurs through the
repository review and merge process: merging changes to `main` makes them effective, with
no separate adoption approval or date required. Use semantic versioning: major for incompatible
principle changes or removals, minor for new or materially expanded guidance, patch for
non-semantic clarification. Review compliance during planning, pull requests and readiness.

Exceptions MUST identify the rule, reason, risk, compensating controls, owner, approver and
review date. Include a remediation condition where applicable. Project exceptions require
technical lead approval; logging exceptions may also be approved by the system owner.
Exceptions MUST NOT silently amend the shared base or waive organisational requirements
without the relevant authority.

Projects using this base MUST record ownership, applicable standard versions, architecture,
toolchain and project-specific decisions in repository documentation. Local guidance and
baseline decisions are in the standards index.

**Version**: 0.5.0 | **Last Amended**: 2026-12-23
