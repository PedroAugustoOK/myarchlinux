"""Validate synthetic Qt Quick effects on a disposable, private Wayland server."""

from pathlib import Path
import shutil
import subprocess
import tempfile


VISUAL_LAB = Path(__file__).resolve().parents[2]
RUNNER = Path("/usr/lib/qt6/bin/qmltestrunner")
VULKAN_DRIVER = Path("/usr/share/vulkan/icd.d/lvp_icd.json")

# Only visual inputs of the preserved fixtures are supplied.
STUBS = {
    "qs/Core/qmldir": "module qs.Core\nsingleton Theme 1.0 Theme.qml\nsingleton Constants 1.0 Constants.qml\n",
    "qs/Core/Theme.qml": """pragma Singleton
import QtQuick
QtObject {
    readonly property color bg: "#888888"
    readonly property color shadow: "#cc000000"
    readonly property bool isDark: true
    readonly property color bgSecondary: "#211e27"
    readonly property color border: "#49444f"
    readonly property color black: "black"
    readonly property color white: "white"
    readonly property color accent: "#a77ef5"
    readonly property color fg: "#d1d1d1"
    readonly property color muted: Qt.rgba(fg.r, fg.g, fg.b, 0.4)
}
""",
    "qs/Core/Constants.qml": """pragma Singleton
import QtQuick
QtObject {
    readonly property int sizeLg: 16
    readonly property int sizeSm: 12
    readonly property int sizeXs: 8
    readonly property int size2Xl: 24
    readonly property int size3Xl: 32
    readonly property int size3Xs: 2
    readonly property int animFast: 0
    readonly property int animNormal: 0
}
""",
    "qs/Core/Services/qmldir": """module qs.Core.Services
singleton WallpaperManager 1.0 WallpaperManager.qml
singleton HyprlandService 1.0 HyprlandService.qml
singleton DisplayProfileService 1.0 DisplayProfileService.qml
singleton SystemInfoService 1.0 SystemInfoService.qml
""",
    "qs/Core/Services/WallpaperManager.qml": """pragma Singleton
import QtQuick
QtObject {
    readonly property string currentWallpaper: ""
    readonly property string currentWallpaperPath: ""
}
""",
    "qs/Core/Services/HyprlandService.qml": """pragma Singleton
import QtQuick
QtObject {
    readonly property bool hyprShadow: true
    readonly property int hyprShadowRange: 12
    readonly property real hyprShadowRenderPower: 2
}
""",
    "qs/Core/Services/DisplayProfileService.qml": """pragma Singleton
import QtQuick
QtObject { readonly property bool gameModeActive: false }
""",
    "qs/Core/Services/SystemInfoService.qml": """pragma Singleton
import QtQuick
QtObject { readonly property string powerProfile: "balanced" }
""",
    "qs/Core/Components/qmldir": """module qs.Core.Components
ThemedText 1.0 ThemedText.qml
ThemedShadow 1.0 ThemedShadow.qml
SvgIcon 1.0 SvgIcon.qml
""",
    "qs/Core/Components/ThemedText.qml": """import QtQuick
Text {
    property int customSize: 12
    font.family: "Geist"
    font.pixelSize: customSize
}
""",
    "qs/Modules/Notifications/Components/qmldir": """module qs.Modules.Notifications.Components
NotificationIcon 1.0 NotificationIcon.qml
NotificationProgressBar 1.0 NotificationProgressBar.qml
""",
    "qs/Core/Components/SvgIcon.qml": """import QtQuick
Item {
    property string icon
    property real iconSize
    property color iconColor
    property bool flat
    property color bgColor
    property bool isCircle
}
""",
    "qs/Modules/Notifications/Components/NotificationProgressBar.qml": """import QtQuick
Item { property var notifData }
""",
}

RUN_INSIDE = r"""
set -eu
ulimit -c 0
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
  /usr/lib/qt6/bin/qml /lab/preview/audit-wayland/Server.qml >/tmp/server.log 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null || :; wait "$server" 2>/dev/null || :; cat /tmp/server.log' EXIT
for attempt in $(seq 40); do
    [ -S "$XDG_RUNTIME_DIR/wayland-test" ] && break
    kill -0 "$server" || exit 2
    sleep .05
done
[ -S "$XDG_RUNTIME_DIR/wayland-test" ]
for backend in opengl vulkan; do
    echo "REQUEST $backend"
    status=0
    QT_QPA_PLATFORM=wayland WAYLAND_DISPLAY=wayland-test QSG_RHI_BACKEND="$backend" QSG_RENDER_LOOP=basic \
      LIBGL_ALWAYS_SOFTWARE=1 VK_DRIVER_FILES=/usr/share/vulkan/icd.d/lvp_icd.json \
      timeout 20 /usr/lib/qt6/bin/qmltestrunner -input /lab/preview/audit-wayland/tst_effects.qml \
      -import /lab/preview/imports -import /work/imports >/tmp/client.log 2>&1 || status=$?
    cat /tmp/client.log
    case "$backend" in
        opengl) expected=3 ;;
        vulkan) expected=5 ;;
    esac
    [ "$status" -eq 0 ] &&
      grep -q "ObservedGraphicsAPI $expected" /tmp/client.log || exit 1
done
"""


def main():
    if not RUNNER.is_file() or not VULKAN_DRIVER.is_file() or not all(
        shutil.which(command) for command in ("unshare", "bwrap")
    ):
        print("Qt Quick Test, Mesa Lavapipe, unshare and bubblewrap are required.")
        return 2

    with tempfile.TemporaryDirectory(prefix="myarch-wayland-") as tmp:
        work = Path(tmp)
        for name, contents in STUBS.items():
            path = work / "imports" / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(contents, encoding="utf-8")
        shutil.copyfile(VISUAL_LAB / "original/ThemedShadow.qml",
                        work / "imports/qs/Core/Components/ThemedShadow.qml")
        shutil.copyfile(VISUAL_LAB / "original/NotificationIcon.qml",
                        work / "imports/qs/Modules/Notifications/Components/NotificationIcon.qml")
        (work / "run.sh").write_text(RUN_INSIDE, encoding="utf-8")
        command = [
            "unshare", "--user", "--map-root-user", "--net",
            "bwrap", "--die-with-parent", "--unshare-pid", "--unshare-ipc", "--unshare-uts",
            "--ro-bind", "/usr", "/usr", "--symlink", "usr/lib", "/lib",
            "--symlink", "usr/lib64", "/lib64", "--proc", "/proc", "--dev", "/dev",
            "--tmpfs", "/tmp", "--dir", "/run", "--dir", "/run/private", "--chmod", "0700",
            "/run/private", "--dir", "/home", "--dir", "/home/probe",
            "--ro-bind", str(VISUAL_LAB), "/lab", "--ro-bind", tmp, "/work", "--clearenv",
        ]
        if Path("/etc/fonts").is_dir():
            command.extend(["--ro-bind", "/etc/fonts", "/etc/fonts"])
        env = {
            "HOME": "/home/probe",
            "PATH": "/usr/bin",
            "LANG": "C",
            "QT_SCALE_FACTOR": "1",
            "XDG_RUNTIME_DIR": "/run/private",
            "DBUS_SESSION_BUS_ADDRESS": "unix:path=/run/private/no-session",
            "DBUS_SYSTEM_BUS_ADDRESS": "unix:path=/run/private/no-system",
        }
        for key, value in env.items():
            command.extend(["--setenv", key, value])
        try:
            return subprocess.run(command + ["/usr/bin/sh", "/work/run.sh"], timeout=45).returncode
        except subprocess.TimeoutExpired:
            print("Private Wayland probe timed out.")
            return 2


if __name__ == "__main__":
    raise SystemExit(main())
