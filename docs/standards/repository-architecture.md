# Repository and Architecture Standard

**Status:** Effective when merged to `main` | **Version:** 0.2.0 | **Reviewed:** 2026-12-23

Applies to any project type, language or framework. See the [standards index](README.md)
for authority and adoption. .NET examples illustrate these rules; they do not require
other projects to use .NET conventions, files or tooling.

## Architecture and dependencies

Choose the simplest architecture that meets requirements. Small applications SHOULD use
one deployable component with internal separation of concerns where practical. Additional
packages, services, modules or layers MUST have a concrete responsibility, testing benefit
or architectural boundary. Select architecture according to the problem and ecosystem;
a layered design is an option, not a universal requirement.

Document component responsibilities and permitted dependency directions. Keep core rules
independent of infrastructure and presentation where those concerns exist. Entrypoints
SHOULD delegate business workflows rather than contain unrelated implementation concerns.
Compose dependencies at explicit boundaries using the mechanisms appropriate to the stack.
Circular module dependencies and production dependencies on test-only components are prohibited.
Browser clients MUST NOT contain server secrets or depend on server-only implementations;
use suitable service boundaries for server capabilities.

## Repository and tooling conventions

- Keep the repository root focused on workspace-level documentation, manifests and tooling.
  Separate production code, tests, system documentation, build automation and deployment
  assets. Prefer `src/`, `tests/`, `docs/`, `build/` and `deploy/` where compatible
  with the ecosystem. Established framework layouts, colocated tests and monorepo package
  layouts are valid; document the chosen structure. Do not create empty layers or directories.
- Provide `README.md`, `CONTRIBUTING.md` and appropriate ignore rules; include licensing
  where applicable. Include the manifests, workspace files, lockfiles and toolchain settings
  required by the chosen ecosystem. No .NET solution file is required for other project types.
- Use consistent, descriptive names following ecosystem conventions. Match package, module
  and directory names where appropriate. Name tests so their relationship to production
  behaviour is clear; separate test categories only when justified.
- Respect ecosystem dependency management, including central version management and lockfiles
  where applicable. New dependencies require suitability and vulnerability review. Generated
  outputs, machine-local state and credentials MUST remain untracked; intentional generated
  source or distributable artifacts require a documented repository convention.
- GitHub and GitHub Actions are preferred defaults. Workflow definitions belong in
  `.github/workflows/` and SHOULD reuse local automation where practical. Existing approved
  platforms may remain. Use the project's actual build tools and commands.
- When Spec Kit is used, retain its supported generated layout at the repository root.
  The constitution holds enduring governance, `specs/` holds feature artifacts and `docs/`
  holds system documentation. Toolkits MUST NOT distribute secrets or personal settings,
  or weaken trust, approval or sandbox controls.

## .NET examples

These examples apply when .NET is the chosen stack. They are not a mandatory project template.

A small application can use one production project and a matching test project:

```text
Example/
├── README.md
├── CONTRIBUTING.md
├── Example.slnx
├── src/
│   └── Example.Console/
└── tests/
    └── Example.Console.Tests/
```

A layered application can use `Example.Domain`, `Example.Application`,
`Example.Infrastructure` and a host such as `Example.Api`. Domain has no references to
other solution projects; Application may reference Domain; Infrastructure may implement
Application or Domain abstractions; the host may reference Infrastructure for composition.
These names describe one architecture option rather than required layers for every project.

Use either a root `.sln` or `.slnx` for solution organisation, based on SDK and IDE support.
Avoid maintaining both independently without a documented need. Files such as
`.editorconfig`, `.gitattributes` and `global.json` can establish shared settings.
When central NuGet package management is enabled, maintain versions centrally.
Test projects may use `.Tests`, `.IntegrationTests` or `.FunctionalTests` suffixes.

## Related local guidance

- [Coding and Naming Standard](coding.md).
- [Delivery and Review Standard](delivery-review.md).
- [Documentation and AI Guidance Standard](documentation-ai.md).
