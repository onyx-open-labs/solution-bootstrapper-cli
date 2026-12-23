# Error Handling Standard

**Status:** Effective when merged to `main` | **Version:** 0.1.2 | **Reviewed:** 2026-12-23

This document contains the local baseline for this topic. Apply only to relevant capabilities
and changes. See the [standards index](README.md) for authority, requirement levels and
adoption decisions. Changes take effect when merged to `main`.

## Requirements and conventions

Handle failures at boundaries where recovery, translation, retry or escalation is meaningful.
Exceptions MUST NOT be silently swallowed; safely ignored conditions require a documented
reason. Broad catches require a defined handling purpose. Preserve stack traces and inner
exceptions and distinguish known failures using established exception or result conventions.

External calls MUST have explicit timeouts. Retries MUST be bounded and limited to
transient failures; backoff and jitter SHOULD be used where appropriate. Repeated operations
MUST NOT produce unintended duplicate effects. Preserve consistent state through suitable
transaction, idempotency, concurrency or compensation mechanisms. Partial failures MUST
be explicit and observable.

APIs MUST return consistent, safe error responses with appropriate HTTP status codes and
available correlation identifiers. User messages MUST be actionable and MUST NOT expose
secrets, stack traces or internal implementation details. Background jobs MUST record visible
failures; repeatedly failing messages MUST be isolated where supported. Workers MUST
continue safely or fail visibly for host recovery.

## Related local guidance

- [Logging and Audit Standard](logging.md).
- [Testing Standard](testing.md).
- [Security and Configuration Standard](configuration-security.md).
