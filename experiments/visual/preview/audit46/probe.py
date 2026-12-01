#!/usr/bin/env python3
"""Bounded offscreen capability probe; exit 2 when no RHI path is observed."""
import pathlib
import shutil
import subprocess
import tempfile

QML = '''import QtQuick
import QtTest
TestCase { name: "Probe"; when: windowShown; width: 80; height: 80; visible: true
 Rectangle { id: r; width: 80; height: 80; color: "red" }
 function test_frame() { console.log("API", r.GraphicsInfo.api); let im=grabImage(r); compare(im.width,80); verify(im.red(40,40)>0.9); }
}
'''


def main():
    runner = '/usr/lib/qt6/bin/qmltestrunner'
    if not pathlib.Path(runner).is_file() or any(not shutil.which(x) for x in ('unshare', 'bwrap')):
        print('Missing Qt Quick Test, unshare or bubblewrap')
        return 2
    observed = []
    with tempfile.TemporaryDirectory(prefix='stage46-') as tmp:
        pathlib.Path(tmp, 'tst_probe.qml').write_text(QML)
        for mode in ('software', 'rhi-opengl', 'rhi-opengl-surfaceless'):
            print('REQUEST', mode, flush=True)
            cmd = ['unshare', '--user', '--map-root-user', '--net', 'bwrap',
                   '--unshare-pid', '--unshare-ipc', '--unshare-uts',
                   '--ro-bind', '/usr', '/usr', '--symlink', 'usr/lib', '/lib',
                   '--symlink', 'usr/lib64', '/lib64', '--proc', '/proc', '--dev', '/dev',
                   '--tmpfs', '/tmp', '--dir', '/run', '--dir', '/home', '--dir', '/home/probe',
                   '--dir', '/home/probe/config', '--dir', '/home/probe/cache',
                   '--dir', '/home/probe/data', '--dir', '/run/private', '--chmod', '0700',
                   '/run/private', '--ro-bind', tmp, '/work', '--clearenv']
            env = {'HOME': '/home/probe', 'XDG_CONFIG_HOME': '/home/probe/config',
                   'XDG_CACHE_HOME': '/home/probe/cache', 'XDG_DATA_HOME': '/home/probe/data',
                   'XDG_RUNTIME_DIR': '/run/private', 'DBUS_SESSION_BUS_ADDRESS': 'unix:path=/run/private/no-session',
                   'DBUS_SYSTEM_BUS_ADDRESS': 'unix:path=/run/private/no-system', 'PATH': '/usr/bin',
                   'LANG': 'C', 'QT_QPA_PLATFORM': 'offscreen', 'QSG_INFO': '1', 'LIBGL_ALWAYS_SOFTWARE': '1'}
            if mode == 'software':
                env['QT_QUICK_BACKEND'] = 'software'
            else:
                env['QSG_RHI_BACKEND'] = 'opengl'
            if mode.endswith('surfaceless'):
                env['EGL_PLATFORM'] = 'surfaceless'
            for key, value in env.items():
                cmd.extend(['--setenv', key, value])
            try:
                result = subprocess.run(cmd + [runner, '-input', '/work'], stdout=subprocess.PIPE,
                                        stderr=subprocess.STDOUT, text=True, timeout=12)
            except subprocess.TimeoutExpired:
                print('Probe timed out')
                return 2
            print(result.stdout, 'exit=', result.returncode, flush=True)
            if result.returncode or 'Totals: 3 passed, 0 failed' not in result.stdout:
                return 2
            observed.append(result.stdout)
    if 'qml: API 1' not in observed[0]:
        print('Software reference not observed')
        return 2
    if any('qml: API 3' in output for output in observed[1:]):
        print('OpenGL observed; effect controls remain required')
        return 0
    print('No OpenGL API observed; effects not tested')
    return 2


if __name__ == '__main__':
    raise SystemExit(main())
