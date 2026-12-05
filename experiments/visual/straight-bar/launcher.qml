pragma ComponentBehavior: Bound
import QtQuick
import Quickshell

ShellRoot {
    FontLoader {
        id: plex

        source: "fonts/IBMPlexSans-Regular.ttf"
    }

    LauncherSurface {
        screen: Quickshell.screens[0] ?? null
        sessionCatalog: true
        fontFamily: plex.name
    }
}
