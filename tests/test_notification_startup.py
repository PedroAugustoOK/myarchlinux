"""Keep the existing session notification owner when starting the bar."""
import importlib.util
from pathlib import Path
import unittest
from unittest.mock import patch

SCRIPT = Path(__file__).resolve().parents[1] / 'experiments/visual/straight-bar/run_live.py'
spec = importlib.util.spec_from_file_location('myarch_run_live', SCRIPT)
runner = importlib.util.module_from_spec(spec)
spec.loader.exec_module(runner)


class NotificationStartupTest(unittest.TestCase):
    def selected_mode(self, arguments, free):
        with patch('sys.argv', ['run_live.py', *arguments]), patch.object(runner, 'check_session'), \
             patch.object(runner, 'notification_available', return_value=free), \
             patch.object(runner.os, 'execvpe') as execute:
            runner.main()
            return execute.call_args.args[2]['MYARCH_NOTIFICATIONS']

    def test_default_enables_only_when_name_is_free(self):
        self.assertEqual(self.selected_mode([], True), 'native')
        self.assertEqual(self.selected_mode([], False), 'disabled')

    def test_explicit_opt_out_and_conflict(self):
        self.assertEqual(self.selected_mode(['--no-notifications'], True), 'off')
        with self.assertRaises(RuntimeError):
            self.selected_mode(['--notifications'], False)


if __name__ == '__main__':
    unittest.main()
