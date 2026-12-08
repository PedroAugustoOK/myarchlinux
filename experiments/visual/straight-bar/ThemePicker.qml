pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "appearance"

Popup {
    id: picker

    required property string fontFamily
    signal themeRequested(string name)

    objectName: "themePicker"
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape
    onOpened: {
        choices.currentIndex = DesktopTheme.names.findIndex(entry => entry.key === DesktopTheme.current)
        choices.forceActiveFocus()
    }
    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: 8

        Label {
            text: qsTr("Temas")
            font.family: picker.fontFamily
            font.pixelSize: 20
            color: DesktopTheme.colors.foreground
        }

        ListView {
            id: choices

            objectName: "themeChoices"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: DesktopTheme.names
            Accessible.name: qsTr("Temas do MyArch")
            Keys.onReturnPressed: picker.themeRequested(DesktopTheme.names[currentIndex].key)
            Keys.onEnterPressed: picker.themeRequested(DesktopTheme.names[currentIndex].key)

            delegate: RadioRow {
                required property int index
                required property var modelData

                width: choices.width
                fontFamily: picker.fontFamily
                text: modelData.label
                trailing: modelData.key === DesktopTheme.current ? "✓" : "●"
                trailingColor: DesktopTheme.palettes[modelData.key].accent
                selected: modelData.key === DesktopTheme.current
                focusPolicy: Qt.NoFocus
                onClicked: {
                    choices.currentIndex = index
                    picker.themeRequested(modelData.key)
                }
            }
        }
    }
}
