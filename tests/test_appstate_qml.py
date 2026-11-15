"""Run original pinned AppState with inert QML service stubs and no Wayland/DBus."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(os.environ.get('MINFLAIR_AUDIT_SOURCE', Path.home() / '.minflair'))
REV = 'd2d47d005932455ba5dadf82d7b7fec48c0d0ad6'
TEST = Path(__file__).parent / 'qml/tst_appstate.qml'
RUNNER = Path('/usr/lib/qt6/bin/qmltestrunner')

class OriginalAppStateTest(unittest.TestCase):
    def test_original_with_inert_imports(self):
        source = ROOT / 'config/quickshell/Core/Services/AppState.qml'
        if not source.is_file() or not RUNNER.is_file():
            self.skipTest('pinned source and Qt6 qmltestrunner required')
        sha = subprocess.check_output(['git', '-C', str(ROOT), 'rev-parse', 'HEAD'], text=True).strip()
        if sha != REV:
            self.skipTest('source revision is not the audited commit')
        clean = subprocess.run(['git', '-C', str(ROOT), 'diff', '--quiet', 'HEAD', '--', str(source.relative_to(ROOT))]).returncode == 0
        if not clean:
            self.skipTest('AppState source differs from pinned commit')
        with tempfile.TemporaryDirectory(prefix='myarch-qml-') as tmp:
            p = Path(tmp); modules = p/'imports'; home=p/'home'; home.mkdir()
            def module(rel, qmldir):
                d=modules/rel; d.mkdir(parents=True, exist_ok=True); (d/'qmldir').write_text(qmldir); return d
            q=module('Quickshell', 'module Quickshell\nDummy 1.0 Dummy.qml\n')
            (q/'Dummy.qml').write_text('import QtQuick\nQtObject {}\n')
            tray=module('Quickshell/Services/SystemTray', 'module Quickshell.Services.SystemTray\nsingleton SystemTray 1.0 SystemTray.qml\n')
            (tray/'SystemTray.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property var items: null }\n')
            core=module('qs/Core', 'module qs.Core\nsingleton Constants 1.0 Constants.qml\n')
            (core/'Constants.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property int islandBarHeight: 36; property int size4Xl: 40 }\n')
            svc=module('qs/Core/Services', 'module qs.Core.Services\nsingleton AppState 1.0 AppState.qml\nsingleton SettingsService 1.0 SettingsService.qml\n')
            shutil.copyfile(source, svc/'AppState.qml')
            (svc/'SettingsService.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property string barStyle: "convex" }\n')
            env={'HOME':str(home),'XDG_CONFIG_HOME':str(home/'config'),'XDG_CACHE_HOME':str(home/'cache'),
                 'XDG_RUNTIME_DIR':str(home),'QT_QPA_PLATFORM':'offscreen','QT_QUICK_BACKEND':'software',
                 'QML_IMPORT_PATH':str(modules),'PATH':'/usr/bin:/bin','DBUS_SESSION_BUS_ADDRESS':'unix:path=/nonexistent','LANG':'C'}
            run=subprocess.run([str(RUNNER),'-input',str(TEST),'-import',str(modules)],env=env,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=20)
            self.assertEqual(run.returncode,0,run.stdout)

if __name__ == '__main__': unittest.main()
