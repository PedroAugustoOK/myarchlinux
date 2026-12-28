"""Checks for the theme-aware Fastfetch launcher and native configuration."""

import json
import os
import shutil
from pathlib import Path
import subprocess
import tempfile
import tomllib
import unittest

ROOT = Path(__file__).resolve().parents[1]
LAUNCHER = ROOT / "config/fastfetch/bin/fastfetch"
CONFIG = ROOT / "config/fastfetch/config.jsonc"
THEMES = ROOT / "experiments/visual/straight-bar/appearance/themes"


@unittest.skipUnless(Path('/usr/bin/fastfetch').is_file(), 'fastfetch is unavailable')
class FastfetchThemeTest(unittest.TestCase):
    def invoke(self, config_home, *args, config=CONFIG):
        logo_dir = config_home / '.config/fastfetch'
        logo_dir.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(ROOT / 'config/fastfetch/owner-arch-logo.txt', logo_dir / 'owner-arch-logo.txt')
        env = os.environ.copy()
        env['HOME'] = str(config_home)
        env.pop('NO_COLOR', None)
        env['XDG_CONFIG_HOME'] = str(config_home)
        return subprocess.run([str(LAUNCHER), '--config', str(config), *args],
                              env=env, capture_output=True, check=True).stdout

    def test_all_six_theme_accents_reach_arch_logo_and_title(self):
        with tempfile.TemporaryDirectory() as tmp:
            config_home = Path(tmp)
            target = config_home / 'myarchlinux/theme-colors.json'
            target.parent.mkdir()
            for family in ('lula', 'oraculo', 'veredas'):
                for mode in ('light', 'dark'):
                    with self.subTest(theme=f'{family}-{mode}'):
                        with (THEMES / f'{family}-{mode}/colors.toml').open('rb') as f:
                            accent = tomllib.load(f)['accent']
                        target.write_text(json.dumps({'colors': {'accent': accent}}))
                        output = self.invoke(config_home, '--pipe', 'false')
                        rgb = tuple(int(accent[i:i + 2], 16) for i in (1, 3, 5))
                        escape = ('38;2;%d;%d;%d' % rgb).encode()
                        logo = self.invoke(config_home, '--pipe', 'false', '--structure', 'break')
                        self.assertIn(escape, logo)
                        self.assertIn('⣠⠟⠋⠁'.encode(), logo)
                        self.assertNotIn(b'$1', logo)
                        title_output = self.invoke(config_home, '--pipe', 'false',
                                                   '--logo', 'none', '--structure', 'title')
                        self.assertIn(escape, title_output)
                        self.assertIn(b'CPU', output)
                        self.assertNotIn(b'%%', output)

    def test_missing_or_invalid_theme_falls_back_and_arguments_work(self):
        with tempfile.TemporaryDirectory() as tmp:
            config_home = Path(tmp)
            self.assertIn(b'fastfetch', self.invoke(config_home, '--version').lower())
            target = config_home / 'myarchlinux/theme-colors.json'
            target.parent.mkdir()
            for content in ('{', '{"colors": null}', '{"colors":{"accent":"red"}}'):
                target.write_text(content)
                output = self.invoke(config_home, '--logo', 'none', '--pipe', 'true')
                self.assertIn(b'CPU', output)
                self.assertEqual(output.count('●'.encode()), 5)
                self.assertNotIn(b'\x1b', output)
                self.assertNotIn(b'JsonConfig Error', output)
                fallback_logo = self.invoke(config_home, '--pipe', 'false', '--structure', 'break')
                self.assertIn(b'\x1b[36m', fallback_logo)

    def test_plain_output_and_explicit_logo_color_override(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            target = home / 'myarchlinux/theme-colors.json'
            target.parent.mkdir()
            target.write_text('{"colors":{"accent":"#537b3f"}}')
            plain = self.invoke(home, '--pipe', 'true', '--logo', 'none')
            self.assertNotIn(b'\x1b', plain)
            plain_logo = self.invoke(home, '--pipe', 'true', '--structure', 'break')
            self.assertIn('⣠⠟⠋⠁'.encode(), plain_logo)
            self.assertNotIn(b'$1', plain_logo)
            art = (ROOT / 'config/fastfetch/owner-arch-logo.txt').read_text().splitlines()
            self.assertEqual(len(art), 13)
            for line in art:
                self.assertTrue(line.startswith('$1'))
                self.assertIn(line[2:].encode(), plain_logo)
            layout = self.invoke(home, '--pipe', 'true').decode()
            for label in ('CPU', 'Kernel'):
                row = next(line for line in layout.splitlines() if label in line)
                self.assertGreaterEqual(row.index(label), 32)
            overridden = self.invoke(home, '--pipe', 'false', '--structure', 'title',
                                     '--logo-color-1', '#010203')
            self.assertIn(b'38;2;1;2;3', overridden)
            builtin = self.invoke(home, '--pipe', 'true', '--structure', 'break', '--logo', 'arch')
            self.assertNotIn('⣠⠟⠋⠁'.encode(), builtin)
            self.assertGreater(len(builtin), 500)

    def test_section_frames_alignment_and_colored_readings(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            layout = self.invoke(home, '--logo', 'none', '--pipe', 'true').decode()
            lines = layout.splitlines()
            headings = [line for line in lines if line.startswith('╭')]
            footers = [line for line in lines if line.startswith('╰')]
            self.assertEqual([line.split()[1] for line in headings], ['Sistema', 'Sessão', 'Hardware'])
            self.assertEqual(len(footers), 3)
            self.assertEqual({line.index('┬') for line in headings}, {15})
            self.assertEqual({line.index('┴') for line in footers}, {15})
            self.assertEqual({line.index('╴') for line in headings + footers}, {45})
            rows = [line for line in lines if line.startswith('│')]
            self.assertEqual({line.index('│', 1) for line in rows}, {15})
            colored = self.invoke(home, '--logo', 'none', '--pipe', 'false')
            for label in ('RAM', 'Disco'):
                row = next(line for line in rows if f'  {label}' in line)
                self.assertNotIn('%', row)
                self.assertRegex(row[18:], r'^\d.+ / \d.+$')
                colored_row = next(line for line in colored.splitlines() if label.encode() in line)
                self.assertNotIn(b'%', colored_row)
                self.assertRegex(colored_row, rb'\x1b\[3[123]m[^\x1b]+\x1b\[m / [^\x1b]+$')
            for label, color in (('Sistema', b'36'), ('Sessão', b'34'), ('Hardware', b'35')):
                self.assertIn(b'\x1b[1;' + color + b'm' + label.encode(), colored)

    def test_usage_formatter_reuses_color_and_preserves_plain_values(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            config = json.loads(CONFIG.read_text())
            states = ((r'\27[32m 20%\27[m', b'\x1b[32m64 GiB\x1b[m'),
                      (r'\27[33m 80%\27[m', b'\x1b[33m64 GiB\x1b[m'),
                      (r'\27[31m100%\27[m', b'\x1b[31m64 GiB\x1b[m'),
                      (' 80%', b'64 GiB'), ('', b'64 GiB'))
            config['modules'] = [
                {'type': 'custom', 'format': f"lua:return formatUsage('64 GiB', '80 GiB', '{percent}')"}
                for percent, _ in states
            ]
            target = home / 'usage.jsonc'
            target.write_text(json.dumps(config))
            output = self.invoke(home, '--logo', 'none', '--pipe', 'false', config=target)
            for row, (_, expected) in zip(output.splitlines(), states, strict=True):
                self.assertNotIn(b'%', row)
                self.assertTrue(row.endswith(expected + b' / 80 GiB'), row)


if __name__ == '__main__':
    unittest.main()
