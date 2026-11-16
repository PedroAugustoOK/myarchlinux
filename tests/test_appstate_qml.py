"""Run original pinned AppState with inert QML service stubs and no Wayland/DBus."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(os.environ.get('MINFLAIR_AUDIT_SOURCE', Path.home() / '.minflair'))
REV = 'd2d47d005932455ba5dadf82d7b7fec48c0d0ad6'
TEST = Path(__file__).parent / 'qml'
RUNNER = Path('/usr/lib/qt6/bin/qmltestrunner')

class OriginalAppStateTest(unittest.TestCase):
    def test_original_with_inert_imports(self):
        source = ROOT / 'config/quickshell/Core/Services/AppState.qml'
        loader_source = ROOT / 'config/quickshell/Core/Windows/WidgetLoader.qml'
        if not source.is_file() or not loader_source.is_file() or not RUNNER.is_file():
            self.skipTest('pinned source and Qt6 qmltestrunner required')
        sha = subprocess.check_output(['git', '-C', str(ROOT), 'rev-parse', 'HEAD'], text=True).strip()
        if sha != REV:
            self.skipTest('source revision is not the audited commit')
        clean = subprocess.run(['git', '-C', str(ROOT), 'diff', '--quiet', 'HEAD', '--', str(source.relative_to(ROOT)), str(loader_source.relative_to(ROOT))]).returncode == 0
        if not clean:
            self.skipTest('AppState source differs from pinned commit')
        with tempfile.TemporaryDirectory(prefix='myarch-qml-') as tmp:
            p = Path(tmp); modules = p/'imports'; home=p/'home'; home.mkdir()
            def module(rel, qmldir):
                d=modules/rel; d.mkdir(parents=True, exist_ok=True); (d/'qmldir').write_text(qmldir); return d
            q=module('Quickshell', 'module Quickshell\nDummy 1.0 Dummy.qml\n')
            (q/'Dummy.qml').write_text('import QtQuick\nQtObject {}\n')
            io=module('Quickshell/Io', 'module Quickshell.Io\nProcess 1.0 Process.qml\nSocketServer 1.0 SocketServer.qml\nSocket 1.0 Socket.qml\n')
            (io/'Process.qml').write_text('import QtQuick\nQtObject { property var command; property bool running: false; signal exited() }\n')
            (io/'SocketServer.qml').write_text('import QtQuick\nQtObject { property string path; property bool active: false; property Component handler }\n')
            (io/'Socket.qml').write_text('import QtQuick\nQtObject { property bool connected: false }\n')
            components=module('qs/Core/Components', 'module qs.Core.Components\nDummy 1.0 Dummy.qml\n')
            (components/'Dummy.qml').write_text('import QtQuick\nQtObject {}\n')
            windows=module('qs/Core/Windows', 'module qs.Core.Windows\nWidgetLoader 1.0 WidgetLoader.qml\n')
            shutil.copyfile(loader_source, windows/'WidgetLoader.qml')
            tray=module('Quickshell/Services/SystemTray', 'module Quickshell.Services.SystemTray\nsingleton SystemTray 1.0 SystemTray.qml\n')
            (tray/'SystemTray.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property var items: null }\n')
            core=module('qs/Core', 'module qs.Core\nsingleton Constants 1.0 Constants.qml\n')
            (core/'Constants.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property int islandBarHeight: 36; property int size4Xl: 40 }\n')
            svc=module('qs/Core/Services', 'module qs.Core.Services\nsingleton AppState 1.0 AppState.qml\nsingleton SettingsService 1.0 SettingsService.qml\nsingleton DisplayProfileService 1.0 DisplayProfileService.qml\n')
            shutil.copyfile(source, svc/'AppState.qml')
            (svc/'SettingsService.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property string barStyle: "convex"; readonly property bool barConvexMode: barStyle === "convex"; readonly property bool barIslandMode: barStyle === "island" }\n')
            (svc/'DisplayProfileService.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property bool gameModeActive: false }\n')
            env={'HOME':str(home),'XDG_CONFIG_HOME':str(home/'config'),'XDG_CACHE_HOME':str(home/'cache'),
                 'XDG_RUNTIME_DIR':str(home),'QT_QPA_PLATFORM':'offscreen','QT_QUICK_BACKEND':'software',
                 'QML_IMPORT_PATH':str(modules),'PATH':'/usr/bin:/bin','DBUS_SESSION_BUS_ADDRESS':'unix:path=/nonexistent','LANG':'C'}
            run=subprocess.run([str(RUNNER),'-input',str(TEST),'-import',str(modules)],env=env,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=20)
            print("\nQt Quick Test output:\n" + run.stdout, flush=True)
            self.assertEqual(run.returncode,0,run.stdout)
            self.assertRegex(run.stdout, r"Totals: [0-9]+ passed, 0 failed, 0 skipped", run.stdout)
            self.assertIn("OriginalAppState::test_convexSlotsAndFocus", run.stdout)
            self.assertIn("OriginalWidgetLoaderWithStubs::test_late_completion_after_reopen", run.stdout)

if __name__ == '__main__': unittest.main()
