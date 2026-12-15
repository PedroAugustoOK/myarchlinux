//@ pragma IconTheme Colloid
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import "appearance"

ShellRoot {
    FontLoader {
        id: plex

        source: "fonts/IBMPlexSans-Regular.ttf"
    }

    LauncherSurface {
        id: launcher

        screen: Quickshell.screens[0] ?? null
        sessionCatalog: true
        fontFamily: ShellStyle.monoAvailable ? ShellStyle.monoFamily : plex.name
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            launcher.toggle()
        }
    }
}
