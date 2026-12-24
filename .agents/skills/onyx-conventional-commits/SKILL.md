---
name: onyx-conventional-commits
description: Apply Conventional Commits when drafting, reviewing, or writing Git commit messages, including squash commit messages.
---

# Conventional Commits

Use [Conventional Commits](https://www.conventionalcommits.org/) as the default for new commit messages. Follow any explicit message format required by the user or repository.

- Write the subject as `type(scope): summary`. Omit `(scope)` when it adds no useful context.
- Use `feat` for new features, `fix` for bug fixes, and a repository-supported type such as `docs` for other changes.
- For a breaking change, add `!` immediately before the subject's colon or add a `BREAKING CHANGE: <description>` footer. Describe the impact and any action users need to take.
- Add an optional body when the reason for the change needs context. Separate the subject, body, and footers with blank lines as applicable.

Example: `docs(wiki): publish the bootstrapper user guide`.

See the [Conventional Commits 1.0.0 specification](https://www.conventionalcommits.org/en/v1.0.0/) for the full format.
