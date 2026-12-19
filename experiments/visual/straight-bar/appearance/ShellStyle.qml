pragma Singleton
import QtQuick

QtObject {
    property bool animationsEnabled: true
    readonly property string monoFamily: "IBM Plex Mono"
    readonly property bool monoAvailable: Qt.fontFamilies().includes(monoFamily)
    readonly property int titleSize: 17
    readonly property int textSize: 14
    readonly property int captionSize: 12
    readonly property int iconSize: 18
    readonly property int iconColumn: 20
    readonly property int compactInset: 12
    readonly property int panelInset: 16
    readonly property int inlineGap: 8
    readonly property int sectionGap: 12
    readonly property int rowGap: 2
    readonly property int rowInset: 10
    readonly property int menuRowHeight: 36
    readonly property int compactMenuRowHeight: 29
    readonly property int headingHeight: 28
    readonly property int searchHeight: 44
    readonly property int compactSearchHeight: 40
    readonly property int resultRowHeight: 44
    readonly property int compactResultRowHeight: 40
    readonly property int focusStroke: 2
    readonly property color menuFocusInk: DesktopTheme.colors.foreground
    readonly property int barRadius: Math.min(8, DesktopTheme.windowRadius)
    readonly property int controlRadius: Math.min(6, DesktopTheme.windowRadius)
    readonly property int dropdownInset: DesktopTheme.windowRadius > 0 ? 6 : 1
}
