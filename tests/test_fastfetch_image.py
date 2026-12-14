"""Exercise image generation, theme changes and terminal fallback."""

import fcntl
import importlib.machinery
import importlib.util
import json
import os
import pty
import select
from pathlib import Path
import shutil
import subprocess
import struct
import tempfile
import termios
import time
import tomllib
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
LAUNCHER = ROOT / 'config/fastfetch/bin/fastfetch'
CONFIG = ROOT / 'config/fastfetch/config.jsonc'
SYSTEM_LOGO = Path('/usr/share/pixmaps/archlinux-logo.svg')

loader = importlib.machinery.SourceFileLoader('myarch_fastfetch', str(LAUNCHER))
spec = importlib.util.spec_from_loader(loader.name, loader)
launcher = importlib.util.module_from_spec(spec)
loader.exec_module(launcher)


@unittest.skipUnless(SYSTEM_LOGO.is_file() and shutil.which('magick')
                     and Path('/usr/bin/fastfetch').is_file(),
                     'system Arch SVG, ImageMagick and Fastfetch are required')
class FastfetchImageTest(unittest.TestCase):
    def test_raster_color_alpha_cache_and_source_invalidation(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            source = root / 'arch.svg'
            source.write_bytes(SYSTEM_LOGO.read_bytes())
            with mock.patch.object(launcher, 'SYSTEM_LOGO', source), \
                    mock.patch.dict(os.environ, {'XDG_CACHE_HOME': str(root / 'cache')}):
                green = launcher.theme_logo('#537b3f')
                self.assertIsNotNone(green)
                first_time = green.stat().st_mtime_ns
                self.assertEqual(launcher.theme_logo('#537b3f'), green)
                self.assertEqual(green.stat().st_mtime_ns, first_time)
                red = launcher.theme_logo('#e63950')
                self.assertNotEqual(red, green)
                for image, expected in ((green, 'srgba(83,123,63,1)'),
                                        (red, 'srgba(230,57,80,1)')):
                    result = subprocess.check_output(['magick', str(image), '-format',
                        '%wx%h|%[pixel:p{256,150}]|%[pixel:p{0,0}]', 'info:'], text=True)
                    self.assertEqual(result, f'512x512|{expected}|srgba(0,0,0,0)')
                for family in ('lula', 'oraculo', 'veredas'):
                    for mode in ('light', 'dark'):
                        palette = ROOT / f'experiments/visual/straight-bar/appearance/themes/{family}-{mode}/colors.toml'
                        with palette.open('rb') as stream:
                            accent = tomllib.load(stream)['accent']
                        logo = launcher.theme_logo(accent)
                        rgb = tuple(int(accent[i:i + 2], 16) for i in (1, 3, 5))
                        pixel = subprocess.check_output(['magick', str(logo), '-format',
                                                         '%[pixel:p{256,150}]', 'info:'], text=True)
                        self.assertEqual(pixel, 'srgba(%d,%d,%d,1)' % rgb)
                source.write_bytes(source.read_bytes() + b'\n')
                self.assertNotEqual(launcher.theme_logo('#537b3f'), green)
                source.write_bytes(b'<svg/>')
                self.assertIsNone(launcher.theme_logo('#537b3f'))
                with mock.patch.object(launcher.shutil, 'which', return_value=None):
                    self.assertIsNone(launcher.theme_logo('#537b3f'))

    def test_redirected_output_has_no_image_or_character_logo(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            cfg = root / 'config'
            (cfg / 'fastfetch').mkdir(parents=True)
            shutil.copyfile(CONFIG, cfg / 'fastfetch/config.jsonc')
            env = {**os.environ, 'HOME': tmp, 'XDG_CONFIG_HOME': str(cfg),
                   'XDG_CACHE_HOME': str(root / 'cache'), 'TERM': 'foot'}
            env.pop('NO_COLOR', None)
            output = subprocess.check_output([str(LAUNCHER)], env=env)
            self.assertIn(b'CPU', output)
            self.assertNotIn(b'\x1bP', output)
            self.assertNotIn('⣠⠟⠋⠁'.encode(), output)
            self.assertFalse((root / 'cache/myarchlinux/fastfetch').exists())

    @unittest.skipUnless(Path('/usr/bin/fastfetch').is_file(), 'fastfetch is required')
    def test_foot_pty_emits_sixel_and_uses_generated_image(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            cfg = root / 'config'
            (cfg / 'fastfetch').mkdir(parents=True)
            (cfg / 'myarchlinux').mkdir()
            shutil.copyfile(CONFIG, cfg / 'fastfetch/config.jsonc')
            (cfg / 'myarchlinux/theme-colors.json').write_text(
                json.dumps({'colors': {'accent': '#537b3f'}}))
            env = {**os.environ, 'HOME': tmp, 'XDG_CONFIG_HOME': str(cfg),
                   'XDG_CACHE_HOME': str(root / 'cache'), 'TERM': 'foot'}
            env.pop('NO_COLOR', None)
            master, slave = pty.openpty()
            fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack('HHHH', 24, 120, 840, 408))
            process = subprocess.Popen([str(LAUNCHER)], stdin=slave, stdout=slave,
                                       stderr=slave, env=env)
            os.close(slave)
            output = b''
            deadline = time.monotonic() + 15
            try:
                while time.monotonic() < deadline:
                    if not select.select([master], [], [], .1)[0]:
                        if process.poll() is not None:
                            break
                        continue
                    try:
                        chunk = os.read(master, 65536)
                    except OSError:
                        break
                    if not chunk:
                        break
                    output += chunk
                self.assertEqual(process.wait(timeout=3), 0)
            finally:
                if process.poll() is None:
                    process.kill()
                    process.wait()
                os.close(master)
            self.assertIn(b'\x1bP', output)
            self.assertIn(b'CPU', output)
            self.assertEqual(len(list((root / 'cache/myarchlinux/fastfetch').glob('*.png'))), 1)


class FastfetchCallerOptionsTest(unittest.TestCase):
    def test_user_options_are_not_overridden(self):
        for option in ('--logo', '--logo-color-1', '--config', '-c', '--json', '--pipe', '--sixel'):
            with self.subTest(option=option):
                self.assertTrue(launcher.caller_controls_logo([option]))
        self.assertFalse(launcher.caller_controls_logo([]))
        self.assertFalse(launcher.caller_controls_logo(['--structure', 'os:cpu']))

    def test_no_color_in_a_foot_tty_omits_automatic_logo(self):
        with mock.patch.object(launcher.sys, 'argv', [str(LAUNCHER)]), \
                mock.patch.object(launcher.sys.stdout, 'isatty', return_value=True), \
                mock.patch.object(launcher, 'theme_logo') as image, \
                mock.patch.object(launcher.os, 'execv') as execute, \
                mock.patch.dict(os.environ, {'TERM': 'foot', 'NO_COLOR': '1'}):
            launcher.main()
            image.assert_not_called()
            args = execute.call_args.args[1]
            self.assertEqual(args[-2:], ['--logo', 'none'])

    def test_unavailable_image_falls_back_without_a_character_logo(self):
        with mock.patch.object(launcher.sys, 'argv', [str(LAUNCHER)]), \
                mock.patch.object(launcher.sys.stdout, 'isatty', return_value=True), \
                mock.patch.object(launcher, 'theme_accent', return_value=None), \
                mock.patch.object(launcher, 'theme_logo', return_value=None) as image, \
                mock.patch.object(launcher.shutil, 'get_terminal_size',
                                  return_value=os.terminal_size((120, 40))), \
                mock.patch.object(launcher.os, 'execv') as execute, \
                mock.patch.dict(os.environ, {'TERM': 'foot'}, clear=True):
            launcher.main()
            image.assert_called_once_with(launcher.DEFAULT_ACCENT)
            self.assertEqual(execute.call_args.args[1][-2:], ['--logo', 'none'])


if __name__ == '__main__':
    unittest.main()
