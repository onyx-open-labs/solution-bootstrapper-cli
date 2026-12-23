# Documentation and AI Guidance Standard

**Status:** Effective when merged to `main` | **Version:** 0.1.2 | **Reviewed:** 2026-12-23

This document contains the local baseline for this topic. Apply only to relevant capabilities
and changes. See the [standards index](README.md) for authority, requirement levels and
adoption decisions. Changes take effect when merged to `main`.

## Requirements and conventions

The root README MUST describe purpose, actual structure, prerequisites, configuration,
build, test, local execution and ownership. Include deployment, operations, monitoring,
security, contribution and release guidance where applicable. Link to detailed documents.
Commands MUST reflect the repository; identify unknown facts rather than inventing them.
Update documentation when setup, public behaviour, architecture, deployment or support changes.

Comments MUST explain non-obvious reasons, constraints and assumptions. Update stale
comments, remove commented-out code, and make TODOs and workarounds actionable and traceable.
XML documentation SHOULD explain useful public API contracts without restating member names.

AI-assisted repositories MUST use root `AGENTS.md` as the primary instruction index, with
scoped instructions where needed. Detailed standards belong in `docs/standards/`. Assistants
MUST respect approved scope, architecture and existing conventions, justify new dependencies,
and report assumptions, risks and verification limits. Broad architectural changes require
explicit direction.

## Related local guidance

- [Coding and Naming Standard](coding.md).
- [Repository and Architecture Standard](repository-architecture.md).
