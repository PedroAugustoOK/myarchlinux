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
    readonly property string statusText: activationError || (activating ? "" : catalogStatus)

    readonly property var fixtureApplications: [
        { name: "Firefox", color: "#eb9a72", size: 16, radius: 8 },
        { name: "Firejail", color: "#77708a", size: 14, radius: 4 }
    ]
    readonly property var results: {
        const query = search.text.trim().toLowerCase()
        const applications = desktopMode ? desktopApplications : fixtureApplications
        const terms = query.split(/\s+/).filter(Boolean)
        return applications.filter(app => {
            const fields = [app.name, app.id, app.genericname, app.comment, app.keywords]
                .filter(Boolean).join(" ").toLowerCase()
            return terms.every(term => fields.includes(term))
        })
    }

    objectName: "straightBarLauncher"
    readonly property int rowHeight: ShellStyle.menuRowHeight
    readonly property int labelInset: ShellStyle.rowInset + ShellStyle.iconColumn + ShellStyle.inlineGap
    readonly property int visibleRows: Math.max(1, Math.min(10, results.length))
    property int topClearance: 0
    width: Math.min(440, parent.width - 16)
    height: Math.min(parent.height - topClearance - 16, 76 + visibleRows * rowHeight + (statusText ? 24 : 0))
    padding: 0
    focus: true
    modal: true
    dim: false
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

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

    FontLoader {
        id: symbols
        source: "fonts/MaterialSymbolsRounded-Bar.ttf"
    }

    contentItem: Item {
        PanelSearch {
            id: search

            objectName: "straightLauncherInput"
            x: ShellStyle.panelInset
            y: 12
            width: parent.width - 2 * ShellStyle.panelInset
            height: 40
            leftPadding: launcher.labelInset
            iconInset: ShellStyle.rowInset + 1
            topPadding: 0
            bottomPadding: 0
            selectByMouse: true
            placeholderText: qsTr("Buscar aplicativos")
            placeholderTextColor: DesktopTheme.colors.muted
            color: DesktopTheme.colors.foreground
            selectionColor: DesktopTheme.colors.selected
            selectedTextColor: DesktopTheme.colors.foreground
            textFamily: launcher.fontFamily
            iconFamily: symbols.name
            font.pixelSize: ShellStyle.titleSize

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
            x: ShellStyle.panelInset
            y: 60
            width: parent.width - 2 * ShellStyle.panelInset
            height: Math.max(0, parent.height - y - 16 - (launcher.statusText ? 24 : 0))

            ListView {
                id: resultsList

                objectName: "straightLauncherResults"
                anchors.fill: parent
                spacing: 0
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: resultsList.contentHeight > resultsList.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }
                onCurrentIndexChanged: if (currentIndex >= 0) positionViewAtIndex(currentIndex, ListView.Contain)
                model: launcher.results
                onCountChanged: currentIndex = count > 0 ? 0 : -1

                delegate: Rectangle {
                    id: result

                    required property var modelData
                    required property int index
                    readonly property bool selected: ListView.isCurrentItem
                    width: ListView.view.width
                    height: launcher.rowHeight
                    color: selected ? DesktopTheme.colors.selected : "transparent"

                    Image {
                        id: appIcon

                        objectName: "launcherAppIcon"
                        x: ShellStyle.rowInset
                        anchors.verticalCenter: parent.verticalCenter
                        width: ShellStyle.iconColumn
                        height: width
                        sourceSize.width: width
                        sourceSize.height: height
                        source: launcher.iconSource(result.modelData.icon ?? "")
                        fillMode: Image.PreserveAspectFit
                        visible: status === Image.Ready
                    }

                    Rectangle {
                        objectName: "launcherIconFallback"
                        x: Math.round(appIcon.x + (appIcon.width - width) / 2)
                        anchors.verticalCenter: parent.verticalCenter
                        width: result.modelData.size ?? 14
                        height: width
                        radius: result.modelData.radius ?? 4
                        color: result.modelData.color ?? DesktopTheme.colors.muted
                        visible: !appIcon.visible
                    }

                    Text {
                        x: launcher.labelInset
                        width: parent.width - x - ShellStyle.rowInset
                        elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                        text: result.modelData.name
                        color: result.selected ? DesktopTheme.colors.foreground : DesktopTheme.colors.muted
                        font.family: launcher.fontFamily
                        font.pixelSize: ShellStyle.textSize
                    }

                    TapHandler { onTapped: launcher.activate(result.index) }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: resultsList.count === 0 && !launcher.statusText
                text: qsTr("Nenhum aplicativo encontrado")
                color: DesktopTheme.colors.muted
                font.family: launcher.fontFamily
                font.pixelSize: ShellStyle.captionSize
            }
        }

        Label {
            objectName: "straightLauncherStatus"
            x: ShellStyle.panelInset
            y: parent.height - 24
            width: parent.width - 2 * ShellStyle.panelInset
            visible: launcher.statusText !== ""
            text: launcher.statusText
            elide: Text.ElideRight
            color: DesktopTheme.colors.accent
            font.family: launcher.fontFamily
            font.pixelSize: ShellStyle.captionSize
        }
    }
}
