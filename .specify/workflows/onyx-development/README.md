# Onyx Development

Run from the repository root after creating and clarifying the active feature's
specification:

```powershell
specify workflow run ./.specify/workflows/onyx-development/workflow.yml
```

This is a local YAML workflow; it does not need a workflow registry entry.
The bundled `speckit` workflow remains available for the full specification cycle.

To run just one stage with automatic model and reasoning selection, use the workflow
runner from PowerShell:

```powershell
specify workflow run ./.specify/workflows/onyx-development/workflow.yml --input step=implement
specify workflow run ./.specify/workflows/onyx-development/workflow.yml --input step=converge
```

The `step` input accepts `plan`, `tasks`, `implement`, `converge`, or `all` (the default).
A single-stage run performs only that stage; it does not regenerate earlier artifacts
or run later stages. Ensure its prerequisites and any needed plan approval are already
satisfied. The full run retains its plan approval gate. Existing run snapshots are
unchanged; use a new run to pick up this input.

The model allocation below comes from this YAML. Invoking `$speckit-implement` directly
inside Codex does not load the workflow settings and uses the current Codex session's
model. The workflow runner starts the selected stage with its configured settings.

| Step | Model | Reasoning effort | Purpose |
| --- | --- | --- | --- |
| plan | gpt-6.3-astra | high | Resolve technical decisions and constraints |
| review-plan | Human | — | Approve the plan or abort |
| tasks | gpt-6.2-sol | low | Break the approved plan into actionable tasks |
| implement | gpt-6.2-sol | medium | Implement and verify the tasks |
| converge | gpt-6.3-astra | high | Assess implementation against the feature artifacts |

These are the requested model IDs, not verified availability or performance claims.
Confirm that your Codex account supports both models and the selected effort levels.
Task generation inherits the workflow model; implementation inherits both model and
effort. This allocation reserves high effort for design and final assessment. Raise
task generation to medium if dependency ordering or requirement coverage is poor.

Use a Specify CLI version that supports per-step `reasoning_effort` with Codex.
Older versions can silently ignore this setting; a `requires.speckit_version`
declaration alone does not enforce support. Model availability depends on your account;
the runner does not substitute a default when a configured model is unavailable.

Review the generated plan at the gate. For a paused noninteractive run, inspect
`specify workflow status <run_id>` and resume with:

```powershell
specify workflow resume <run_id> --input onyx_review_plan_verdict=approve
```

Convergence can append remediation tasks; it does not implement them. If it reports
`tasks_appended`, use the `step=implement` and `step=converge` commands above again;
the runner applies the same model allocation until the specified work converges or a blocker needs review.
The workflow performs one convergence assessment and does not automatically loop.

## Verification

`specify workflow info ./.specify/workflows/onyx-development/workflow.yml` validates
and displays the definition without starting an agent. Routing regression tests are in
`tests/Test-OnyxWorkflow.py`; run them with the Python environment used by the installed
Specify CLI, which already supplies `specify_cli`. Do not install dependencies just to
run these tests.

The five regression tests passed on 2026-12-23 using the installed Specify engine.
They cover all four single-stage selections and inherited model/effort arguments,
the default full-run approval pause, approved stage ordering, rejection and invalid input.
AI dispatch is mocked; these checks do not establish account access to the models.
Run state is confined to disposable test directories. Existing feature run state is untouched.

References: [workflow settings](https://github.github.com/spec-kit/workflows/api.html),
[Codex dispatch](https://github.github.com/spec-kit/integrations/codex.html), and
[workflow commands](https://github.github.com/spec-kit/workflows/cli.html).
