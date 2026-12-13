"""Exercise cursor trail on both screens in a private Labwc session."""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile
import time

parser = argparse.ArgumentParser()
parser.add_argument('--foot', required=True)
parser.add_argument('--labwc-root', required=True)
args = parser.parse_args()
with tempfile.TemporaryDirectory(prefix='foot-cursor-') as tmp:
    root = Path(tmp)
    runtime = root / 'run'
    runtime.mkdir(mode=0o700)
    env = {**os.environ, 'HOME': tmp, 'XDG_CONFIG_HOME': str(root / 'config'),
           'XDG_RUNTIME_DIR': str(runtime), 'LD_LIBRARY_PATH': str(Path(args.labwc_root) / 'usr/lib'),
           'WLR_BACKENDS': 'headless', 'WLR_HEADLESS_OUTPUTS': '1', 'WLR_RENDERER': 'gles2',
           'WLR_RENDER_DRM_DEVICE': '/dev/dri/renderD128', 'MYARCH_FOOT_CURSOR_MS': '800',
           'MYARCH_FOOT_TEXT_MS': '0', 'MYARCH_FOOT_SCROLL_MS': '0', 'MYARCH_FOOT_TRACE': '1'}
    compositor = subprocess.Popen([str(Path(args.labwc_root) / 'usr/bin/labwc')], env=env,
                                  stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        for _ in range(100):
            sockets = [p for p in runtime.glob('wayland-*') if p.is_socket()]
            if sockets:
                break
            time.sleep(.05)
        else:
            raise RuntimeError('No Wayland socket')
        env['WAYLAND_DISPLAY'] = sockets[0].name
        def capture(name):
            path = root / name
            subprocess.run(['grim', str(path)], env=env, check=True)
            return subprocess.check_output(['ffmpeg', '-loglevel', 'error', '-i', str(path),
                                            '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'])
        for alternate in (False, True):
            trigger = root / ('alt' if alternate else 'normal')
            mode = "printf '\\033[?1049h'; " if alternate else ''
            script = mode + f"printf '\\033[3;3H'; while [ ! -e '{trigger}' ]; do sleep .01; done; printf '\\033[3;40H'; sleep 3"
            log = root / 'foot.log'
            with log.open('w') as out:
                term = subprocess.Popen([args.foot, '-d', 'info', '-T', 'cursor test', '--window-size-chars',
                                         '70x15', '/bin/sh', '-c', script], env=env, stdout=subprocess.DEVNULL, stderr=out)
                try:
                    time.sleep(1.2)
                    subprocess.run(['wtype', '-k', 'Shift_L'], env=env, check=True)
                    time.sleep(.2)
                    trigger.touch()
                    time.sleep(.15)
                    middle = capture('middle.png')
                    time.sleep(1)
                    final = capture('final.png')
                    assert middle != final, 'No visible intermediate cursor frame: ' + log.read_text()
                    time.sleep(.3)
                    assert capture('stable.png') == final, 'Final cursor frame did not settle'
                    assert 'MYARCH_PROBE cursor frame' in log.read_text(), 'No cursor frames logged'
                    print(('alternate' if alternate else 'normal') + ' screen cursor frames visible and settled')
                finally:
                    term.terminate()
                    term.wait(timeout=3)
    finally:
        compositor.terminate()
        compositor.wait(timeout=3)
