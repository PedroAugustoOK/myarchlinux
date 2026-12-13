pragma ComponentBehavior: Bound
import QtQuick
import "appearance"

AppearanceGallery {
    id: picker

    signal themeRequested(string name)
    signal modeRequested(string mode)
    property bool allowRetry: false

    objectName: "themePicker"
    wallpaperMode: false
    appliedKey: DesktopTheme.current
    canApply: choice !== null && (choice.key !== appliedKey || allowRetry)
    actionText: choice?.key === appliedKey && allowRetry ? qsTr("Tentar novamente")
        : choice?.key === appliedKey ? qsTr("Aplicado") : qsTr("Aplicar")
    entries: DesktopTheme.names.filter(entry => entry.key.endsWith("-" + DesktopTheme.mode)).map(entry => {
        const palette = DesktopTheme.palettes[entry.key]
        return {
            key: entry.key, name: entry.label,
            source: artwork(entry.artwork),
            preview: entry.preview,
            compatibility: entry.compatibility,
            desktop: palette.desktop, window: palette.bar, text: palette.barText, accent: palette.barAccent
        }
    })
    onActivated: themeRequested(choice.key)
    onAppearanceModeRequested: mode => modeRequested(mode)
}
