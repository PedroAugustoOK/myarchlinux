"""Resource sampling against a private proc/sys fixture, without host metrics."""
import importlib.util
from pathlib import Path
import tempfile
import unittest


SOURCE = Path(__file__).resolve().parents[1] / 'experiments/visual/straight-bar/system_metrics.py'
SPEC = importlib.util.spec_from_file_location('system_metrics', SOURCE)
METRICS = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(METRICS)


class MetricsTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        root = Path(self.temp.name)
        self.proc, self.sysfs = root / 'proc', root / 'sys'
        self.proc.mkdir(); self.sysfs.mkdir()
        self.write(self.proc / 'stat', 'cpu 10 0 10 80 0 0 0 0\n')
        self.write(self.proc / 'meminfo', 'MemTotal: 1000 kB\nMemAvailable: 250 kB\n')
        self.write(self.proc / 'net/dev', 'head\nhead\n lo: 9 0 0 0 0 0 0 0 9\n eth0: 100 0 0 0 0 0 0 0 300\n')
        self.process(42, 'sample process', 10, 20, 99, 5)
        self.write(self.sysfs / 'class/hwmon/hwmon0/name', 'coretemp\n')
        self.write(self.sysfs / 'class/hwmon/hwmon0/temp1_label', 'Package id 0\n')
        self.write(self.sysfs / 'class/hwmon/hwmon0/temp1_input', '48000\n')
        self.sampler = METRICS.Sampler(self.proc, self.sysfs, root)

    @staticmethod
    def write(path, data):
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(data)

    def process(self, pid, name, user, system, start, rss):
        fields = ['S'] + ['0'] * 21
        fields[11] = str(user); fields[12] = str(system)
        fields[19] = str(start); fields[21] = str(rss)
        self.write(self.proc / str(pid) / 'stat', f'{pid} ({name}) ' + ' '.join(fields) + '\n')

    def test_two_samples_and_unavailable_gpu(self):
        first = self.sampler.sample(1)
        self.assertIsNone(first['cpu']); self.assertIsNone(first['network'])
        self.assertIsNone(first['gpu']); self.assertEqual(first['cpuTemp'], 48)
        self.assertEqual(first['memory'], {'used': 750 * 1024, 'total': 1000 * 1024})
        self.assertEqual(first['processes'][0]['name'], 'sample process')
        self.assertEqual(first['processes'][0]['cpu'], 0)
        self.write(self.proc / 'stat', 'cpu 20 0 20 160 0 0 0 0\n')
        self.write(self.proc / 'net/dev', 'head\nhead\n eth0: 300 0 0 0 0 0 0 0 400\n')
        self.process(42, 'sample process', 10 + self.sampler.clock_ticks, 20, 99, 5)
        second = self.sampler.sample(3)
        self.assertAlmostEqual(second['cpu'], 20)
        self.assertEqual(second['network'], {'down': 100, 'up': 50})
        self.assertEqual(second['processes'][0]['cpu'], 50)
        self.assertEqual(second['cpuHistory'], [20])

    def test_amd_sensors_and_nonzero_drm_index(self):
        hwmon = self.sysfs / 'class/hwmon'
        self.write(hwmon / 'hwmon0/name', 'k10temp')
        self.write(hwmon / 'hwmon0/temp1_label', 'Tdie')
        self.write(hwmon / 'hwmon0/temp2_label', 'Tctl')
        self.write(hwmon / 'hwmon0/temp2_input', '51100')
        self.write(hwmon / 'hwmon7/name', 'amdgpu')
        self.write(hwmon / 'hwmon7/temp1_input', '44700')
        self.write(self.sysfs / 'class/drm/card2/device/gpu_busy_percent', '21')
        result = self.sampler.sample(1)
        self.assertEqual((result['cpuTemp'], result['gpuTemp'], result['gpu']), (51.1, 44.7, 21))

    def test_gpu_and_pid_reuse_and_bad_fields(self):
        self.write(self.sysfs / 'class/drm/card0/device/gpu_busy_percent', '37\n')
        self.sampler.sample(1)
        self.process(42, 'new) process', 500, 0, 100, 5)
        self.write(self.proc / '43/stat', 'malformed')
        result = self.sampler.sample(3)
        self.assertEqual(result['gpu'], 37)
        self.assertEqual(result['processes'][0]['name'], 'new) process')
        self.assertEqual(result['processes'][0]['cpu'], 0)
        self.assertEqual(len(result['processes']), 1)


if __name__ == '__main__':
    unittest.main()
