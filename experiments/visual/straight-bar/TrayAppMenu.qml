pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

// Views app-provided entries; the host owns menu loading and dispatch.
Popup {
    id: panel
    required property string fontFamily
    property var entries: []
    property string appName: ""
    property string submenuTitle: ""
    property int depth: 0
    property int checkBoxType: 1
    property int radioType: 2
    property bool loading: true
    property var selectedEntry: null
    property real listOffset: 0
    property real listOpacity: 1
    property real trailProgress: 1
    property int trailDirection: 1
    property int previousDepth: 0
    readonly property int preferredWidth: 256
    readonly property int preferredHeight: Math.max(64, Math.min(420, 16 + (depth > 0 ? 36 : 0)
        + Array.from(entries).reduce((sum, entry) => sum + (entry?.isSeparator ? 13 : 36), 0)))
    signal entryRequested(var entry)
    signal backRequested()

    objectName: "trayAppMenu"
    padding: 8
    focus: true
    closePolicy: Popup.CloseOnEscape
    background: PanelFrame {}
    onOpened: {
        loading = entries.length === 0
        if (loading) loadingDelay.restart()
        previousDepth = depth
        animateList(3)
        Qt.callLater(() => { restoreSelection(); focusTarget() })
    }
    onEntriesChanged: {
        if (entries.length) {
            if (opened && loading && !listMotion.running) animateList(depth ? 4 : 3)
            loading = false
            loadingDelay.stop()
        }
        if (opened) Qt.callLater(() => {
            restoreSelection()
            if (!back.activeFocus) focusTarget()
        })
    }
    onDepthChanged: if (opened) {
        loading = true
        loadingDelay.restart()
        animateList(depth > previousDepth ? 4 : -4)
        previousDepth = depth
        Qt.callLater(() => { restoreSelection(); focusTarget() })
    }
    Timer { id: loadingDelay; interval: 800; onTriggered: panel.loading = false }

    function animateList(distance) {
        listMotion.stop()
        if (!ShellStyle.animationsEnabled) { listOffset = 0; listOpacity = 1; trailProgress = 1; return }
        listOffset = distance
        listOpacity = 0.9
        trailDirection = distance < 0 ? -1 : 1
        trailProgress = 0
        listMotion.restart()
    }
    Connections {
        target: ShellStyle
        function onAnimationsEnabledChanged() {
            if (!ShellStyle.animationsEnabled) {
                listMotion.stop()
                panel.listOffset = 0
                panel.listOpacity = 1
                panel.trailProgress = 1
            }
        }
    }
    ParallelAnimation {
        id: listMotion
        NumberAnimation { target: panel; property: "listOffset"; to: 0; duration: 85; easing.type: Easing.OutCubic }
        NumberAnimation { target: panel; property: "listOpacity"; to: 1; duration: 85; easing.type: Easing.OutCubic }
        NumberAnimation { target: panel; property: "trailProgress"; to: 1; duration: 120; easing.type: Easing.Linear }
    }

    function focusTarget() {
        if (entries.length) list.forceActiveFocus()
        else contentItem.forceActiveFocus()
    }

    function available(entry) { return !!entry && !entry.isSeparator && entry.enabled !== false }
    function select(index) {
        if (index < 0 || index >= entries.length || !available(entries[index])) return
        list.currentIndex = index
        selectedEntry = entries[index]
        list.positionViewAtIndex(index, ListView.Contain)
    }
    function restoreSelection() {
        const index = entries.indexOf(selectedEntry)
        if (index >= 0 && available(entries[index])) { select(index); return }
        selectedEntry = null
        list.currentIndex = -1
        move(1)
    }
    function move(direction) {
        if (!entries.length) return
        const current = entries.indexOf(selectedEntry)
        for (let step = 1; step <= entries.length; step++) {
            const start = current < 0 ? (direction > 0 ? -1 : 0) : current
            const index = (start + direction * step + entries.length) % entries.length
            if (available(entries[index])) { select(index); return }
        }
    }
    function activate(entry) {
        if (!available(entry) || !entries.includes(entry)) return
        selectedEntry = entry
        entryRequested(entry)
    }

    contentItem: ColumnLayout {
        spacing: 0
        focus: true
        Keys.onEscapePressed: event => {
            if (panel.depth > 0) panel.backRequested()
            else panel.close()
            event.accepted = true
        }
        Button {
            id: back
            objectName: "trayMenuBack"
            Layout.fillWidth: true
            Layout.preferredHeight: 36
            visible: panel.depth > 0
            text: "‹  " + (panel.submenuTitle || panel.appName)
            font.family: panel.fontFamily
            font.pixelSize: ShellStyle.captionSize
            onClicked: panel.backRequested()
            background: Rectangle { color: back.hovered ? DesktopTheme.colors.tile : "transparent"; radius: ShellStyle.controlRadius }
            contentItem: Text {
                text: back.text; textFormat: Text.PlainText; verticalAlignment: Text.AlignVCenter
                color: DesktopTheme.colors.foreground; font: back.font; elide: Text.ElideRight
            }
        }
        Label {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: panel.entries.length === 0
            text: panel.loading ? qsTr("Carregando opções…") : qsTr("Nenhuma opção disponível")
            color: DesktopTheme.colors.muted
            font.family: panel.fontFamily
            font.pixelSize: ShellStyle.captionSize
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.Wrap
        }
        ListView {
            id: list
            objectName: "trayMenuEntries"
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: panel.entries.length > 0
            clip: true
            opacity: panel.listOpacity
            transform: Translate { x: panel.listOffset }
            model: panel.entries
            boundsBehavior: Flickable.StopAtBounds
            keyNavigationEnabled: false
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            Accessible.role: Accessible.List
            Accessible.name: panel.appName || qsTr("Menu do aplicativo")
            Rectangle {
                objectName: "trayMenuMotionTrail"
                parent: list
                z: 5
                width: 52
                height: list.height
                x: panel.trailDirection > 0 ? list.width - width - 32 * panel.trailProgress
                    : 32 * panel.trailProgress
                opacity: 0.6 * (1 - Math.max(0, (panel.trailProgress - 0.5) * 2))
                visible: ShellStyle.animationsEnabled && panel.trailProgress < 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: panel.trailDirection > 0 ? "transparent" : DesktopTheme.colors.accent }
                    GradientStop { position: 1; color: panel.trailDirection > 0 ? DesktopTheme.colors.accent : "transparent" }
                }
            }
            Keys.onUpPressed: panel.move(-1)
            Keys.onDownPressed: panel.move(1)
            Keys.onRightPressed: if (panel.selectedEntry?.hasChildren) panel.activate(panel.selectedEntry)
            Keys.onLeftPressed: if (panel.depth > 0) panel.backRequested()
            Keys.onEscapePressed: event => {
                if (panel.depth > 0) panel.backRequested()
                else panel.close()
                event.accepted = true
            }
            Keys.onReturnPressed: event => { if (!event.isAutoRepeat) panel.activate(panel.selectedEntry) }
            Keys.onEnterPressed: event => { if (!event.isAutoRepeat) panel.activate(panel.selectedEntry) }
            Keys.onSpacePressed: event => { if (!event.isAutoRepeat) panel.activate(panel.selectedEntry) }
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Backspace && panel.depth > 0) { panel.backRequested(); event.accepted = true }
                else if (event.key === Qt.Key_Home || event.key === Qt.Key_End) {
                    panel.selectedEntry = null
                    panel.move(event.key === Qt.Key_Home ? 1 : -1)
                    event.accepted = true
                }
            }
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                readonly property bool separator: !!modelData?.isSeparator
                readonly property bool available: panel.available(modelData)
                readonly property bool checkable: modelData?.buttonType === panel.checkBoxType || modelData?.buttonType === panel.radioType
                width: list.width
                height: separator ? 13 : Math.max(36, label.implicitHeight + 12)
                objectName: "trayMenuEntry-" + index
                Accessible.role: separator ? Accessible.Separator : modelData?.buttonType === panel.radioType
                    ? Accessible.RadioButton : modelData?.buttonType === panel.checkBoxType ? Accessible.CheckBox : Accessible.Button
                Accessible.name: modelData?.text || ""
                Accessible.description: !available ? qsTr("Indisponível") : modelData?.hasChildren ? qsTr("Submenu") : ""
                Accessible.checkable: checkable
                Accessible.checked: modelData?.checkState === Qt.Checked
                Rectangle {
                    visible: !row.separator
                    anchors.fill: parent
                    color: rowHover.hovered || (list?.activeFocus && panel.selectedEntry === row.modelData)
                        ? DesktopTheme.colors.selected : "transparent"
                    radius: ShellStyle.controlRadius
                    Behavior on color { enabled: ShellStyle.animationsEnabled; ColorAnimation { duration: 65 } }
                    Rectangle {
                        visible: list?.activeFocus && panel.selectedEntry === row.modelData
                        anchors.fill: parent; color: "transparent"
                        border.width: ShellStyle.focusStroke; border.color: DesktopTheme.colors.accent
                        radius: ShellStyle.controlRadius
                    }
                }
                Rectangle {
                    visible: row.separator
                    anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 8; anchors.rightMargin: 8
                    height: 1; color: DesktopTheme.colors.divider
                }
                RowLayout {
                    visible: !row.separator
                    anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                    spacing: ShellStyle.inlineGap
                    Item {
                        Layout.preferredWidth: 18; Layout.preferredHeight: 18
                        Image {
                            anchors.fill: parent
                            source: row.modelData?.icon || ""
                            sourceSize.width: 18; sourceSize.height: 18
                            fillMode: Image.PreserveAspectFit
                        }
                        Text {
                            objectName: "trayMenuToggle-" + row.index
                            anchors.centerIn: parent
                            visible: row.checkable
                            text: row.modelData?.checkState === Qt.Checked ? (row.modelData.buttonType === panel.radioType ? "●" : "✓")
                                : row.modelData?.checkState === Qt.PartiallyChecked ? "−"
                                : row.modelData?.buttonType === panel.radioType ? "○" : "□"
                            color: row.available ? DesktopTheme.colors.accent : DesktopTheme.colors.muted
                            font.family: panel.fontFamily; font.pixelSize: 14
                        }
                    }
                    Text {
                        id: label
                        objectName: "trayMenuText-" + row.index
                        Layout.fillWidth: true
                        text: row.modelData?.text || ""
                        textFormat: Text.PlainText
                        font.family: panel.fontFamily; font.pixelSize: ShellStyle.captionSize
                        color: row.available ? DesktopTheme.colors.foreground : DesktopTheme.colors.muted
                        elide: Text.ElideRight; maximumLineCount: 2; wrapMode: Text.Wrap
                    }
                    Text {
                        visible: !!row.modelData?.hasChildren
                        text: "›"; color: DesktopTheme.colors.muted
                        font.family: panel.fontFamily; font.pixelSize: 16
                    }
                }
                HoverHandler { id: rowHover }
                TapHandler {
                    enabled: row.available
                    onTapped: { panel.select(row.index); panel.activate(panel.selectedEntry) }
                }
            }
        }
    }
}
