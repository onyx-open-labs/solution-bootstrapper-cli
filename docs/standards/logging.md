# Logging and Audit Standard

**Status:** Effective when merged to `main` | **Version:** 0.1.2 | **Reviewed:** 2026-12-23

This document contains the local baseline for this topic. Apply only to relevant capabilities
and changes. See the [standards index](README.md) for authority, requirement levels and
adoption decisions. Changes take effect when merged to `main`.

## Requirements and conventions

Applications MUST use structured logging. JSON is the standard format unless a documented
platform limitation prevents it. Events MUST have stable lowercase, dot-separated names,
such as `order.submit.failed`. Include UTC ISO 8601 `timestamp`, `level`, `message`,
`event.name`, `service.name` and `environment`. Include available trace, span, correlation,
request, message and job identifiers and propagate correlation across system boundaries.

Use structured properties and framework message templates. Log exception objects with safe
context, normally once at the handling boundary. Use Information for normal outcomes,
Warning for recoverable degradation, Error for failed operations and Critical for major
availability, safety or integrity failures. Normal business outcomes MUST NOT use Error
or Critical by default.

Logs MUST exclude secrets and sensitive data. Raw request or response logging requires
explicit approval and safe redaction. Avoid large payloads, tight-loop noise and expensive
formatting for disabled levels. High-cardinality identifiers MUST remain fields rather than
indexed labels unless approved. Production configuration MUST define central collection,
masking, retention and environment levels; Trace and Debug MUST be disabled by default.

Security-relevant and business-critical actions MUST have separate structured audit records
identifying timestamp, event, actor, target, action, outcome, source and correlation, with
applicable retention. Diagnostic logging failures MUST NOT crash an application unless its
explicit purpose is logging or audit enforcement.

## Related local guidance

- [Error Handling Standard](error-handling.md).
- [Security and Configuration Standard](configuration-security.md).
