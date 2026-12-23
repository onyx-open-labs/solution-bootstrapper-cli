# Data Lifecycle and Migrations Standard

**Status:** Effective when merged to `main` | **Version:** 0.1.0 | **Reviewed:** 2026-12-23

Applies to relevant capabilities in any project type. See the [standards index](README.md)
for requirement levels and governance. Record applicability in the project plan; a library,
static site or local tool need not adopt controls for services or data it does not operate.

## Data applicability and ownership

Projects handling persistent, personal, confidential or operationally important data MUST
identify categories, ownership, access needs, retention and deletion requirements. Minimise
collection and use synthetic or appropriately sanitised test data. Document relevant storage,
export and backup boundaries without including secrets or sensitive records.

Where recoverability is required, define backup, restoration and acceptable data-loss
objectives from project requirements. Retention and deletion rules MUST address relevant
copies, exports and backups, including documented technical or legal limitations.
A project without persistent state can record that migration and backup requirements do not apply.

## Schema and state changes

Persistent schema or format changes MUST include a versioned migration or documented
conversion procedure, expected impact, compatibility with supported application versions,
and verification of the resulting state. Avoid editing previously applied migrations where
the migration system relies on immutable history.

Assess data volume, locks, execution time, availability, storage and partial failure risks.
For rolling deployment, plan old/new application compatibility; prefer staged expansion,
backfill and contraction where practical. Long-running work SHOULD be resumable with
explicit progress and duplicate-effect handling.

## Verification and recovery

Before running a consequential migration, verify it against representative, safe data and
record preconditions, integrity checks and recovery steps. Define behaviour after interruption
or retry. Destructive or irreversible changes MUST identify potential data loss and have
an explicit recovery or forward-repair plan before execution. Test restoration where it is
relied on; the existence of a backup alone is not recovery evidence.

After execution, verify expected counts, invariants and compatibility where relevant, and
record failures or partial completion. A migration plan does not authorise production
execution; perform it only within the user's scope and deployment controls.

## Related local guidance

- [Security and configuration](configuration-security.md).
- [Contracts and compatibility](contracts-compatibility.md).
- [Release and operational readiness](release-operations.md).
