"""Check runner diagnostics with isolated, harmless child processes."""

from contextlib import redirect_stdout
from io import StringIO
import sys
import unittest

from qt_runner import run_qt_tests


class QtRunnerTest(unittest.TestCase):
    def test_timeout_preserves_partial_stdout_and_stderr(self):
        output = StringIO()
        command = [
            sys.executable, "-u", "-c",
            "import sys, time; print('first result'); "
            "print('diagnostic', file=sys.stderr); time.sleep(10)",
        ]

        with redirect_stdout(output), self.assertRaisesRegex(
            AssertionError, "Fixture timed out after 0.5 seconds"
        ):
            run_qt_tests(command, env={}, timeout=0.5, heading="Fixture")

        self.assertIn("Fixture before timeout", output.getvalue())
        self.assertIn("first result", output.getvalue())
        self.assertIn("diagnostic", output.getvalue())

    def test_nonzero_exit_retains_output_and_status(self):
        output = StringIO()
        command = [sys.executable, "-c", "import sys; print('result'); sys.exit(7)"]

        with redirect_stdout(output):
            result = run_qt_tests(command, env={}, timeout=5, heading="Fixture")

        self.assertEqual(result.returncode, 7)
        self.assertEqual(result.stdout, "result\n")
        self.assertIn("Fixture\nresult", output.getvalue())
