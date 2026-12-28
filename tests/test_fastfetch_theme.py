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
    def invoke(self, config_home, *args):
        logo_dir = config_home / '.config/fastfetch'
        logo_dir.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(ROOT / 'config/fastfetch/owner-arch-logo.txt', logo_dir / 'owner-arch-logo.txt')
        env = os.environ.copy()
        env['HOME'] = str(config_home)
        env.pop('NO_COLOR', None)
        env['XDG_CONFIG_HOME'] = str(config_home)
        return subprocess.run([str(LAUNCHER), '--config', str(CONFIG), *args],
                              env=env, capture_output=True, check=True).stdout

    def test_all_six_theme_accents_reach_arch_logo_and_labels(self):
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
                        self.assertGreater(output.count(escape), 3)
                        logo = self.invoke(config_home, '--pipe', 'false', '--structure', 'break')
                        self.assertIn(escape, logo)
                        self.assertIn('⣠⠟⠋⠁'.encode(), logo)
                        self.assertNotIn(b'$1', logo)
                        label_output = self.invoke(config_home, '--pipe', 'false',
                                                   '--logo', 'none', '--structure', 'os')
                        self.assertIn(escape, label_output)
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

    def test_section_rules_column_alignment_and_colored_readings(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            layout = self.invoke(home, '--logo', 'none', '--pipe', 'true').decode()
            lines = layout.splitlines()
            sections = [line for line in lines if '─' in line]
            self.assertEqual([line.split()[0] for line in sections], ['Sistema', 'Sessão', 'Hardware'])
            self.assertEqual({len(line) for line in sections}, {38})
            self.assertEqual({line.index('│') for line in lines if '│' in line}, {12})
            for label in ('RAM', 'Disco'):
                row = next(line for line in lines if f'  {label}' in line)
                self.assertRegex(row, r'│.+ / .+  \d+%$')
            colored = self.invoke(home, '--logo', 'none', '--pipe', 'false')
            for label, color in (('Sistema', b'36'), ('Sessão', b'34'), ('Hardware', b'35')):
                self.assertIn(b'\x1b[1;' + color + b'm' + label.encode(), colored)
            self.assertRegex(colored, rb'\x1b\[3[123]m\d+%')


if __name__ == '__main__':
    unittest.main()
