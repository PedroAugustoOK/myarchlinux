pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily
    property var monitorStatus: null
    readonly property int preferredHeight: monitorStatus === null ? 448 : 320
    readonly property color foreground: "#e9e1f1"
    readonly property color secondary: "#b2a8bf"
    readonly property color accent: "#cbb8f4"
    readonly property var displays: [
        { name: "Monitor principal Demo", port: "DP-1", resolutions: ["2560 × 1440", "1920 × 1080"],
            rates: [["165 Hz", "120 Hz", "60 Hz"], ["120 Hz", "60 Hz"]] },
        { name: "Monitor auxiliar Demo", port: "HDMI-A-1", resolutions: ["1920 × 1080", "1280 × 720"],
            rates: [["75 Hz", "60 Hz"], ["60 Hz"]] }
    ]
    property int selectedDisplay: 0
    property var applied: [
        { brightness: 75, resolution: 0, refresh: 0, scale: 0, orientation: 0 },
        { brightness: 65, resolution: 0, refresh: 0, scale: 0, orientation: 0 }
    ]
    property var drafts: applied.map(settings => Object.assign({}, settings))
    readonly property var display: displays[selectedDisplay]
    readonly property var draft: drafts[selectedDisplay]
    readonly property bool pending: Object.keys(draft).some(key => draft[key] !== applied[selectedDisplay][key])
    property bool identifying: false
    property string message: ""

    objectName: "monitorPanel"
    width: Math.min(384, parent.width - 16)
    height: Math.min(preferredHeight, parent.height - y - 8)
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape
    onClosed: {
        identifying = false
        message = ""
    }

    function edit(changes) {
        const updated = drafts.slice()
        updated[selectedDisplay] = Object.assign({}, draft, changes)
        drafts = updated
        message = ""
    }

    function applyDraft() {
        const updated = applied.slice()
        updated[selectedDisplay] = Object.assign({}, draft)
        applied = updated
        message = qsTr("Alterações aplicadas à simulação")
    }

    background: Rectangle {
        color: "#1d1b25"
        border.color: "#51485f"
        radius: 16
    }

    contentItem: ColumnLayout {
        spacing: 10

        RowLayout {
            spacing: 10

            Text {
                text: "\uef5b"
                color: panel.accent
                font.family: panel.iconFamily
                font.pixelSize: 25
            }
            ColumnLayout {
                spacing: 1

                Label {
                    text: qsTr("Monitores")
                    font.family: panel.fontFamily
                    font.weight: Font.Medium
                    font.pixelSize: 20
                    color: panel.foreground
                }
                Label {
                    text: panel.monitorStatus === null ? qsTr("2 monitores simulados")
                        : qsTr("Saídas ativas: %1").arg(panel.monitorStatus.length)
                    font.family: panel.fontFamily
                    font.pixelSize: 11
                    color: panel.secondary
                }
            }
        }

        Label {
            objectName: "monitorUnavailable"
            Layout.fillWidth: true
            visible: panel.monitorStatus !== null && panel.monitorStatus.length === 0
            text: qsTr("Nenhuma saída disponível.")
            color: panel.secondary
            font.family: panel.fontFamily
            font.pixelSize: 13
        }

        ListView {
            id: observedOutputs

            objectName: "monitorObservedOutputs"
            readonly property int rowHeight: 42
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: panel.monitorStatus !== null && count > 0
            model: panel.monitorStatus ?? []
            spacing: 4
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            activeFocusOnTab: true
            keyNavigationEnabled: false
            ScrollBar.vertical: ScrollBar {}
            Keys.onUpPressed: contentY = Math.max(0, contentY - rowHeight - spacing)
            Keys.onDownPressed: contentY = Math.max(0, Math.min(contentHeight - height, contentY + rowHeight + spacing))

            delegate: Rectangle {
                id: output

                required property var modelData
                width: observedOutputs.width - 8
                height: observedOutputs.rowHeight
                radius: 8
                color: "#292633"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 0

                    Label {
                        objectName: "monitorObservedName"
                        Layout.fillWidth: true
                        text: output.modelData.focused ? qsTr("%1 · Em foco").arg(output.modelData.name) : output.modelData.name
                        color: panel.foreground
                        font.family: panel.fontFamily
                        font.pixelSize: 13
                        elide: Text.ElideRight
                    }
                    Label {
                        objectName: "monitorObservedMode"
                        Layout.fillWidth: true
                        text: qsTr("%1 × %2 px · %3%").arg(output.modelData.width).arg(output.modelData.height)
                            .arg(Math.round(output.modelData.scale * 100))
                        color: panel.secondary
                        font.family: panel.fontFamily
                        font.pixelSize: 11
                        elide: Text.ElideRight
                    }
                }
            }
        }

        ScrollView {
            id: scroll

            objectName: "monitorScroll"
            visible: panel.monitorStatus === null
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            function reveal(item) {
                const top = item.mapToItem(sections, 0, 0).y
                if (top < flick.contentY)
                    flick.contentY = top
                else if (top + item.height > flick.contentY + flick.height)
                    flick.contentY = top + item.height - flick.height
            }

            Flickable {
                id: flick

                contentWidth: width
                contentHeight: sections.implicitHeight
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: sections

                    width: flick.width
                    spacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 68
                        radius: 8
                        color: "#25232e"

                        Row {
                            anchors.centerIn: parent
                            spacing: 8

                            Repeater {
                                model: panel.displays

                                Button {
                                    id: tile

                                    required property int index
                                    required property var modelData
                                    readonly property bool selected: panel.selectedDisplay === index

                                    objectName: "monitorDisplay" + index
                                    implicitWidth: index === 0 ? 94 : 78
                                    implicitHeight: index === 0 ? 48 : 42
                                    Accessible.name: modelData.name + ", " + modelData.port
                                    Accessible.checkable: true
                                    Accessible.checked: selected
                                    onClicked: {
                                        panel.selectedDisplay = index
                                        panel.message = ""
                                    }
                                    onActiveFocusChanged: {
                                        if (activeFocus)
                                            scroll.reveal(tile)
                                    }
                                    background: Rectangle {
                                        radius: 4
                                        border.width: tile.activeFocus ? 2 : 1
                                        border.color: tile.selected || tile.activeFocus ? panel.accent : "#665d74"
                                        color: tile.selected || tile.hovered ? "#514463" : "#373340"
                                    }
                                    contentItem: Column {
                                        spacing: 1
                                        Label {
                                            width: parent.width
                                            text: panel.identifying ? String(tile.index + 1) + " · Demo" : String(tile.index + 1)
                                            horizontalAlignment: Text.AlignHCenter
                                            font.family: panel.fontFamily
                                            font.weight: Font.Medium
                                            font.pixelSize: 13
                                            color: panel.foreground
                                        }
                                        Label {
                                            width: parent.width
                                            text: tile.modelData.port
                                            horizontalAlignment: Text.AlignHCenter
                                            font.family: panel.fontFamily
                                            font.pixelSize: 10
                                            color: panel.secondary
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        text: panel.display.name + " · " + panel.display.port
                        color: panel.accent
                        font.family: panel.fontFamily
                        font.weight: Font.Medium
                        font.pixelSize: 13
                        elide: Text.ElideRight
                    }

                    Label {
                        text: qsTr("Brilho")
                        color: panel.foreground
                        font.family: panel.fontFamily
                        font.pixelSize: 13
                    }
                    PanelLevel {
                        id: brightness

                        objectName: "monitorBrightness"
                        fontFamily: panel.fontFamily
                        Accessible.name: qsTr("Brilho")
                        value: panel.draft.brightness
                        onMoved: panel.edit({ brightness: value })
                        onSliderFocusedChanged: {
                            if (sliderFocused)
                                scroll.reveal(brightness)
                        }
                    }

                    Setting {
                        label: qsTr("Resolução")
                        objectName: "monitorResolution"
                        model: panel.display.resolutions
                        currentIndex: panel.draft.resolution
                        onActivated: index => panel.edit({ resolution: index, refresh: 0 })
                    }
                    Setting {
                        label: qsTr("Taxa de atualização")
                        objectName: "monitorRefresh"
                        model: panel.display.rates[panel.draft.resolution]
                        currentIndex: panel.draft.refresh
                        onActivated: index => panel.edit({ refresh: index })
                    }
                    Setting {
                        label: qsTr("Escala")
                        objectName: "monitorScale"
                        model: ["100%", "125%", "150%", "200%"]
                        currentIndex: panel.draft.scale
                        onActivated: index => panel.edit({ scale: index })
                    }
                    Setting {
                        label: qsTr("Orientação")
                        objectName: "monitorOrientation"
                        model: [qsTr("Paisagem"), qsTr("Retrato"), qsTr("Paisagem invertida"), qsTr("Retrato invertido")]
                        currentIndex: panel.draft.orientation
                        onActivated: index => panel.edit({ orientation: index })
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        RadioRow {
                            id: identify

                            objectName: "monitorIdentify"
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            text: panel.identifying ? qsTr("Ocultar números") : qsTr("Identificar")
                            fontFamily: panel.fontFamily
                            onClicked: panel.identifying = !panel.identifying
                            onActiveFocusChanged: {
                                if (activeFocus)
                                    scroll.reveal(identify)
                            }
                        }
                        RadioRow {
                            id: apply

                            objectName: "monitorApply"
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            text: qsTr("Aplicar")
                            fontFamily: panel.fontFamily
                            enabled: panel.pending
                            opacity: enabled ? 1 : 0.55
                            fill: enabled ? "#514463" : "#292633"
                            onClicked: panel.applyDraft()
                            onActiveFocusChanged: {
                                if (activeFocus)
                                    scroll.reveal(apply)
                            }
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        visible: panel.message !== ""
                        text: panel.message
                        color: panel.accent
                        Accessible.name: text
                        font.family: panel.fontFamily
                        font.pixelSize: 11
                        wrapMode: Text.Wrap
                    }
                }
            }
        }
    }

    component Setting: RowLayout {
        id: setting

        required property string label
        property alias model: picker.model
        property alias currentIndex: picker.currentIndex
        signal activated(int index)

        Layout.fillWidth: true

        Label {
            Layout.fillWidth: true
            text: setting.label
            color: panel.foreground
            font.family: panel.fontFamily
            font.pixelSize: 13
            elide: Text.ElideRight
        }
        PanelPicker {
            id: picker

            objectName: setting.objectName + "Picker"
            Layout.fillWidth: false
            Layout.preferredWidth: 138
            fontFamily: panel.fontFamily
            Accessible.name: setting.label
            onActivated: index => setting.activated(index)
            onActiveFocusChanged: {
                if (activeFocus)
                    scroll.reveal(setting)
            }
        }
    }
}
