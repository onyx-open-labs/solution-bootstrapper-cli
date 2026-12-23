# Testing Standard

**Status:** Effective when merged to `main` | **Version:** 0.2.0 | **Reviewed:** 2026-12-23

This document contains the local baseline for this topic. Apply only to relevant capabilities
and changes. See the [standards index](README.md) for authority, requirement levels and
adoption decisions. Changes take effect when merged to `main`.

## Requirements and conventions

Behaviour changes MUST include appropriate automated tests, or an explicit justification
and alternative verification evidence where automation is impractical. Tests MUST be
independent, deterministic, repeatable and focused on observable behaviour rather than
private methods, incidental structure or meaningless mock interactions.

TDD SHOULD be used wherever practical, especially for business rules, validation,
calculations, transformations, API behaviour, error handling, security-sensitive logic and
regression fixes. Use red–green–refactor. Defect fixes SHOULD first demonstrate the defect
with a failing regression test. Where upfront TDD is impractical for exploratory, visual
or one-off work, add relevant tests once expected behaviour is understood.

Test at the lowest practical level: primarily unit tests, integration tests for real
boundaries, contract tests for exchanged data, and selective end-to-end tests for critical
workflows. Critical workflows MUST cover success and failure. Cover applicable boundaries,
invalid inputs, permissions, dependency failures, repeated requests and concurrency.
Tests MUST use controlled data and MUST NOT depend on production data or execution order.
Coverage percentages MUST NOT substitute for meaningful assertions. Treat flaky tests as
defects; temporary quarantine requires explanation and tracked follow-up.

## Related local guidance

- [Delivery and Review Standard](delivery-review.md).
- [Error Handling Standard](error-handling.md).

- [Contracts and Compatibility Standard](contracts-compatibility.md).
- [Release and Operational Readiness Standard](release-operations.md).
