# Release and Operational Readiness Standard

**Status:** Effective when merged to `main` | **Version:** 0.1.0 | **Reviewed:** 2026-12-23

Applies to relevant capabilities in any project type. See the [standards index](README.md)
for requirement levels and governance. Record applicability in the project plan; a library,
static site or local tool need not adopt controls for services or data it does not operate.

## Build and artifact identity

Projects MUST document how to build, test and package a release from an identified revision,
including required toolchain versions and dependency resolution. Prefer reproducible builds;
record known sources of nondeterminism where exact reproduction is impractical. Promote the
same verified artifact between environments where applicable rather than rebuilding it silently.

Released artifacts MUST identify their version and source revision. Protect publishing
credentials and limit release permissions. Include configuration requirements, release notes
and applicable dependency notices with the distribution or accessible release documentation.

## Readiness and verification

Define checks appropriate to the delivery type: a library may need package installation
and consumer verification; a hosted service may need deployment, health and readiness checks;
a desktop tool may need installer, startup and upgrade checks. Use .NET publishing and package
tooling only for .NET examples or projects; other stacks use their supported tools.

Validate required configuration before an operation can fail unsafely. Verify critical
behaviour after deployment or installation and record outcome, artifact and environment.
Define stop or recovery criteria for consequential rollouts. Respect required build and
test gates; a release plan does not authorise publishing or production deployment.

## Recovery and support

Projects with deployed systems MUST identify support ownership and escalation, relevant
logs and alerts, dependency assumptions and actionable recovery procedures. Keep runbooks
in repository documentation and update them with operational changes. Alerts SHOULD identify
actionable conditions rather than every low-severity event.

Consequential releases MUST have a rollback or forward-recovery plan covering application,
configuration and persistent-state compatibility. Identify irreversible steps. Verify recovery
mechanisms proportionately to risk, including restoration when required. Capture incidents
and follow-up improvements without exposing confidential operational details in the public repo.

## Nonfunctional acceptance criteria

Planning MUST identify applicable performance, reliability, accessibility, security and
resource constraints. For material requirements, record measurable acceptance criteria,
representative workload or usage conditions, verification method and environment assumptions.
Set targets from user and system needs rather than universal thresholds.

Performance-sensitive changes SHOULD measure relevant latency, throughput and resource use.
Systems with availability obligations SHOULD define and verify recovery expectations.
User interfaces SHOULD include keyboard, focus, semantic structure and assistive-technology
checks appropriate to their audience and platform; automated checks alone do not establish
accessibility. Record a reason where a category is not applicable, without creating unrelated
work or requiring every kind of test for every change.

## Related local guidance

- [Delivery and review](delivery-review.md).
- [Dependency and supply chain security](dependency-supply-chain.md).
- [Data lifecycle and migrations](data-migrations.md).
- [Testing](testing.md).
