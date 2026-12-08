pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtCore
import Qt.labs.folderlistmodel
import "appearance"

Popup {
    id: picker

    required property string fontFamily
    property url wallpaper: ""
    property url selection: ""
    property url folder: StandardPaths.writableLocation(StandardPaths.HomeLocation)
    readonly property bool selectionReady: preview.status === Image.Ready
    signal wallpaperRequested(url source)

    objectName: "wallpaperPicker"
    padding: 14
    focus: true
    closePolicy: Popup.CloseOnEscape
    onAboutToShow: selection = wallpaper
    onOpened: files.forceActiveFocus()
    background: PanelFrame {}

    function selectFile(file: url, directory: bool): void {
        if (directory) {
            folder = file
            files.currentIndex = 0
            files.positionViewAtBeginning()
        } else if (String(file).startsWith("file:")) {
            selection = file
        }
    }

    function applySelection(): void {
        if (selectionReady) {
            wallpaperRequested(selection)
            close()
        }
    }

    FolderListModel {
        id: images
        folder: picker.folder
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp"]
        showDirsFirst: true
        sortField: FolderListModel.Name
    }

    contentItem: ColumnLayout {
        spacing: 8

        Label {
            text: qsTr("Papéis de parede")
            font.family: picker.fontFamily
            font.pixelSize: 20
            color: DesktopTheme.colors.foreground
        }

        RowLayout {
            Layout.fillWidth: true

            RadioRow {
                text: qsTr("Pasta acima")
                fontFamily: picker.fontFamily
                enabled: String(images.parentFolder) !== "" && images.parentFolder !== images.folder
                onClicked: picker.selectFile(images.parentFolder, true)
            }

            Label {
                Layout.fillWidth: true
                elide: Text.ElideLeft
                text: String(picker.folder).replace(/^file:\/\//, "")
                font.family: picker.fontFamily
                color: DesktopTheme.colors.muted
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ListView {
                id: files
                objectName: "wallpaperFiles"
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: images
                Accessible.name: qsTr("Imagens e pastas")
                ScrollBar.vertical: ScrollBar {}

                function openCurrent(): void {
                    if (currentItem)
                        picker.selectFile(currentItem.fileUrl, currentItem.fileIsDir)
                }

                Keys.onReturnPressed: openCurrent()
                Keys.onEnterPressed: openCurrent()

                delegate: RadioRow {
                    required property int index
                    required property string fileName
                    required property url fileUrl
                    required property bool fileIsDir

                    width: files.width
                    text: fileName
                    trailing: fileIsDir ? "›" : ""
                    fontFamily: picker.fontFamily
                    selected: ListView.isCurrentItem
                    focusPolicy: Qt.NoFocus
                    onClicked: {
                        files.currentIndex = index
                        files.forceActiveFocus()
                        files.openCurrent()
                    }
                }
            }

            Image {
                id: preview
                Layout.preferredWidth: Math.min(172, picker.availableWidth * 0.36)
                Layout.fillHeight: true
                asynchronous: true
                sourceSize.width: 300
                sourceSize.height: 300
                fillMode: Image.PreserveAspectFit
                source: picker.selection
            }
        }

        Label {
            visible: preview.status === Image.Error
            text: qsTr("Não foi possível abrir a imagem.")
            font.family: picker.fontFamily
            color: DesktopTheme.colors.foreground
        }

        RowLayout {
            Layout.alignment: Qt.AlignRight

            RadioRow {
                text: qsTr("Usar cor do tema")
                fontFamily: picker.fontFamily
                onClicked: {
                    picker.wallpaperRequested("")
                    picker.close()
                }
            }

            RadioRow {
                objectName: "wallpaperApply"
                text: qsTr("Aplicar imagem")
                fontFamily: picker.fontFamily
                enabled: picker.selectionReady
                onClicked: picker.applySelection()
            }
        }
    }
}
