# Scaffold Decisions

## Destination and consent

**Decision** — Use the current filesystem location and accept `Y` or `Yes` in the existing prompt.

**Rationale** — The launch location is already visible to the developer. Empty Enter still exits, and a single read preserves the current host routing and cancellation boundary.

**Alternatives considered** — A directory argument adds a new input contract. Using the script's directory would target the bootstrapper installation.

## Common and optional folders

**Decision** — Create the common folders in the linked standard's representative tree. Describe optional automation, deployment and tooling folders without enabling them.

**Rationale** — The request covers layout and documentation before a solution profile or deployment target has been selected.

**Alternatives considered** — Precreating all illustrated children would commit users to unselected tooling or project variants.

## Guide lifecycle

**Decision** — Create `docs/repository-structure.md` exclusively and preserve a guide already at that path. Preflight known conflicts and keep any successfully created folders if a later write fails.

**Rationale** — An exclusive create protects the user's guide. Retaining empty directories lets a later run fill in missing items.

**Alternatives considered** — Overwriting the guide or rolling back directories could remove user content.
