pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: panel

    required property string fontFamily
    required property string iconFamily

    readonly property bool compact: width < 530
    readonly property color foreground: "#e9e1f1"
    readonly property color secondary: "#b2a8bf"
    readonly property var catalog: [
        { name: "fastfetch", version: "2.10.2", source: qsTr("Oficial · Extra"), official: true,
            description: qsTr("Exibe informações do sistema no terminal."), license: "MIT",
            requires: "glibc, yyjson" },
        { name: "fastfetch-git", version: "2.10.2.r14", source: "AUR", official: false,
            description: qsTr("Versão de desenvolvimento do Fastfetch."), license: "MIT",
            requires: "glibc, yyjson", alternative: "fastfetch", conflicts: "fastfetch" },
        { name: "firefox", version: "132.0", source: qsTr("Oficial · Extra"), official: true,
            description: qsTr("Navegador para a web."), license: "MPL-2.0", requires: "gtk3, libpulse" },
        { name: "neovim", version: "0.10.2", source: qsTr("Oficial · Extra"), official: true,
            description: qsTr("Editor de texto para o terminal."), license: "Apache-2.0", requires: "libuv, tree-sitter" },
        { name: "paru", version: "2.0.4", source: "AUR", official: false,
            description: qsTr("Auxiliar para explorar pacotes do AUR."), license: "GPL-3.0", requires: "git, pacman" },
        { name: "quickshell-git", version: "0.2.0.r8", source: "AUR", official: false,
            description: qsTr("Versão de desenvolvimento do Quickshell."), license: "LGPL-3.0",
            requires: "qt6-base, qt6-declarative" }
    ]
    readonly property var results: {
        const query = search.text.trim().toLowerCase()
        return catalog.filter(pkg => (source.currentIndex === 0 || pkg.official === (source.currentIndex === 1))
            && [pkg.name, pkg.description].join(" ").toLowerCase().includes(query))
    }
    readonly property var selection: results[resultsList.currentIndex] ?? null
    property var marked: []
    property bool showingDetails: false
    property string feedback: ""

    objectName: "packagePanel"
    width: Math.min(688, parent.width - 16)
    height: Math.min(404, parent.height - 16)
    padding: compact ? 8 : 14
    focus: true
    closePolicy: Popup.CloseOnEscape

    onAboutToShow: {
        search.clear()
        source.currentIndex = 0
        marked = []
        showingDetails = false
        feedback = ""
        resetResults()
    }
    onOpened: search.forceActiveFocus()
    onResultsChanged: resetResults()

    function resetResults() {
        resultsList.currentIndex = results.length ? 0 : -1
        resultsList.positionViewAtBeginning()
        if (!results.length)
            showingDetails = false
    }

    function moveSelection(offset: int) {
        if (results.length)
            resultsList.currentIndex = Math.max(0, Math.min(results.length - 1, resultsList.currentIndex + offset))
    }

    function toggleMark() {
        if (!selection)
            return
        const name = selection.name
        marked = marked.includes(name) ? marked.filter(entry => entry !== name) : [...marked, name]
        feedback = ""
    }

    function toggleDetails() {
        if (selection) {
            showingDetails = !showingDetails
            if (showingDetails)
                details.resetScroll()
        }
    }

    function simulateInstall() {
        if (marked.length) {
            feedback = marked.length === 1 ? qsTr("Simulação concluída · 1 pacote")
                : qsTr("Simulação concluída · %1 pacotes").arg(marked.length)
            marked = []
            search.forceActiveFocus()
        }
    }

    Shortcut {
        sequence: "Ctrl+Space"
        enabled: panel.opened && panel.selection !== null
        onActivated: panel.toggleMark()
    }

    Shortcut {
        sequence: "Ctrl+D"
        enabled: panel.opened && panel.compact && panel.selection !== null
        onActivated: panel.toggleDetails()
    }

    background: PanelFrame {}

    contentItem: ColumnLayout {
        spacing: panel.compact ? 4 : 9

        Label {
            text: qsTr("Instalador de pacotes")
            font.family: panel.fontFamily
            font.weight: Font.Medium
            font.pixelSize: panel.compact ? 16 : 19
            color: panel.foreground
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            PanelSearch {
                id: search

                objectName: "packageSearch"
                Layout.fillWidth: true
                implicitHeight: panel.compact ? 26 : 32
                textFamily: panel.fontFamily
                iconFamily: panel.iconFamily
                placeholderText: qsTr("Buscar pacote")
                Keys.onUpPressed: panel.moveSelection(-1)
                Keys.onDownPressed: panel.moveSelection(1)
                Keys.onPressed: event => {
                    if (details.visible && (event.key === Qt.Key_PageUp || event.key === Qt.Key_PageDown)) {
                        details.scrollBy(event.key === Qt.Key_PageUp ? -details.height : details.height)
                        event.accepted = true
                    }
                }
            }

            PanelPicker {
                id: source

                objectName: "packageSource"
                Layout.fillWidth: false
                Layout.preferredWidth: panel.compact ? 88 : 112
                implicitHeight: search.implicitHeight
                Accessible.name: qsTr("Origem dos pacotes")
                fontFamily: panel.fontFamily
                model: [qsTr("Todos"), qsTr("Oficial"), "AUR"]
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            Item {
                Layout.fillWidth: panel.compact || panel.selection === null
                Layout.fillHeight: true
                Layout.preferredWidth: panel.compact ? 1 : 224
                visible: !panel.compact || !panel.showingDetails

                ListView {
                    id: resultsList

                    objectName: "packageResults"
                    anchors.fill: parent
                    clip: true
                    spacing: 1
                    model: panel.results
                    boundsBehavior: Flickable.StopAtBounds
                    onCurrentIndexChanged: Qt.callLater(revealSelection)
                    onHeightChanged: Qt.callLater(revealSelection)
                    ScrollBar.vertical: ScrollBar {}

                    function revealSelection() {
                        if (visible && currentIndex >= 0) {
                            forceLayout()
                            positionViewAtIndex(currentIndex, ListView.Contain)
                        }
                    }

                    delegate: RadioRow {
                        id: row

                        required property int index
                        required property var modelData
                        readonly property bool checkedPackage: panel.marked.includes(modelData.name)

                        width: resultsList.width
                        fontFamily: panel.fontFamily
                        text: modelData.name
                        trailing: checkedPackage ? "☑" : "☐"
                        implicitHeight: panel.compact ? 25 : 33
                        selected: resultsList.currentIndex === index
                        focusPolicy: Qt.NoFocus
                        Accessible.checkable: true
                        Accessible.checked: checkedPackage
                        Accessible.description: modelData.source
                        onClicked: {
                            if (selected)
                                panel.toggleMark()
                            else
                                resultsList.currentIndex = index
                            search.forceActiveFocus()
                        }
                    }
                }

                PackageLabel {
                    objectName: "packageEmpty"
                    anchors.centerIn: parent
                    visible: resultsList.count === 0
                    text: qsTr("Nenhum pacote encontrado")
                }
            }

            Rectangle {
                Layout.fillHeight: true
                implicitWidth: 1
                color: "#373140"
                visible: !panel.compact && panel.selection !== null
            }

            PanelScroll {
                id: details

                objectName: "packageDetails"
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: panel.selection !== null && (!panel.compact || panel.showingDetails)
                revealFocus: false

                body: ColumnLayout {
                    spacing: panel.compact ? 1 : 7

                    PackageLabel {
                        Layout.fillWidth: true
                        text: panel.selection?.name ?? ""
                        color: panel.foreground
                        font.weight: Font.Medium
                        font.pixelSize: panel.compact ? 14 : 18
                    }

                    PackageLabel {
                        Layout.fillWidth: true
                        text: panel.selection ? qsTr("%1 · %2 · %3").arg(panel.selection.source)
                            .arg(panel.selection.version).arg(panel.selection.license) : ""
                    }

                    PackageLabel {
                        Layout.fillWidth: true
                        objectName: "packageWarning"
                        visible: panel.selection?.official === false
                        text: panel.selection?.alternative
                            ? qsTr("Existe uma versão oficial: %1.").arg(panel.selection.alternative)
                            : qsTr("Pacote comunitário do AUR.")
                        color: "#e5bd87"
                        wrapMode: Text.WordWrap
                    }

                    PackageLabel {
                        Layout.fillWidth: true
                        text: panel.selection?.description ?? ""
                        wrapMode: Text.WordWrap
                        color: panel.foreground
                    }

                    PackageLabel {
                        Layout.fillWidth: true
                        text: panel.selection ? qsTr("Depende de: %1").arg(panel.selection.requires) : ""
                        wrapMode: Text.WordWrap
                    }

                    PackageLabel {
                        Layout.fillWidth: true
                        visible: Boolean(panel.selection?.conflicts)
                        text: panel.selection?.conflicts ? qsTr("Em conflito com: %1").arg(panel.selection.conflicts) : ""
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: "#373140"
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            PackageLabel {
                objectName: "packageFeedback"
                Layout.fillWidth: true
                text: panel.feedback || qsTr("Marcados: %1").arg(panel.marked.length)
                elide: Text.ElideRight
            }

            RadioRow {
                objectName: "packageDetailsButton"
                visible: panel.compact
                enabled: panel.selection !== null
                implicitHeight: panel.compact ? 26 : 30
                fontFamily: panel.fontFamily
                text: panel.showingDetails ? qsTr("Lista") : qsTr("Detalhes")
                onClicked: panel.toggleDetails()
                Keys.onReturnPressed: panel.toggleDetails()
            }

            RadioRow {
                objectName: "packageInstall"
                enabled: panel.marked.length > 0
                implicitHeight: panel.compact ? 26 : 30
                fontFamily: panel.fontFamily
                text: qsTr("Simular instalação")
                textColor: enabled ? "#cbb8f4" : "#8a8297"
                onClicked: panel.simulateInstall()
                Keys.onReturnPressed: panel.simulateInstall()
            }
        }
    }

    component PackageLabel: Text {
        color: panel.secondary
        font.family: panel.fontFamily
        font.pixelSize: panel.compact ? 11 : 13
    }
}
