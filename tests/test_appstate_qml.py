"""Run original pinned AppState with inert QML service stubs and no Wayland/DBus."""
import os
import re
import hashlib
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

from qt_runner import RUNNER, run_qt_tests

LAB = Path(__file__).resolve().parents[1] / 'experiments/visual'
ROOT = Path(os.environ.get('MINFLAIR_AUDIT_SOURCE', Path.home() / '.minflair'))
REV = 'd2d47d005932455ba5dadf82d7b7fec48c0d0ad6'
TEST = Path(__file__).parent / 'qml'

class OriginalAppStateTest(unittest.TestCase):
    def test_reference_hashes(self):
        expected = {
            'WallpaperCardDelegate.qml': '96bcf177e686dfee5d33c543bf04e639c984389493dbcabe4e1e7ad528764f50',
            'WallpaperSelectorContent.qml': '58b3d9db4aff852ae3f145cb2382eb0c6e277a38fb54eef099760fbd42ccb9fe',
            'TrayMenu.qml': '8776c8730031836504b22c4faaec2ba568ee404de1b3f15de22f51ad5299ffc1',
            'TrayMenuItemDelegate.qml': 'dff26c248ba9a1dc3b37acebb41a488d16e5b4453768d3c84134030c7e31dfd2',
            'SystemUsageContent.qml': '0d80c203cbcbd151d1e30c2f25c0d2f49dc75f85ce98b86ba6198b45f60efe00',
            'SystemUsageCard.qml': '07bdaf45c5a21132e36778c7d682c544286c4d9055d021ed66e0cadeaafe6096',
            'SystemUsageMetric.qml': '630e953b293697aa94dccb18fd782153e06306ace0a2cca7a2edad8c62035e7d',
            'StorageCard.qml': '3d7072b1a2fe98c418038578ca82f454ec0270a5535cfd4b1ae80f33120045ed',
            'MemoryCard.qml': '4eab740e84ac9ee2418f2604ec7f129acd00cfcde715a1f028b1e8727896954e',
            'CpuCard.qml': 'fbc950ff49ff5a23f48777f7e7f4c868b273753626e4a46fffc4db4571bf29cc',
            'GpuCard.qml': '63091b8c9f536f94a65f8a0934907faa0ccdb67fe747791641ae60a3025c2d4a',

            'PowerMenuContent.qml': 'cfa78600596e516152230b926823b15fcfa02f28b8102871c12950b8d3fb04b1',
            'ScreenCaptureContent.qml': '0a82647a47f367019b0d954d5e4691fbb3b970d0125fe353bef95f2eb2e42279',
            'ActionMenu.qml': '3de8029fdc8efcb847e53ddf37559837d20fff3a25ae26b2e065f903d4fcac0c',
            'ClipboardContent.qml': 'c3222cd109c28c371c291222d70c98087d1a194b35f23a8c61b88dbcf0b0d284',
            'ClipboardItemDelegate.qml': 'e199da7f8844a99c44545f3206101e3b5db93946ecf836525fb885b2e5b75ad6',
            'LauncherContent.qml': '3c38eeb4b1d0df47da4971b1450c31ff9a5acc99023d14bc30225030d830e722',
            'LauncherItemDelegate.qml': 'c1c1e8766a4127c0fce30d46a81f6a0c4babb9c11ae3649c8eccefc63235a02d',
            'ThemedSearchBar.qml': '2e81b86d5020d02df8fb0a0bdf4ccb052b0ed501dca39109d4d9fadffdf81432',
            'NotificationCenter.qml': 'e70e833554133f4d737e37c26d7f182565ea06bdb35cb0998b7ba5be8a8e312e',
            'NotificationGroupDelegate.qml': '2436f10777591f7dfd5d93fbdbaffe2b746428061fe9630e8323b56465db448f',
            'NotificationItemDelegate.qml': '2f485494435215070ad4c7932d18d0722d5ed841186e7706d59d64ab9f338ec2',
            'TypewriterText.qml': 'd9752544a03cb1793b8bc35f5c44337632fd7e63a09625092c768a85003069fa',
            'ControlCenterContent.qml': '0beab67beb37a27c85b0e34d169f53eaf5224c2413652a6fb5a86a02b72a629a',
            'QuickSettings.qml': '9c7a508d39089c1a9c0ea0dc3c4b279f91809918c6499c86785e9800346751e8',
            'QuickSettingsTile.qml': 'd19b00307dd2cfd39c8004f720f353f4612e18ebc55b02f844eb0ac8d532546c',
            'MiniMusicWidget.qml': 'a90b4db3cf89430cb15d7b07def0fdbf5ec821b32f80187b4ae5daf0aee5c1c4',
            'MusicCavaBars.qml': '3b46f8aeb968a492f596f040946fe9388d678d9b514113e904ebd8d3063962f5',
            'IslandCenterPill.qml': '2b7199c34ef1105d8096aacc5564bddb1e2701607fdf9077d68977e3b80c4173',
            'BaseNotifLayer.qml': 'f48cb6f3a2cc08bcaac04afa07ad7d52e6d677b77db8cbb4db2167d521ebcc5f',
            'NotificationDelegateContent.qml': '313aacd222b147920a6212421eb39eb2eec60a86a82ab545f75d115d0d9daa18',
            'NotificationIcon.qml': 'a088c42222261e177a1a72f7fe89691b96ef4bcafa41f5548f72b5676c87cbee',
            'CalendarWidget.qml': '75234a58ac1c5602adc9380e5c00e281a6fd8f233ae61bc6e854e8399fc9b5e2',
            'DashboardContent.qml': '829eaf3f5479175761283fabd4b0e6c92ab67d798e3f8559676c4fdc2e72a651',
            'ConvexShape.qml': '30cf8ce1ea3307b9ee76cdfdf1374387443d4944bbb2365e566899941ebe4e50',
            'IslandBackground.qml': 'ded348a4cacbb2de8e4fbcd8fb1753e0f482c03117bc09bad9437056fae13cad',
            'Workspaces.qml': '0ea6b10a8d57f4f0f9e08da855f28e153daa6d3810718e272ab3743cc5a0eeec',
            'MiniCavaBars.qml': '188972dcc499ef472bb87cda8416be9d4f430f8d2de2cb2b474d34c5e7fb437e',
            'AnimatedMinflair.qml': '7fae7aaa7a6cba2b656f88f3f281aee3394f90da25720d660cc1feecf495b18a',
            'IslandRightPill.qml': '53b7b09ca90a711bbda446c9944f3996c07132436509bd7b16c0aa6194e4f789',
            'IslandClock.qml': 'eb8f548286c3666407fd12ea39e110b0e2b88b0837f9e6fc938d348f4bf40149',
            'IslandLeftPill.qml': '44f1288c49ee297b4f98cb0d06c0623ae2d0eef38a8656859ba486414c3e77a1',
            'ThemedShadow.qml': 'c9d1c3f067eff13b746bd2c270d48d838d426b3c3734aa523dc410deb7210906',
        }
        for filename, sha in expected.items():
            with self.subTest(filename=filename):
                self.assertEqual(hashlib.sha256((LAB/'original'/filename).read_bytes()).hexdigest(), sha)

    def test_original_with_inert_imports(self):
        source = ROOT / 'config/quickshell/Core/Services/AppState.qml'
        loader_source = ROOT / 'config/quickshell/Core/Windows/WidgetLoader.qml'
        shape_source = ROOT / 'config/quickshell/Modules/Bar/Styles/Convex/ConvexShape.qml'
        if not source.is_file() or not loader_source.is_file() or not shape_source.is_file() or not RUNNER.is_file():
            self.skipTest('pinned source and Qt6 qmltestrunner required')
        sha = subprocess.check_output(['git', '-C', str(ROOT), 'rev-parse', 'HEAD'], text=True).strip()
        if sha != REV:
            self.skipTest('source revision is not the audited commit')
        clean = subprocess.run(['git', '-C', str(ROOT), 'diff', '--quiet', 'HEAD', '--', str(source.relative_to(ROOT)), str(loader_source.relative_to(ROOT)), str(shape_source.relative_to(ROOT))]).returncode == 0
        if not clean:
            self.skipTest('audited QML source differs from pinned commit')
        with tempfile.TemporaryDirectory(prefix='myarch-qml-') as tmp:
            p = Path(tmp); modules = p/'imports'; home=p/'home'; home.mkdir()
            def module(rel, qmldir):
                d=modules/rel; d.mkdir(parents=True, exist_ok=True); (d/'qmldir').write_text(qmldir); return d
            q=module('Quickshell', 'module Quickshell\nDummy 1.0 Dummy.qml\nsingleton Quickshell 1.0 Quickshell.qml\n')
            (q/'Dummy.qml').write_text('import QtQuick\nQtObject {}\n')
            (q/'Quickshell.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { readonly property string shellDir: Qt.resolvedUrl(".") }\n')
            assets = q/'assets'
            assets.mkdir()
            for icon in ('shuffle', 'previous', 'next', 'loop', 'loop-once'):
                (assets/f'player-{icon}.svg').write_text(
                    '<svg xmlns="http://www.w3.org/2000/svg" width="1" height="1"/>'
                )
            io=module('Quickshell/Io', 'module Quickshell.Io\nProcess 1.0 Process.qml\nSocketServer 1.0 SocketServer.qml\nSocket 1.0 Socket.qml\n')
            (io/'Process.qml').write_text('import QtQuick\nQtObject { property var command; property bool running: false; signal exited() }\n')
            (io/'SocketServer.qml').write_text('import QtQuick\nQtObject { property string path; property bool active: false; property Component handler }\n')
            (io/'Socket.qml').write_text('import QtQuick\nQtObject { property bool connected: false }\n')
            components=module('qs/Core/Components', 'module qs.Core.Components\nDummy 1.0 Dummy.qml\nThemedShadow 1.0 ThemedShadow.qml\nAnimatedMinflair 1.0 AnimatedMinflair.qml\nThemedText 1.0 ThemedText.qml\nSvgIcon 1.0 SvgIcon.qml\n')
            with (components/'qmldir').open('a') as qmldir:
                qmldir.write('TypewriterText 1.0 TypewriterText.qml\nDivider 1.0 Divider.qml\nCard 1.0 Card.qml\n')
                qmldir.write('InfoRow 1.0 InfoRow.qml\nThemedButton 1.0 ThemedButton.qml\n'
                             'SvgIconButton 1.0 SvgIconButton.qml\nThemedSearchBar 1.0 ThemedSearchBar.qml\n')
            for component in ('ThemedSearchBar.qml', 'TypewriterText.qml'):
                shutil.copyfile(LAB/'original'/component, components/component)
            for name, destination in (
                ('Core/Components/Divider.qml', components/'Divider.qml'),
                ('Core/Components/Card.qml', components/'Card.qml'),
                ('Core/Components/InfoRow.qml', components/'InfoRow.qml'),
                ('Core/Components/ThemedButton.qml', components/'ThemedButton.qml'),
                ('Modules/Dashboard/QuoteWidget.qml', modules/'DashboardReference/QuoteWidget.qml'),
                ('Modules/Dashboard/GithubWidget.qml', modules/'DashboardReference/GithubWidget.qml'),
                ('Modules/Dashboard/UpdatesCard.qml', modules/'DashboardReference/UpdatesCard.qml'),
                ('Modules/Dashboard/GithubContributionsWidget.qml',
                 modules/'DashboardReference/GithubContributionsWidget.qml'),
                ('Modules/Bar/Styles/Island/IslandBar.qml', modules/'VisualOriginal/IslandBar.qml'),
                ('Modules/Music/Components/MusicProgressBar.qml', modules/'VisualOriginal/MusicProgressBar.qml'),
            ):
                destination.parent.mkdir(parents=True, exist_ok=True)
                destination.write_bytes(subprocess.check_output([
                    'git', '-C', str(ROOT), 'show', f'{REV}:config/quickshell/{name}',
                ]))
            (modules/'DashboardReference/qmldir').write_text(
                'module DashboardReference\nQuoteWidget 1.0 QuoteWidget.qml\n'
                'GithubContributionsWidget 1.0 GithubContributionsWidget.qml\nGithubWidget 1.0 GithubWidget.qml\n'
                'UpdatesCard 1.0 UpdatesCard.qml\nDashboardContent 1.0 DashboardContent.qml\n'
            )
            shutil.copyfile(LAB/'original/DashboardContent.qml', modules/'DashboardReference/DashboardContent.qml')
            shutil.copyfile(LAB/'original/ThemedShadow.qml', components/'ThemedShadow.qml')
            (components/'ThemedText.qml').write_text('import QtQuick\nimport qs.Core\nimport qs.Core.Services\nText { property int customSize: 12; font.family: Constants.fontFamily; font.pixelSize: Math.round(customSize * SettingsService.fontScale); color: Theme.fg }\n')
            (components/'AnimatedMinflair.qml').write_text('import QtQuick\nRectangle { property real iconSize: 20; property bool animationsEnabled: false; property bool enableIntroAnim: false; property bool enableIntervalAnim: false; width: iconSize; height: iconSize; color: "red" }\n')
            (components/'SvgIcon.qml').write_text(
                'import QtQuick\nItem { property string icon; property color iconColor; property color color; '
                'property bool flat; property real iconSize: 16; property int status: Image.Null; '
                'implicitWidth: iconSize; implicitHeight: iconSize }\n'
            )
            (components/'SvgIconButton.qml').write_text(
                'import QtQuick\nItem { property bool isActive; property bool disabled; '
                'property string icon; property color iconColor; property real iconSize; property bool flat; '
                'property string textIcon; property real textIconSize; property bool useCustomWidth; '
                'signal clicked(); implicitWidth: textIcon === "Clear All" ? 64 : 58; implicitHeight: 26 }\n'
            )
            bars=module('qs/Modules/Bar/Components', 'module qs.Modules.Bar.Components\nWorkspaces 1.0 Workspaces.qml\nRecordingIndicator 1.0 RecordingIndicator.qml\nSyntheticMedia 1.0 SyntheticMedia.qml\nSyntheticBars 1.0 SyntheticBars.qml\nSyntheticTray 1.0 SyntheticTray.qml\nSystemTrayGroup 1.0 SystemTrayGroup.qml\nMiniCavaBars 1.0 MiniCavaBars.qml\n')
            bar_module = module('qs/Modules/Bar', 'module qs.Modules.Bar\nDummy 1.0 Dummy.qml\n')
            (bar_module/'Dummy.qml').write_text('import QtQuick\nQtObject {}\n')
            (bars/'Workspaces.qml').write_text('import QtQuick\nItem { property int activeWorkspace: 1; property var occupiedWorkspaces: []; property int workspaceCount: 5; property bool animationsEnabled: false; signal selected(int workspace); property bool compact; property color bgColor; property int containerPadding; property int dotSpacing; implicitWidth: 30; implicitHeight: 10 }\n')
            (bars/'RecordingIndicator.qml').write_text('import QtQuick\nItem { property int customHeight: 0; visible: false; implicitWidth: 0; implicitHeight: 0 }\n')
            for component in ('SyntheticMedia.qml', 'SyntheticBars.qml', 'SyntheticTray.qml'):
                shutil.copyfile(LAB/'preview/imports/qs/Modules/Bar/Components'/component, bars/component)
            (bars/'SystemTrayGroup.qml').write_text('import QtQuick\nimport qs.Core.Services\nSyntheticTray { available: SettingsService.syntheticTrayAvailable }\n')
            (bars/'MiniCavaBars.qml').write_text('import QtQuick\nItem {}\n')
            notifications = module(
                'qs/Modules/Notifications',
                'module qs.Modules.Notifications\nNotificationDelegateContent 1.0 NotificationDelegateContent.qml\n',
            )
            (notifications/'NotificationDelegateContent.qml').write_text(
                'import QtQuick\nItem { objectName: "fixtureNotificationBody"; property var notifData; '
                'property bool isConvex; implicitHeight: 24 }\n'
            )
            history = module(
                'qs/Modules/NotificationCenter/Components',
                'module qs.Modules.NotificationCenter.Components\n'
                'NotificationGroupDelegate 1.0 NotificationGroupDelegate.qml\n',
            )
            (history/'NotificationGroupDelegate.qml').write_text(
                'import QtQuick\nItem { property bool expanded; property var currentTime; '
                'property var groupData; property var notificationService; height: 26; '
                'signal clearGroupRequested(); signal toggleRequested() }\n'
            )
            group_components = module(
                'qs/Modules/Notifications/Components',
                'module qs.Modules.Notifications.Components\n'
                'NotificationIcon 1.0 NotificationIcon.qml\nNotificationItemDelegate 1.0 NotificationItemDelegate.qml\n',
            )
            (group_components/'NotificationIcon.qml').write_text(
                'import QtQuick\nItem { property color bgColor; property var notifData }\n'
            )
            (group_components/'NotificationItemDelegate.qml').write_text(
                'import QtQuick\nItem { property bool flat; property var currentTime; property int itemIndex; '
                'property var notifData; property var notificationService; height: 38 }\n'
            )
            group_utils = module('qs/Core/Utils', 'module qs.Core.Utils\n'
                                 'singleton NotificationUtils 1.0 NotificationUtils.qml\n'
                                 'singleton TimeUtils 1.0 TimeUtils.qml\n')
            (group_utils/'NotificationUtils.qml').write_text(
                'pragma Singleton\nimport QtQuick\nQtObject { function parse(data) { '
                'return { title: data?.summary ?? "", message: data?.body ?? "" } } }\n'
            )
            (group_utils/'TimeUtils.qml').write_text(
                'pragma Singleton\nimport QtQuick\nQtObject { function timeAgo(timestamp, now) { return "Just now" } }\n'
            )
            music = module(
                'qs/Modules/Music/Components',
                'module qs.Modules.Music.Components\nMusicProgressBar 1.0 MusicProgressBar.qml\n'
                'MusicPlayerControls 1.0 MusicPlayerControls.qml\nMusicCavaBars 1.0 MusicCavaBars.qml\n'
                'SvgIconButton 1.0 SvgIconButton.qml\nThemedText 1.0 ThemedText.qml\n',
            )
            (music/'MusicProgressBar.qml').write_text('import QtQuick\nItem { implicitHeight: 28 }\n')
            shutil.copyfile(components/'ThemedText.qml', music/'ThemedText.qml')
            # Keep the real button local to Music so other fixtures keep their stand-in.
            for name in ('Modules/Music/Components/MusicPlayerControls.qml',
                         'Core/Components/SvgIconButton.qml'):
                component = Path(name).name
                content = subprocess.check_output([
                    'git', '-C', str(ROOT), 'show', f'{REV}:config/quickshell/{name}',
                ], text=True)
                if component == 'MusicPlayerControls.qml':
                    content = content.replace('import qs.Core.Components\n',
                                              'import qs.Core.Components\nimport "." as MusicFixture\n')
                    content = content.replace('SvgIconButton {', 'MusicFixture.SvgIconButton {')
                (music/component).write_text(content)
            (music/'MusicCavaBars.qml').write_text(
                'import QtQuick\nItem { property var cavaData: []; implicitHeight: 18 }\n'
            )
            for name in ('original', 'adapted'):
                lab = module('Visual' + name.title(), 'module Visual' + name.title() + '\nConvexShape 1.0 ConvexShape.qml\nCalendarWidget 1.0 CalendarWidget.qml\nIslandBackground 1.0 IslandBackground.qml\nIslandLeftPill 1.0 IslandLeftPill.qml\nIslandClock 1.0 IslandClock.qml\nClockText 1.0 ClockText.qml\nIslandRightPill 1.0 IslandRightPill.qml\nIslandMediaArt 1.0 IslandMediaArt.qml\nAnimatedMinflair 1.0 AnimatedMinflair.qml\n')
                for component in ('ConvexShape.qml', 'CalendarWidget.qml', 'IslandBackground.qml', 'IslandLeftPill.qml', 'IslandClock.qml', 'IslandRightPill.qml', 'AnimatedMinflair.qml'):
                    shutil.copyfile(LAB/name/component, lab/component)
                (lab/'IslandMediaArt.qml').write_text('import QtQuick\nimport qs.Core.Services\nimport qs.Modules.Bar.Components\nSyntheticMedia { showMedia: SettingsService.islandRightMode === \"music\"; playing: MprisService.isPlaying }\n')
                center = 'IslandCenterPill' if name == 'original' else 'IslandCenterPartial'
                with (lab/'qmldir').open('a') as qmldir:
                    qmldir.write(f'{center} 1.0 {center}.qml\n')
                    overlay = 'BaseNotifLayer' if name == 'original' else 'TransientOverlay'
                    qmldir.write(f'{overlay} 1.0 {overlay}.qml\n')
                shutil.copyfile(LAB/name/f'{center}.qml', lab/f'{center}.qml')
                shutil.copyfile(LAB/name/f'{overlay}.qml', lab/f'{overlay}.qml')
                if name == 'original':
                    with (lab/'qmldir').open('a') as qmldir:
                        qmldir.write('IslandBar 1.0 IslandBar.qml\nMusicCavaBars 1.0 MusicCavaBars.qml\n'
                                     'MusicProgressBar 1.0 MusicProgressBar.qml\n'
                                     'MiniMusicWidget 1.0 MiniMusicWidget.qml\n'
                                     'LauncherItemDelegate 1.0 LauncherItemDelegate.qml\n'
                                     'ClipboardItemDelegate 1.0 ClipboardItemDelegate.qml\n'
                                     'NotificationCenter 1.0 NotificationCenter.qml\n'
                                     'NotificationGroupDelegate 1.0 NotificationGroupDelegate.qml\n'
                                     'TrayMenuItemDelegate 1.0 TrayMenuItemDelegate.qml\n'
                                     'WallpaperCardDelegate 1.0 WallpaperCardDelegate.qml\n'
                                     'SystemUsageCard 1.0 SystemUsageCard.qml\n'
                                     'SystemUsageMetric 1.0 SystemUsageMetric.qml\n')
                    for component in ('ClipboardItemDelegate.qml', 'LauncherItemDelegate.qml',
                                      'MiniMusicWidget.qml', 'MusicCavaBars.qml', 'NotificationCenter.qml', 'NotificationGroupDelegate.qml',
                                      'SystemUsageCard.qml', 'SystemUsageMetric.qml',
                                      'TrayMenuItemDelegate.qml', 'WallpaperCardDelegate.qml'):
                        shutil.copyfile(LAB/name/component, lab/component)
                    (lab/'IslandComponents.qml').write_text(
                        """import QtQuick
QtObject {
    required property QtObject islandBar
    property var notificationService
    property Component content: Component { Item { property var widget: null } }
    function getComponent(panel) { return panel === "" ? null : content }
    function getTargetWidth(panel, item, fallback) { return 320 }
    function getTargetHeight(panel, item) { return 182 }
    function getTargetRadius(panel) { return 32 }
    function getTargetPadding(panel) { return 16 }
    function getContentWidth(panel, item) { return 288 }
    function getContentHeight(panel, item) { return 150 }
}
"""
                    )
                    (lab/'IslandNotifLayer.qml').write_text(
                        'import QtQuick\nItem { property var notificationService; '
                        'property bool isHostPanel; property real openProgress; '
                        'property real notifProgress; property bool hasActiveNotifications: false; '
                        'property bool isRemovingNotif: false; property real notifW: 380; '
                        'property real notifH: 36 }\n'
                    )
                if name == 'adapted':
                    shutil.copyfile(LAB/name/'NotificationBody.qml', lab/'NotificationBody.qml')
                    shutil.copyfile(LAB/name/'ClockText.qml',lab/'ClockText.qml')
                    shutil.copyfile(LAB/name/'CalendarText.qml',lab/'CalendarText.qml')
            (components/'Dummy.qml').write_text('import QtQuick\nQtObject {}\n')
            visual=module('qs/VisualFixture', 'module qs.VisualFixture\nConvexShape 1.0 ConvexShape.qml\n')
            shutil.copyfile(shape_source, visual/'ConvexShape.qml')
            windows=module('qs/Core/Windows', 'module qs.Core.Windows\nWidgetLoader 1.0 WidgetLoader.qml\n')
            shutil.copyfile(loader_source, windows/'WidgetLoader.qml')
            tray=module('Quickshell/Services/SystemTray', 'module Quickshell.Services.SystemTray\nsingleton SystemTray 1.0 SystemTray.qml\n')
            (tray/'SystemTray.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property var items: null }\n')
            mpris = module('Quickshell/Services/Mpris', 'module Quickshell.Services.Mpris\nDummy 1.0 Dummy.qml\n')
            (mpris/'Dummy.qml').write_text('import QtQuick\nQtObject {}\n')
            notification_import = module(
                'Quickshell/Services/Notifications',
                'module Quickshell.Services.Notifications\nDummy 1.0 Dummy.qml\n',
            )
            shutil.copyfile(mpris/'Dummy.qml', notification_import/'Dummy.qml')
            core=module('qs/Core', 'module qs.Core\nsingleton Constants 1.0 Constants.qml\nsingleton Theme 1.0 Theme.qml\n')
            (core/'Constants.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property real durationFactor: 1; property int animUltraSlow: 400; property int size3Xl: 32; property string fontFamily: "Geist"; property int sizeXl: 20; property int sizeMd: 14; property int sizeSm: 12; property int size3Xs: 2; property int animFast: 150; property int size2Xs: 4; property int size2Xl: 24; property int islandBarHeight: 36; property int size4Xl: 40; property int size5Xl: 48; property int sizeLg: 16; property int sizeXs: 8; property int animNormal: 250; property int animExpressive: 500; property int animSlow: 350; property int animUltraFast: 100 }\n')
            (core/'Theme.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property color fg: "#d1d1d1"; property color muted: Qt.rgba(fg.r,fg.g,fg.b,0.4); property color accent: "#a77ef5"; property color accentComplementary: "#f57eb6"; property color bgAccent: Qt.rgba(accent.r,accent.g,accent.b,0.1); property color bgSecondary: Qt.rgba(fg.r*0.3+accent.r*0.7,fg.g*0.3+accent.g*0.7,fg.b*0.3+accent.b*0.7,0.06); property color bgTertiary: "#17141d"; property color bg: "black"; property color black: "black"; property color white: "white"; property color shadow: "black"; property color border: "#444444"; property bool isDark: true }\n')
            svc=module('qs/Core/Services', 'module qs.Core.Services\nsingleton AppState 1.0 AppState.qml\nsingleton SettingsService 1.0 SettingsService.qml\nsingleton DisplayProfileService 1.0 DisplayProfileService.qml\nsingleton HyprlandService 1.0 HyprlandService.qml\nsingleton SystemInfoService 1.0 SystemInfoService.qml\nsingleton RecorderService 1.0 RecorderService.qml\nsingleton MprisService 1.0 MprisService.qml\nsingleton OsdService 1.0 OsdService.qml\n')
            with (svc/'qmldir').open('a') as qmldir:
                qmldir.write('singleton WallpaperManager 1.0 WallpaperManager.qml\n'
                             'singleton CavaService 1.0 CavaService.qml\n')
            (svc/'WallpaperManager.qml').write_text(
                'pragma Singleton\nimport QtQuick\nQtObject { readonly property string currentWallpaper: ""; '
                'readonly property string currentWallpaperPath: "" }\n'
            )
            (svc/'CavaService.qml').write_text(
                'pragma Singleton\nimport QtQuick\nQtObject { readonly property var cavaData: [] }\n'
            )
            shutil.copyfile(source, svc/'AppState.qml')
            (svc/'SettingsService.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property string islandRightMode: "control"; property bool islandSinglePill: false; property bool islandShowTray: false; property bool syntheticTrayAvailable: false; property bool clock24h: true; property bool clockSeconds: false; property bool clockShowDate: false; property real fontScale: 1; property string musicPlayer: "fixture-player"; property bool islandShowWorkspaces: false; property string barStyle: "convex"; readonly property bool barConvexMode: barStyle === "convex"; readonly property bool barIslandMode: barStyle === "island" }\n')
            (svc/'DisplayProfileService.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property bool gameModeActive: false }\n')
            (svc/'HyprlandService.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property bool enableAnimations: false; property bool hyprShadow: false; property int hyprShadowRange: 8; property real hyprShadowRenderPower: 0 }\n')
            (svc/'SystemInfoService.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property date currentTime: new Date(2026, 10, 16, 12, 34, 56); property string powerProfile: "balanced" }\n')
            (svc/'RecorderService.qml').write_text('pragma Singleton\nimport QtQuick\nQtObject { property bool running: false }\n')
            (svc/'MprisService.qml').write_text(
                """pragma Singleton
import QtQuick
QtObject {
    property var activePlayer: null
    property bool isPlaying: false
    readonly property string activePlayerName: "Synthetic Player"
    function launchPlayer() {}
    function killConfiguredPlayer() {}
    function toggleShuffle() {}
    function cycleLoop() {}
    function getDisplayName(name) { return name }
    function formatTime(seconds) {
        if (isNaN(seconds) || seconds < 0)
            return "0:00"
        const minutes = Math.floor(seconds / 60)
        const remainder = Math.floor(seconds % 60)
        return minutes + ":" + (remainder < 10 ? "0" : "") + remainder
    }
}
"""
            )
            (svc/'OsdService.qml').write_text(
                'pragma Singleton\nimport QtQuick\nQtObject { property bool isOpen: false; '
                'property bool showProgress: true; property bool isMuted: false; '
                'property string icon; property string title; property string valueText; '
                'property real level: 0 }\n'
            )
            with (svc/'qmldir').open('a') as qmldir:
                qmldir.write('singleton QuoteService 1.0 QuoteService.qml\n')
                qmldir.write('singleton GithubService 1.0 GithubService.qml\n')
                qmldir.write('singleton UpdateService 1.0 UpdateService.qml\n')
            (svc/'QuoteService.qml').write_text(
                'pragma Singleton\nimport QtQuick\nQtObject { '
                'property var currentQuote: ({ text: "", author: "A fictional maker" }); '
                'property var nextQuote: null; '
                'function generateRandomQuote() { if (nextQuote !== null) currentQuote = nextQuote } }\n'
            )
            (svc/'GithubService.qml').write_text(
                """pragma Singleton
import QtQuick
QtObject {
    property string username: "example-dev"
    property string fullName: "Alex Example"
    property string bio: ""
    property url avatarUrl: ""
    property bool isFetching: false
    property bool hasToken: true
    property int totalCommits: 1284
    property int totalStars: 342
    property int publicRepos: 28
    property int privateRepos: 0
    property int totalForks: 76
    property string topRepoName: "example-project"
    property string topRepoDesc: ""
    property string topRepoLang: ""
    property int topRepoStars: 0
    property int topRepoForks: 0
    property var contributionData: []
}
"""
            )
            (svc/'UpdateService.qml').write_text(
                'pragma Singleton\nimport QtQuick\nQtObject { '
                'property string pacmanUpdatesCount: "5"; property string aurUpdatesCount: "2"; '
                'property bool isCheckingUpdates: false; property bool isSystemUpdating: false; '
                'function checkUpdates() {} }\n'
            )
            env={'HOME':str(home),'XDG_CONFIG_HOME':str(home/'config'),'XDG_CACHE_HOME':str(home/'cache'),
                 'XDG_RUNTIME_DIR':str(home),'QT_QPA_PLATFORM':'offscreen','QT_QUICK_BACKEND':'software',
                 'QML_IMPORT_PATH':str(modules),'PATH':'/usr/bin:/bin','DBUS_SESSION_BUS_ADDRESS':'unix:path=/nonexistent','LANG':'C'}
            if os.environ.get('MYARCH_QT_BACKEND') == 'default':
                del env['QT_QUICK_BACKEND']
                env['QSG_INFO'] = '1'
            run = run_qt_tests(
                [str(RUNNER), '-input', str(TEST), '-import', str(modules)],
                env=env, timeout=55, heading="Differential Qt Quick Test output",
            )
            self.assertEqual(run.returncode,0,run.stdout)
            self.assertRegex(run.stdout, r"Totals: [0-9]+ passed, 0 failed, [0-9]+ skipped", run.stdout)
            skipped = re.findall(r"SKIP\s+: qmltestrunner::([^ (]+)", run.stdout)
            self.assertTrue(all(name == "VisualDifferential::test_island_shadow_raster" for name in skipped), skipped)
            for name in ('test_interpolation', 'test_workspace_width', 'test_click_request', 'test_animation_endpoints'):
                self.assertIn('PASS   : qmltestrunner::IslandPillDifferential::' + name, run.stdout)
            self.assertIn('PASS   : qmltestrunner::LogoDifferential::test_static_vector', run.stdout)
            self.assertIn('PASS   : qmltestrunner::LogoDifferential::test_intro_trajectory', run.stdout)
            self.assertIn('PASS   : qmltestrunner::LogoDifferential::test_periodic_trajectory', run.stdout)
            self.assertIn('PASS   : qmltestrunner::IslandRightDifferential::test_states_and_geometry', run.stdout)
            self.assertIn('PASS   : qmltestrunner::IslandClockDifferential::test_clock_variations', run.stdout)
            self.assertIn('PASS   : qmltestrunner::IslandCenterDifferential::test_motion', run.stdout)
            self.assertIn('PASS   : qmltestrunner::IslandCenterDifferential::test_progress_osd_capsule_trajectories', run.stdout)
            for name in ('test_horizontal_drag', 'test_hover_timing', 'test_replacement', 'test_upward_drag'):
                self.assertIn('PASS   : qmltestrunner::NotificationMotionDifferential::' + name, run.stdout)
            self.assertIn('PASS   : qmltestrunner::ClipboardRowDifferential::test_removal_motion', run.stdout)
            self.assertIn('PASS   : qmltestrunner::WallpaperCardDifferential::test_title_and_border', run.stdout)
            self.assertIn('PASS   : qmltestrunner::CalendarDifferential::test_pointer_roles', run.stdout)
            for width in (1008, 240):
                self.assertIn(f'PASS   : qmltestrunner::WallpaperSearchDifferential::test_field({width})', run.stdout)
            for width in (640, 260):
                for case in ('LauncherSearchDifferential::test_text_and_focus',
                             'LauncherResultDifferential::test_roles_and_bounds',
                             'ClipboardRowDifferential::test_roles_and_copy'):
                    self.assertIn(f'PASS   : qmltestrunner::{case}({width})', run.stdout)
            for case in ('enabled-wide', 'disabled-wide', 'enabled-compact', 'disabled-compact'):
                self.assertIn(f'PASS   : qmltestrunner::TrayRowDifferential::test_label_and_activation({case})',
                              run.stdout)
            for name in ('test_clear_all_motion', 'test_empty_fade',
                         'test_group_chevron_motion', 'test_group_child_clipping'):
                self.assertIn('PASS   : qmltestrunner::NotificationHistoryDifferential::' + name, run.stdout)
            for case in ('collapse-during-expansion', 'expand-during-collapse'):
                self.assertIn(f'PASS   : qmltestrunner::NotificationHistoryDifferential::test_group_child_reversal({case})',
                              run.stdout)
            for width in (400, 260):
                self.assertIn(f'PASS   : qmltestrunner::NotificationHistoryDifferential::test_text_roles({width})',
                              run.stdout)
            for name in ('test_replacement_motion', 'test_typography'):
                self.assertIn('PASS   : qmltestrunner::DashboardQuoteDifferential::' + name, run.stdout)
            self.assertIn('PASS   : qmltestrunner::IslandHostDifferential::test_rapid_handoff', run.stdout)
            for name in ('test_edge_fades', 'test_heading_and_username', 'test_palette',
                         'test_refresh_position', 'test_wheel_offsets'):
                self.assertIn('PASS   : qmltestrunner::DashboardContributionsDifferential::' + name, run.stdout)
            self.assertIn('PASS   : qmltestrunner::DashboardProfileDifferential::test_featured_repository', run.stdout)
            for name in ('test_header_roles', 'test_statistics', 'test_loading_ring_motion'):
                self.assertIn('PASS   : qmltestrunner::DashboardProfileDifferential::' + name, run.stdout)
            self.assertIn('PASS   : qmltestrunner::DashboardUpdatesDifferential::test_status_roles', run.stdout)
            self.assertIn('PASS   : qmltestrunner::DashboardUpdatesDifferential::test_reload_motion', run.stdout)
            for name in ('test_layout', 'test_surface_samples'):
                self.assertIn('PASS   : qmltestrunner::DashboardCompositionDifferential::' + name, run.stdout)
            self.assertIn('PASS   : qmltestrunner::MusicVisualizerDifferential::test_motion', run.stdout)
            for name in ('test_player_badge_roles', 'test_text_roles', 'test_title_motion',
                         'test_transport_appearance'):
                self.assertIn('PASS   : qmltestrunner::MusicMetadataDifferential::' + name, run.stdout)
            for name in ('test_hover_press_and_compact_seek', 'test_hover_track_motion',
                         'test_playback_and_missing_media', 'test_pointer_mapping_and_keyboard'):
                self.assertIn('PASS   : qmltestrunner::MusicProgressDifferential::' + name, run.stdout)
            self.assertIn('PASS   : qmltestrunner::UsageRingDifferential::test_motion', run.stdout)
            self.assertIn('PASS   : qmltestrunner::UsageMetricDifferential::test_metric_text', run.stdout)
            self.assertNotIn('TypeError:', run.stdout)
            self.assertNotIn('ReferenceError:', run.stdout)
            self.assertIn("VisualDifferential::test_island_shadow_raster", run.stdout)
            self.assertIn("PASS   : qmltestrunner::VisualDifferential::test_transparent_composition", run.stdout)
            self.assertIn("PASS   : qmltestrunner::VisualDifferential::test_island_shadow_contract", run.stdout)
            self.assertIn("VisualDifferential::test_convex_paths", run.stdout)
            self.assertIn("VisualDifferential::test_island_raster", run.stdout)
            self.assertIn("OriginalConvexGeometry::test_segment_landmarks", run.stdout)
            self.assertIn("OriginalAppState::test_convexSlotsAndFocus", run.stdout)
            self.assertIn("OriginalWidgetLoaderWithStubs::test_late_completion_after_reopen", run.stdout)

if __name__ == '__main__': unittest.main()
