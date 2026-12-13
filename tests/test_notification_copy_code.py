"""Verification codes must be copied sensitively and cleared only if unchanged."""
import importlib.util
from pathlib import Path
import subprocess
import unittest
from unittest.mock import patch

SCRIPT = Path(__file__).resolve().parents[1] / 'experiments/visual/straight-bar/notification_copy_code.py'
spec = importlib.util.spec_from_file_location('notification_copy_code', SCRIPT)
helper = importlib.util.module_from_spec(spec)
spec.loader.exec_module(helper)


class NotificationCopyCodeTest(unittest.TestCase):
    def test_copy_uses_sensitive_stdin(self):
        with patch.object(helper.subprocess, 'run') as run:
            helper.copy('123456')
            self.assertEqual(run.call_args.args[0], ['wl-copy', '--sensitive'])
            self.assertEqual(run.call_args.kwargs['input'], '123456')
            self.assertNotIn('123456', run.call_args.args[0])

    def test_clear_only_when_clipboard_is_unchanged(self):
        with patch.object(helper.subprocess, 'run', return_value=subprocess.CompletedProcess([], 0, stdout='123456')) as run:
            helper.clear_if_unchanged('123456')
            self.assertEqual(run.call_count, 2)
            self.assertEqual(run.call_args.args[0], ['wl-copy', '--clear'])
        with patch.object(helper.subprocess, 'run', return_value=subprocess.CompletedProcess([], 0, stdout='different')) as run:
            helper.clear_if_unchanged('123456')
            self.assertEqual(run.call_count, 1)

    def test_unavailable_clipboard_is_not_cleared(self):
        with patch.object(helper.subprocess, 'run', side_effect=FileNotFoundError) as run:
            helper.clear_if_unchanged('123456')
            self.assertEqual(run.call_count, 1)


if __name__ == '__main__':
    unittest.main()
