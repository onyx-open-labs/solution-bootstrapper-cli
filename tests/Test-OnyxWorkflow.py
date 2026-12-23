"""Run with Specify's existing Python environment; never launches an AI process."""

from pathlib import Path
from contextlib import redirect_stdout
from io import StringIO
import tempfile
import unittest
from unittest.mock import patch

from specify_cli.integrations.codex import CodexIntegration
from specify_cli.workflows.engine import WorkflowEngine
from specify_cli.workflows.step.command import CommandStep


WORKFLOW = Path(__file__).resolve().parents[1] / ".specify/workflows/onyx-development/workflow.yml"
EXPECTED = {
    "plan": ("gpt-6.3-astra", "high"),
    "tasks": ("gpt-6.2-sol", "low"),
    "implement": ("gpt-6.2-sol", "medium"),
    "converge": ("gpt-6.3-astra", "high"),
}


class WorkflowSelectionTests(unittest.TestCase):
    def run_workflow(self, inputs):
        with tempfile.TemporaryDirectory(prefix="onyx-workflow-") as directory:
            engine = WorkflowEngine(Path(directory))
            definition = engine.load_workflow(WORKFLOW)
            self.assertEqual(engine.validate(definition), [])
            calls = []

            def dispatch(command, integration, model, args, context, integration_args,
                         integration_options, **settings):
                self.assertEqual(integration, "codex")
                argv = CodexIntegration().build_exec_args(
                    command, model=model,
                    reasoning_effort=settings.get("reasoning_effort"),
                )
                self.assertEqual(argv[argv.index("--model") + 1], model)
                self.assertIn(
                    'model_reasoning_effort="' + settings["reasoning_effort"] + '"', argv
                )
                calls.append((command, model, settings["reasoning_effort"]))
                return {"exit_code": 0, "stdout": "", "stderr": ""}

            # Patch the dispatch boundary before running any workflow step.
            # All routing, inheritance, validation and gates use the real engine.
            with patch.object(CommandStep, "_try_dispatch", side_effect=dispatch), \
                    patch("sys.stdin", StringIO()), redirect_stdout(StringIO()):
                state = engine.execute(definition, inputs=inputs)
            return state.status.value, calls

    def test_each_stage_selects_only_its_configured_model_and_effort(self):
        for step, (model, effort) in EXPECTED.items():
            with self.subTest(step=step):
                status, calls = self.run_workflow({"step": step})
                self.assertEqual(status, "completed")
                self.assertEqual(calls, [("speckit." + step, model, effort)])

    def test_default_full_run_preserves_approval_gate(self):
        status, calls = self.run_workflow({})
        self.assertEqual(status, "paused")
        self.assertEqual(calls, [("speckit.plan", *EXPECTED["plan"])])

    def test_approved_full_run_keeps_stage_order_and_model_allocation(self):
        status, calls = self.run_workflow({"onyx_review_plan_verdict": "approve"})
        self.assertEqual(status, "completed")
        self.assertEqual(calls, [("speckit." + step, *values) for step, values in EXPECTED.items()])

    def test_rejection_stops_before_tasks_and_implementation(self):
        status, calls = self.run_workflow({"onyx_review_plan_verdict": "reject"})
        self.assertEqual(status, "aborted")
        self.assertEqual(calls, [("speckit.plan", *EXPECTED["plan"])])

    def test_unknown_stage_is_rejected_before_dispatch(self):
        with self.assertRaises(ValueError):
            self.run_workflow({"step": "unknown"})


if __name__ == "__main__":
    unittest.main()
