pragma ComponentBehavior: Bound
import QtQuick
import QtCore
import Qt.labs.folderlistmodel

AppearanceGallery {
    id: picker

    property url wallpaper: ""
    property url selection: ""
    property url folder: StandardPaths.writableLocation(StandardPaths.HomeLocation)
    property bool browsing: false
    readonly property bool selectionReady: preview.status === Image.Ready
    signal wallpaperRequested(url source)

    readonly property var featured: [
        qsTr("Verde e ouro"), qsTr("Luz vertical"), qsTr("Azul e lilás"),
        qsTr("Horizonte quente"), qsTr("Luz violeta"), qsTr("Faixas coral")
    ].map((name, index) => {
        const source = artwork(index + 1)
        return { key: String(source), name, source, directory: false }
    })

    objectName: "wallpaperPicker"
    wallpaperMode: true
    entries: {
        if (browsing)
            return localEntries
        if (!appliedKey || featured.some(entry => entry.key === appliedKey))
            return featured
        return [{ key: appliedKey, name: qsTr("Papel atual"), source: wallpaper, directory: false }, ...featured]
    }
    appliedKey: String(wallpaper)
    actionText: choice?.directory ? qsTr("Abrir pasta")
        : choice?.key === appliedKey ? qsTr("Aplicado") : qsTr("Aplicar imagem")
    canApply: choice !== null && (choice.directory || (selectionReady && String(selection) !== appliedKey))
    emptyText: browsing && images.status === FolderListModel.Loading ? qsTr("Carregando…") : qsTr("Nenhum resultado")
    statusText: preview.status === Image.Error ? qsTr("Não foi possível abrir a imagem.")
        : browsing ? String(folder).replace(/^file:\/\//, "") : ""
    onChoiceChanged: selection = choice && !choice.directory ? choice.source : ""
    onActivated: {
        if (choice.directory)
            selectFile(choice.source, true)
        else
            applySelection()
    }

    function selectFile(file: url, directory: bool): void {
        if (directory) {
            browsing = true
            folder = file
            resetSearch()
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

    property var localEntries: []

    FolderListModel {
        id: images

        folder: picker.browsing ? picker.folder : ""
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp"]
        showDirsFirst: true
        sortField: FolderListModel.Name
        onStatusChanged: updateEntries()
        onCountChanged: updateEntries()
        onDataChanged: updateEntries()

        function updateEntries() {
            picker.localEntries = status === FolderListModel.Ready
                ? Array.from({ length: count }, (_, index) => {
                    const source = get(index, "fileUrl")
                    return { key: String(source), name: get(index, "fileName"), source,
                        directory: get(index, "fileIsDir") }
                }) : []
        }
    }

    Image {
        id: preview
        visible: false
        asynchronous: true
        sourceSize.width: 300
        sourceSize.height: 300
        source: picker.selection
    }

    headerAction: [
        RadioRow {
            visible: picker.browsing
            text: qsTr("Pasta acima")
            fontFamily: picker.fontFamily
            enabled: String(images.parentFolder) !== "" && images.parentFolder !== images.folder
            onClicked: picker.selectFile(images.parentFolder, true)
        },
        RadioRow {
            text: picker.browsing ? qsTr("Galeria") : qsTr("Pastas")
            fontFamily: picker.fontFamily
            onClicked: {
                picker.browsing = !picker.browsing
                picker.resetSearch()
            }
        }
    ]

    footerAction: RadioRow {
        text: qsTr("Usar cor do tema")
        fontFamily: picker.fontFamily
        onClicked: {
            picker.wallpaperRequested("")
            picker.close()
        }
    }
}
