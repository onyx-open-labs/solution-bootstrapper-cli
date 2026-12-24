---
name: onyx-docs-maintenance
description: Assess documentation impact and update repository guidance when CLI behaviour, setup, architecture, or support procedures change in Solution Bootstrapper CLI. Use when planning, implementing, or reviewing such changes, or when maintaining project documentation.
---

# Onyx Documentation Maintenance

Use the [documentation standard](../../../docs/standards/documentation-ai.md) and
[delivery standard](../../../docs/standards/delivery-review.md) for requirements.
Compare the proposed or implemented change with the current README, relevant project
decisions, and feature contracts. Search for affected commands, options, paths, and
examples in existing documentation.

Use the existing source of truth for each topic and link to it from related pages.
Create a page or folder when there is material worth maintaining there.

| Location | Content |
| --- | --- |
| `README.md` | Setup, CLI usage, common commands, and links to detailed guidance |
| `docs/architecture/` | Current system structure, dependencies, and integration boundaries |
| `docs/design/` | Detailed technical design that maintainers need after delivery |
| `docs/decisions/` | Significant decisions, rationale, and superseding decisions |
| `docs/operations/` | Support, troubleshooting, deployment, and recovery procedures as applicable |
| `docs/api/` | Reference for supported interfaces when a dedicated reference is useful |
| `docs/standards/` | Engineering standards, updated through repository governance |
| `specs/<feature>/` | Feature requirements, contracts, plans, and verification evidence |

For example, a new CLI switch belongs in the README usage and the relevant feature
contract. Update the project decision if the switch changes an architectural choice.
If the scaffold layout or the guide it generates changes, check the guide text in
[the source script](../../../src/Start-SolutionBootstrapper.ps1) against the
[scaffold contract](../../../specs/003-scaffold-folders/contracts/scaffold.md) and README.

During planning, identify the documentation work alongside the change. During
implementation, update the affected pages and check changed local links, commands,
and examples against the repository and available verification. During review,
report stale or missing guidance with the affected file and observable behaviour.
Record the documentation impact and any verification limits in the delivery summary.
