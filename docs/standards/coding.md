# Coding and Naming Standard

**Status:** Effective when merged to `main` | **Version:** 0.2.0 | **Reviewed:** 2026-12-23

This document contains the local baseline for this topic. Apply only to relevant capabilities
and changes. See the [standards index](README.md) for authority, requirement levels and
adoption decisions. Changes take effect when merged to `main`.

## Requirements and conventions

Code MUST express intent through domain terminology, cohesive modules and types, focused functions,
explicit dependencies and predictable control flow. Query-style methods MUST NOT hide
mutations. New abstractions and dependencies MUST have a stated purpose; reuse existing
suitable capabilities where practical.

Contributors and AI assistants MUST read relevant files and instructions before editing,
make the smallest useful change, and preserve public behaviour unless its modification is
within the agreed scope. Unrelated rewrites, formatting and renames MUST NOT accompany a
change. Refactoring MUST preserve observable behaviour and use relevant test protection.

### Language and toolchain conventions

Follow the selected language and ecosystem conventions, formatter and static analysis
settings. Respect supported runtime, compiler and language versions. Use the ecosystem’s
async and cancellation model without blocking asynchronous workflows unnecessarily.

### .NET / C# examples

Apply the following conventions only when working in a C# project; other languages use
their own documented conventions.

- C# types, methods, properties and constants use PascalCase; locals and parameters use
  camelCase; private instance fields use `_camelCase`; interfaces use `I`; asynchronous
  methods use `Async`. Respect documented local exceptions and behaviour-focused test names.
- Respect approved framework, language and nullable settings. Async code MUST NOT block on
  `.Result` or `.Wait()`; avoid `async void` except event handlers and propagate cancellation
  where appropriate.

## Related local guidance

- [Repository and Architecture Standard](repository-architecture.md).
- [Testing Standard](testing.md).
- [Documentation and AI Guidance Standard](documentation-ai.md).
