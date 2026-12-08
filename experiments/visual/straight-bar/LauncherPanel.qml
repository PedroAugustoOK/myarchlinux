pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "appearance"

Popup {
    id: launcher

    required property string fontFamily
    signal activationRequested(string identity)

    property var desktopApplications: null
    property var iconSource: icon => ""
    readonly property bool desktopMode: desktopApplications !== null
    property string catalogStatus: ""
    property string activationError: ""
    property string activatingName: ""
    readonly property bool activating: activatingName !== ""
    readonly property string statusText: activationError || (activating ? qsTr("Starting app…") : catalogStatus)

    readonly property var fixtureApplications: [
        { name: "Firefox", color: "#eb9a72", size: 16, radius: 8 },
        { name: "Firejail", color: "#77708a", size: 14, radius: 4 }
    ]
    readonly property var results: {
        const query = search.text.trim().toLowerCase()
        const applications = desktopMode ? desktopApplications : fixtureApplications
        return applications.filter(app => app.name.toLowerCase().includes(query))
    }

    objectName: "straightBarLauncher"
    width: Math.min(340, parent.width - 16)
    height: 139 + (statusText ? 20 : 0)
    padding: 0
    focus: true
    modal: true
    dim: false
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: {
        activationError = ""
        search.text = desktopMode ? "" : "fire"
        resultsList.currentIndex = 0
    }
    onOpened: {
        search.forceActiveFocus()
        search.cursorPosition = search.length
    }

    onAboutToHide: activatingName = ""

    function activate(index: int) {
        if (activating || index < 0 || index >= results.length)
            return
        const app = results[index]
        activationError = ""
        if (desktopMode) {
            activatingName = app.name
            activationRequested(app.id)
        } else {
            activationRequested(app.name)
            close()
        }
    }

    function finishActivation(success: bool) {
        if (!activating)
            return
        const name = activatingName
        activatingName = ""
        if (success)
            close()
        else {
            activationError = qsTr("Could not open %1").arg(name)
            search.forceActiveFocus()
        }
    }

    background: PanelFrame {}

    contentItem: Item {
        TextField {
            id: search

            objectName: "straightLauncherInput"
            x: 22
            y: 20
            width: parent.width - 44
            height: 34
            leftPadding: 40
            rightPadding: 10
            topPadding: 0
            bottomPadding: 0
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            placeholderText: "Search apps"
            placeholderTextColor: "#c2bacf"
            color: "#e6dfef"
            selectionColor: "#5e536d"
            selectedTextColor: "#eee6f4"
            font.family: launcher.fontFamily
            font.pixelSize: 13

            background: Item {
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: search.activeFocus ? 2 : 1
                    color: search.activeFocus ? DesktopTheme.colors.accent : DesktopTheme.colors.border
                }
            }

            Rectangle {
                x: 11
                y: 9
                width: 15
                height: width
                radius: width / 2
                color: "transparent"
                border.color: "#cbb6f0"
                border.width: 2
            }

            Rectangle {
                x: 23
                y: 23
                width: 7
                height: 2
                radius: 1
                rotation: 45
                color: "#cbb6f0"
            }

            onTextChanged: {
                launcher.activationError = ""
                resultsList.currentIndex = launcher.results.length > 0 ? 0 : -1
            }
            onAccepted: launcher.activate(resultsList.currentIndex)
            Keys.onUpPressed: resultsList.decrementCurrentIndex()
            Keys.onDownPressed: resultsList.incrementCurrentIndex()
            Keys.onPressed: event => {
                if (event.key === Qt.Key_F2) {
                    launcher.close()
                    event.accepted = true
                }
            }
        }

        Item {
            x: 22
            y: 60
            width: parent.width - 44
            height: 65

            ListView {
                id: resultsList

                objectName: "straightLauncherResults"
                anchors.fill: parent
                anchors.topMargin: 3
                spacing: 3
                clip: true
                interactive: false
                model: launcher.results
                onCountChanged: currentIndex = count > 0 ? 0 : -1

                delegate: Rectangle {
                    id: result

                    required property var modelData
                    required property int index
                    readonly property bool selected: ListView.isCurrentItem
                    width: ListView.view.width
                    height: 26
                    color: selected ? DesktopTheme.colors.selected : "transparent"

                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: 2
                        color: DesktopTheme.colors.accent
                        visible: result.selected
                    }

                    Image {
                        id: appIcon

                        objectName: "launcherAppIcon"
                        x: 17 - width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18
                        height: 18
                        sourceSize.width: width
                        sourceSize.height: height
                        source: launcher.iconSource(result.modelData.icon ?? "")
                        fillMode: Image.PreserveAspectFit
                        visible: status === Image.Ready
                    }

                    Rectangle {
                        objectName: "launcherIconFallback"
                        x: 17 - width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: result.modelData.size ?? 14
                        height: width
                        radius: result.modelData.radius ?? 4
                        color: result.modelData.color ?? "#77708a"
                        visible: !appIcon.visible
                    }

                    Text {
                        x: 34
                        width: parent.width - x - 32
                        elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                        text: result.modelData.name
                        color: result.selected ? "#eee6f4" : "#c2bacf"
                        font.family: launcher.fontFamily
                        font.pixelSize: 11
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        visible: result.selected
                        text: "↵"
                        color: "#cdb9ee"
                        font.family: launcher.fontFamily
                        font.pixelSize: 10
                    }

                    TapHandler { onTapped: launcher.activate(result.index) }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: resultsList.count === 0 && !launcher.statusText
                text: "No matching apps"
                color: "#c2bacf"
                font.family: launcher.fontFamily
                font.pixelSize: 11
            }
        }

        Label {
            objectName: "straightLauncherStatus"
            x: 22
            y: 130
            width: parent.width - 44
            visible: launcher.statusText !== ""
            text: launcher.statusText
            elide: Text.ElideRight
            color: "#cdb9ee"
            font.family: launcher.fontFamily
            font.pixelSize: 11
        }
    }
}
