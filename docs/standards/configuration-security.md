# Security and Configuration Standard

**Status:** Effective when merged to `main` | **Version:** 0.2.0 | **Reviewed:** 2026-12-23

This document contains the local baseline for this topic. Apply only to relevant capabilities
and changes. See the [standards index](README.md) for authority, requirement levels and
adoption decisions. Changes take effect when merged to `main`.

## Requirements and conventions

Secrets, credentials, private keys and production-sensitive configuration MUST NOT be
committed or exposed in logs, errors, comments, examples or documentation. Supply secrets
through approved secret management; local user secrets are for development only.
Environment-specific values MUST use configuration rather than hardcoded source values.

Validate external input at system boundaries and enforce domain invariants in the domain.
Use secure defaults and least privilege. Critical configuration SHOULD be validated at
startup and prevent operation when invalid. Authentication, authorisation, configuration
and deployment changes MUST receive security consideration during review.

## Trust boundaries and access control

Projects MUST identify relevant trust boundaries and sensitive assets when designing or
changing external interfaces, identity, permissions, data access or deployment controls.
Review likely misuse and failure cases proportionately to exposure and impact. Document
material security assumptions and mitigations in the repository without revealing secrets.

Where identity or access control exists, use established authentication mechanisms and
enforce authorisation at trusted service or resource boundaries. Deny access by default,
check object- and operation-level permissions, and do not rely on client-side checks.
Test unauthenticated, unauthorised and cross-user or cross-tenant access where applicable.
Use established maintained libraries for sensitive security functions rather than inventing
custom mechanisms. Protect sensitive data in transit and at rest as required by its use.

## Secure implementation and response

Validate types, ranges, sizes and allowed formats at trust boundaries. Use parameterised
interfaces for database access and appropriate escaping or encoding for the output context.
Constrain file paths, uploaded content and external destinations where those are accepted.
Do not interpret untrusted input as code or shell instructions.

Projects MUST provide a documented way to report security issues without requiring sensitive
vulnerability details to be posted publicly. Define an owner for triage and remediation.
Security-relevant changes MUST include applicable negative-path checks and a risk review;
additional design review or testing depends on the change's impact rather than a blanket
requirement for a specialist audit on every task.

## Related local guidance

- [Error Handling Standard](error-handling.md).
- [Logging and Audit Standard](logging.md).

- [Dependency and Supply Chain Security Standard](dependency-supply-chain.md).
- [Data Lifecycle and Migrations Standard](data-migrations.md).
