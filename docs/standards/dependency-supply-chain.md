# Dependency and Supply Chain Security Standard

**Status:** Effective when merged to `main` | **Version:** 0.1.0 | **Reviewed:** 2026-12-23

Applies to relevant capabilities in any project type. See the [standards index](README.md)
for requirement levels and governance. Record applicability in the project plan; a library,
static site or local tool need not adopt controls for services or data it does not operate.

## Selection and ownership

Before introducing a runtime, development or build dependency, contributors MUST assess
its purpose, maintenance, compatibility, licence and security implications. Prefer supported
existing capabilities. Record significant licensing or maintenance constraints and who owns
updates. Distribution MUST comply with dependency licences and required notices.

## Controlled resolution and builds

Use trusted package sources and review changes to registries, package sources and install
scripts. Commit application lockfiles where the ecosystem supports them; libraries MUST
follow ecosystem guidance and verify supported dependency ranges. Pin external CI actions,
containers and build tools to immutable revisions or digests where supported, or document
why another versioning approach is needed. Provide a deliberate update path for pinned items.

Automated builds SHOULD use clean environments and reproducible dependency resolution.
Third-party build code MUST NOT receive unnecessary credentials or write permissions.
Untrusted pull request code MUST NOT run with privileged release credentials. Keep required
notices and dependency inventories available for shipped artifacts; generate a software bill
of materials when distribution or consumer requirements call for it.

## Vulnerability handling

Projects MUST define how dependency advisories are detected, triaged and resolved. Automated
checks SHOULD cover supported runtime and build dependencies where tooling exists. Record
severity, reachability, exposure and mitigation; set response times according to project risk.
Do not invent universal deadlines or treat an advisory count as a complete risk assessment.

Known exploitable vulnerabilities relevant to the intended deployment MUST be remediated
or covered by a documented, time-bound risk exception before release. Exceptions MUST follow
constitutional governance. Verify updates with applicable tests; do not silently upgrade
unrelated dependencies during other work.

## Related local guidance

- [Repository and architecture](repository-architecture.md).
- [Security and configuration](configuration-security.md).
- [Release and operational readiness](release-operations.md).
