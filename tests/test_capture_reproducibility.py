"""Controls for the capture comparator, independent of the desktop."""
import importlib.util
from pathlib import Path
import subprocess
import struct
import tempfile
import unittest
import zlib

MODULE = Path(__file__).resolve().parents[1] / 'experiments/visual/preview/audit36/repeat.py'
spec = importlib.util.spec_from_file_location('capture_repeat', MODULE)
repeat = importlib.util.module_from_spec(spec)
spec.loader.exec_module(repeat)


class CaptureComparisonTest(unittest.TestCase):
    def test_channel_histograms_include_alpha_and_multilevel_changes(self):
        def png(path, raw):
            def chunk(name, data):
                return struct.pack('>I', len(data))+name+data+struct.pack('>I', zlib.crc32(name+data))
            header = struct.pack('>IIBBBBB', 2, 1, 8, 6, 0, 0, 0)
            path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR', header)+
                             chunk(b'IDAT', zlib.compress(b'\0'+bytes(raw)))+chunk(b'IEND', b''))
        with tempfile.TemporaryDirectory(prefix='capture-histogram-') as temporary:
            base, altered = Path(temporary)/'base.png', Path(temporary)/'altered.png'
            png(base, [10,20,30,255,0,0,0,255])
            png(altered, [11,20,30,254,0,3,0,255])
            result = repeat.compare(base, altered)
            self.assertEqual(result['different_pixels'], 2)
            self.assertEqual(result['bbox'], [0,0,2,1])
            self.assertEqual(result['pixel_max_delta_histogram'], {1:1,3:1})
            self.assertEqual(result['channel_delta_histogram'], {'R':{1:1},'G':{3:1},'B':{},'A':{1:1}})

    def test_snapshot_comparison_and_capture_association(self):
        snapshots = {'example': {'first': {'opacity': 1.0, 'chain': [{'x': 1.25, 'name': 'panel'}]},
                                 'repeat': {'opacity': 1.0, 'chain': [{'x': 1.25, 'name': 'panel'}]}}}
        first = repeat.snapshot_for_capture(snapshots, 'example.png', 'first')
        second = repeat.snapshot_for_capture(snapshots, 'example.png', 'repeat')
        self.assertEqual(repeat.snapshot_differences(first, second), [])
        changed = {'chain': [{'name': 'panel', 'x': 1.250000000000001}], 'opacity': 1.0}
        differences = repeat.snapshot_differences(first, changed)
        self.assertEqual([d['path'] for d in differences], ['/chain/0/x'])
        changed['chain'][0]['name'] = 'other'
        self.assertEqual([d['path'] for d in repeat.snapshot_differences(first, changed)],
                         ['/chain/0/name', '/chain/0/x'])
        with self.assertRaises(ValueError):
            repeat.snapshot_for_capture(snapshots, 'other.png', 'first')
        geometry = {'chain': [{'origin': [10.25, 20], 'width': 40, 'height': 30,
                               'basisX': [1, 0], 'basisY': [0, 1]}]}
        self.assertEqual(repeat.mapped_region(geometry), [10, 20, 41, 30])
        geometry['chain'][0]['basisX'] = [0.5, 0]
        with self.assertRaises(ValueError):
            repeat.mapped_region(geometry)

    def test_identical_pixel_and_metadata_controls(self):
        with tempfile.TemporaryDirectory(prefix='capture-compare-') as temporary:
            base = Path(temporary) / 'base.png'
            altered = Path(temporary) / 'altered.png'
            metadata = Path(temporary) / 'metadata.png'
            subprocess.run(['magick', '-size', '3x2', 'xc:#ffffff', str(base)], check=True)
            subprocess.run(['magick', str(base), '-fill', '#000000', '-draw', 'point 1,0', str(altered)], check=True)
            subprocess.run(['magick', str(base), '-set', 'comment', 'synthetic metadata control', str(metadata)], check=True)
            same = repeat.compare(base, base)
            self.assertTrue(same['bytes_equal'] and same['pixels_equal'])
            self.assertEqual(same['different_pixels'], 0)
            changed = repeat.compare(base, altered)
            self.assertFalse(changed['pixels_equal'])
            self.assertEqual(changed['different_pixels'], 1)
            self.assertEqual(changed['bbox'], [1, 0, 2, 1])
            self.assertEqual(changed['pixel_max_delta_histogram'], {255: 1})
            self.assertEqual(changed['channel_delta_histogram'],
                             {'R': {255: 1}, 'G': {255: 1}, 'B': {255: 1}, 'A': {}})
            encoded = repeat.compare(base, metadata)
            self.assertFalse(encoded['bytes_equal'])
            self.assertTrue(encoded['pixels_equal'])
            self.assertEqual(encoded['different_pixels'], 0)


if __name__ == '__main__':
    unittest.main()
