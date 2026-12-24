---
name: onyx-semantic-versioning
description: Apply Semantic Versioning when proposing, reviewing, or updating Onyx release versions for applications, packages, or engineering standards.
---

# Semantic Versioning

Use [Semantic Versioning 2.0.0](https://semver.org/) with the project's documented public contract. For this CLI, check supported invocation, options, exit behavior, and documented output and file formats.

- For versions from `1.0.0`, increment major for an incompatible public change, minor for a compatible addition or public deprecation, and patch for compatible bug fixes. Reset patch to zero after a minor bump, and reset minor and patch to zero after a major bump.
- For initial development under `0.y.z`, follow the project's documented versioning scheme and call out any compatibility impact. Use `1.0.0` to establish the stable public contract.
- Use a suffix such as `-rc.1` for a prerelease, which sorts before the corresponding final version. Build metadata such as `+build.42` has no effect on precedence. Publish a new version when released contents need to change.
- Use Conventional Commits as evidence of intent and verify the bump against the actual compatibility impact of the release.

For bootstrapper version changes, follow the [welcome script decision](../../../docs/decisions/welcome-script.md) and check the README, displayed version, and console contract and fixtures for consistency. The application and engineering standards have independent versions. See the [contracts and compatibility standard](../../../docs/standards/contracts-compatibility.md) for release guidance.
