#!/usr/bin/env python3
"""Read bounded system metrics for the visible resource panel; no writes."""
import json
import os
from pathlib import Path
import re
import sys
import time


class Sampler:
    def __init__(self, proc=Path('/proc'), sysfs=Path('/sys'), root=Path('/')):
        self.proc, self.sysfs, self.root = proc, sysfs, root
        self.previous_cpu = None
        self.previous_network = None
        self.previous_processes = {}
        self.process_total = 0
        self.previous_time = None
        self.cpu_history = []
        self.gpu_history = []
        self.clock_ticks = os.sysconf('SC_CLK_TCK')
        self.page_size = os.sysconf('SC_PAGE_SIZE')

    @staticmethod
    def read(path):
        try:
            return path.read_text(errors='replace').strip()
        except OSError:
            return ''

    def cpu(self):
        try:
            values = [int(value) for value in self.read(self.proc / 'stat').splitlines()[0].split()[1:9]]
            idle, total = values[3] + values[4], sum(values)
            old = self.previous_cpu
            self.previous_cpu = (idle, total)
            if old and total > old[1]:
                return max(0, min(100, 100 * (1 - (idle - old[0]) / (total - old[1]))))
        except (IndexError, ValueError):
            pass
        return None

    def memory(self):
        try:
            entries = {line.split(':', 1)[0]: int(line.split(':', 1)[1].split()[0])
                       for line in self.read(self.proc / 'meminfo').splitlines() if ':' in line}
            total = entries['MemTotal'] * 1024
            used = max(0, total - entries['MemAvailable'] * 1024)
            return {'used': used, 'total': total} if total > 0 else None
        except (KeyError, ValueError, IndexError):
            return None

    def disk(self):
        try:
            info = os.statvfs(self.root)
            total = info.f_blocks * info.f_frsize
            used = (info.f_blocks - info.f_bfree) * info.f_frsize
            return {'used': used, 'total': total} if total > 0 else None
        except OSError:
            return None

    def network(self, elapsed):
        received = sent = 0
        found = False
        for line in self.read(self.proc / 'net/dev').splitlines()[2:]:
            if ':' not in line:
                continue
            name, fields = line.split(':', 1)
            if name.strip() == 'lo':
                continue
            try:
                values = fields.split()
                received += int(values[0]); sent += int(values[8]); found = True
            except (ValueError, IndexError):
                continue
        if not found:
            return None
        old = self.previous_network
        self.previous_network = (received, sent)
        if old is None or not elapsed:
            return None
        return {'down': max(0, (received - old[0]) / elapsed), 'up': max(0, (sent - old[1]) / elapsed)}

    def temperature(self, names):
        for device in sorted((self.sysfs / 'class/hwmon').glob('hwmon*')):
            if self.read(device / 'name').lower() not in names:
                continue
            sensors = sorted(device.glob('temp*_input'))
            sensors.sort(key=lambda path: 0 if any(x in self.read(path.with_name(path.name.replace('_input', '_label'))).lower()
                                                   for x in ('package', 'tctl', 'edge')) else 1)
            for path in sensors:
                try:
                    value = int(self.read(path)) / 1000
                    if -20 <= value <= 150:
                        return value
                except ValueError:
                    pass
        return None

    def gpu(self):
        for card in sorted((self.sysfs / 'class/drm').glob('card[0-9]*')):
            if not re.fullmatch(r'card\d+', card.name):
                continue
            try:
                value = float(self.read(card / 'device/gpu_busy_percent'))
                if 0 <= value <= 100:
                    return value
            except ValueError:
                pass
        return None

    def processes(self, elapsed):
        result, current = [], {}
        for directory in self.proc.iterdir():
            if not directory.name.isdecimal():
                continue
            data = self.read(directory / 'stat')
            close = data.rfind(')')
            start = data.find('(')
            if start < 0 or close < start:
                continue
            fields = data[close + 1:].split()
            try:
                pid = int(directory.name)
                ticks = int(fields[11]) + int(fields[12])
                starttime = int(fields[19])
                ram = max(0, int(fields[21]) * self.page_size / 1048576)
            except (ValueError, IndexError):
                continue
            key = (pid, starttime)
            current[key] = ticks
            previous = self.previous_processes.get(key)
            cpu = max(0, (ticks - previous) / self.clock_ticks / elapsed * 100) if previous is not None and elapsed else 0
            name = ''.join(c if c.isprintable() else ' ' for c in data[start + 1:close]).strip()[:80] or '?'
            result.append({'name': name, 'pid': pid, 'cpu': round(cpu, 1), 'ram': round(ram), 'glyph': '\uea35'})
        self.previous_processes = current
        result.sort(key=lambda entry: (-entry['cpu'], -entry['ram'], entry['pid']))
        self.process_total = len(result)
        return result[:500]

    def sample(self, now=None):
        now = time.monotonic() if now is None else now
        elapsed = max(0, now - self.previous_time) if self.previous_time is not None else None
        self.previous_time = now
        cpu, gpu = self.cpu(), self.gpu()
        if cpu is not None:
            self.cpu_history = (self.cpu_history + [round(cpu, 1)])[-24:]
        if gpu is not None:
            self.gpu_history = (self.gpu_history + [round(gpu, 1)])[-24:]
        processes = self.processes(elapsed)
        return {'cpu': cpu, 'cpuTemp': self.temperature({'coretemp', 'k10temp', 'zenpower'}),
                'gpu': gpu, 'gpuTemp': self.temperature({'amdgpu', 'nouveau'}),
                'cpuHistory': self.cpu_history, 'gpuHistory': self.gpu_history,
                'memory': self.memory(), 'disk': self.disk(), 'network': self.network(elapsed),
                'processes': processes, 'processTotal': self.process_total}


def main():
    sampler = Sampler()
    try:
        while True:
            print(json.dumps(sampler.sample(), ensure_ascii=False, separators=(',', ':')), flush=True)
            time.sleep(2)
    except (BrokenPipeError, KeyboardInterrupt):
        pass


if __name__ == '__main__':
    main()
