import hashlib
import pathlib
import struct
import subprocess
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
SCRIPT = ROOT / 'experiments/visual/preview/capture-stage40.sh'
HISTORY = ROOT / 'experiments/visual/preview/references'


class CaptureOutputSafety(unittest.TestCase):
    def test_new_destination_and_rejections_preserve_history(self):
        def hashes():
            return {p.name: hashlib.sha256(p.read_bytes()).hexdigest()
                    for p in HISTORY.glob('stage40-*.png')}

        before = hashes()
        self.assertTrue(before)
        with tempfile.TemporaryDirectory() as folder:
            base = pathlib.Path(folder)
            existing = base / 'existing'
            existing.mkdir()
            sentinel = existing / 'stage40-play.png'
            sentinel.write_bytes(b'keep')
            alias = base / 'history-alias'
            alias.symlink_to(HISTORY, target_is_directory=True)
            for args in ([], ['--output', str(existing)],
                         ['--output', str(HISTORY)],
                         ['--output', str(alias / 'new-output')]):
                run = subprocess.run([str(SCRIPT), *args], capture_output=True, text=True)
                self.assertNotEqual(run.returncode, 0, args)
                self.assertNotIn('Start testing of qmltestrunner', run.stdout)
            self.assertEqual(sentinel.read_bytes(), b'keep')
            output = base / 'new-output'
            run = subprocess.run([str(SCRIPT), '--output', str(output)],
                                 capture_output=True, text=True, timeout=120)
            self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
            names = ['stage40-' + n for n in ('play', 'pause', 'hover', 'disabled')]
            names += ['stage41-' + n for n in ('off', 'shuffle', 'loop', 'both', 'no-media')]
            for name in names:
                data = (output / (name + '.png')).read_bytes()
                self.assertEqual(data[:8], b'\x89PNG\r\n\x1a\n')
                self.assertEqual(struct.unpack('>II', data[16:24]), (230, 52))
            again = subprocess.run([str(SCRIPT), '--output', str(output)], capture_output=True)
            self.assertNotEqual(again.returncode, 0)
        self.assertEqual(before, hashes())
