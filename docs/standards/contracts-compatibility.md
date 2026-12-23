# Contracts and Compatibility Standard

**Status:** Effective when merged to `main` | **Version:** 0.1.0 | **Reviewed:** 2026-12-23

Applies to relevant capabilities in any project type. See the [standards index](README.md)
for requirement levels and governance. Record applicability in the project plan; a library,
static site or local tool need not adopt controls for services or data it does not operate.

## Identify supported contracts

Projects MUST identify externally consumed APIs, CLI arguments and exit codes, library APIs,
events, configuration formats and exchanged files where applicable. Document supported
behaviour, schemas, errors and compatibility expectations in accessible repository files.
Examples and tests SHOULD demonstrate important consumer interactions.

Treat changes to defaults, ordering, error behaviour and semantics as potential compatibility
changes even when a schema or method signature is unchanged. Assess consumers and supported
versions before changing a contract. Internal implementation details are not automatically
public contracts; define the boundary deliberately.

## Evolve deliberately

Breaking changes MUST describe affected consumers, migration steps and transition or
coordinated rollout requirements. Use additive evolution where practical. Deprecations MUST
identify the replacement and removal version or condition, with notice appropriate to known
consumers. Preserve old behaviour during the declared support period unless an approved
security or safety response requires a documented exception.

Projects MUST document their release versioning scheme. When semantic versioning is used,
version changes MUST reflect public compatibility. This is separate from the constitution's
own version. Release notes MUST identify breaking changes, migrations, deprecations and
important fixes. Published releases SHOULD have an identifiable source revision and tag.

## Verification

Contract changes MUST include tests or justified alternative evidence covering supported
consumers and relevant old/new interactions. Use contract, integration or compatibility tests
where unit tests cannot establish interoperability. Test invalid and unknown fields,
error responses and version negotiation where part of the contract.

For example, a .NET library can test supported target frameworks and public API behaviour;
other ecosystems use equivalent compatibility checks.

## Related local guidance

- [Testing](testing.md).
- [Data lifecycle and migrations](data-migrations.md).
- [Release and operational readiness](release-operations.md).
