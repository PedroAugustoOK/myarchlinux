pragma ComponentBehavior: Bound
import QtQuick
import "appearance"

AppearanceGallery {
    id: picker

    signal themeRequested(string name)

    objectName: "themePicker"
    wallpaperMode: false
    appliedKey: DesktopTheme.current
    entries: DesktopTheme.names.map(entry => {
        const palette = DesktopTheme.palettes[entry.key]
        return {
            key: entry.key, name: entry.label,
            source: artwork(entry.artwork),
            desktop: palette.desktop, window: palette.bar, text: palette.barText, accent: palette.barAccent
        }
    })
    onActivated: themeRequested(choice.key)
}
