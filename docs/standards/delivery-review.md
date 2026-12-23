# Delivery and Review Standard

**Status:** Effective when merged to `main` | **Version:** 0.3.0 | **Reviewed:** 2026-12-23

This document contains the local baseline for this topic. Apply only to relevant capabilities
and changes. See the [standards index](README.md) for authority, requirement levels and
adoption decisions. Changes take effect when merged to `main`.

## Requirements and conventions

1. Define behaviour and acceptance criteria before implementation. Spec Kit specifications,
   plans and tasks MUST comply with the constitution. Plans MUST assess architecture,
   testing, failure handling, observability, security and documentation applicability and
   record justified exceptions.
2. Implement in small increments, reuse approved patterns and commands, and update relevant
   tests and documentation with the change.
3. Verify restore, build, applicable tests and configured quality checks using repository
   scripts or approved ecosystem tooling. Record commands, outcomes and blocked or omitted
   checks. MUST NOT claim unexecuted checks passed.
4. Pull requests MUST explain behaviour changes, compatibility impact, dependencies,
   verification and deviations. Reviewers MUST check applicable principles, edge cases,
   failure paths, sensitive data handling and documentation accuracy.
5. CI SHOULD restore, build, run unit and integration tests, and publish test and coverage
   results. Required test failures MUST block packaging or deployment; non-blocking
   exceptions require documented justification. Capture manual evidence where automation
   is impractical. Release readiness MUST include applicable operational and failure checks.

### .NET verification example

For a .NET project, the approved sequence might be `dotnet restore`, `dotnet build`, then
`dotnet test`, or repository scripts wrapping those commands. Discover the actual commands
from the repository; other stacks use their own package manager, build system and test runner.

## Related local guidance

- [Testing Standard](testing.md).
- [Documentation and AI Guidance Standard](documentation-ai.md).
- [Repository and Architecture Standard](repository-architecture.md).

- [Release and Operational Readiness Standard](release-operations.md).
- [Contracts and Compatibility Standard](contracts-compatibility.md).
