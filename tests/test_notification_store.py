"""Exercise notification state privacy and bounded persistence."""
import importlib.util
import json
import os
from pathlib import Path
import tempfile
import time
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / 'experiments/visual/straight-bar/notification_store.py'
spec = importlib.util.spec_from_file_location('notification_store', SCRIPT)
store = importlib.util.module_from_spec(spec)
spec.loader.exec_module(store)


class NotificationStoreTest(unittest.TestCase):
    def test_redaction_retention_and_private_file(self):
        now = time.time()
        items = [{'id': str(i), 'title': 'Normal', 'message': 'Example', 'timestamp': now} for i in range(105)]
        items[0].update(title='Código de verificação', message='Código 839251')
        items[1]['timestamp'] = now - 90000
        result = store.sanitize({'quiet': True, 'history': items}, now=now)
        self.assertEqual(len(result['history']), 99)
        self.assertNotIn('839251', json.dumps(result))
        self.assertEqual(result['history'][0]['title'], 'Notificação sensível')
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'state.json'
            store.save(path, {'quiet': True, 'history': items})
            self.assertEqual(path.stat().st_mode & 0o777, 0o600)
            self.assertTrue(store.load(path)['quiet'])
            self.assertNotIn('839251', path.read_text())

    def test_invalid_existing_state_is_not_overwritten(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'state.json'
            path.write_text('{invalid')
            with self.assertRaises(ValueError):
                store.load(path)
            self.assertEqual(path.read_text(), '{invalid')

    def test_invalid_or_expired_entries_are_ignored(self):
        now = time.time()
        items = [{'timestamp': now - 86401}, {'timestamp': float('nan')},
                 {'timestamp': now + 90}, {'timestamp': now, 'title': 'ok'}]
        result = store.sanitize({'quiet': False, 'history': items}, now=now)
        self.assertEqual([entry['title'] for entry in result['history']], ['ok'])


if __name__ == '__main__':
    unittest.main()
