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
    property bool themeCollection: false
    property string themeId: ""
    property url collectionRoot: String(StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)) + "/myarchlinux/backgrounds/"
    property url omarchyRoot: String(StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)) + "/omarchy/backgrounds/"
    property url bundledRoot: Qt.resolvedUrl("appearance/backgrounds/")
    property url directoryBackground: ""
    property bool directoryTheme: false
    property string playbackError: ""
    readonly property string safeThemeId: /^[A-Za-z0-9_][A-Za-z0-9._+-]{0,63}$/.test(themeId) ? themeId : ""
    property var personalEntries: []
    property var bundledEntries: []
    property var directoryEntries: []
    property var omarchyEntries: []
    readonly property var collectionEntries: directoryEntries.concat(bundledEntries, omarchyEntries, personalEntries)
    readonly property bool selectionReady: isVideo(selection)
        ? (videoPreview.status === Loader.Ready && (videoPreview.item?.hasVideo ?? false)
           && (videoPreview.item?.error ?? 1) === 0) : preview.status === Image.Ready
    signal wallpaperRequested(url source)

    function isVideo(source: url): bool {
        return /\.(mp4|m4v|mov|webm|mkv|avi)$/i.test(String(source))
    }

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
        const gallery = themeCollection ? collectionEntries : featured
        if (!appliedKey || gallery.some(entry => entry.key === appliedKey))
            return gallery
        return [{ key: appliedKey, name: qsTr("Papel atual"), source: wallpaper, directory: false,
                  video: isVideo(wallpaper) }, ...gallery]
    }
    appliedKey: String(wallpaper)
    actionText: choice?.directory ? qsTr("Abrir pasta")
        : choice?.key === appliedKey ? qsTr("Aplicado") : qsTr("Aplicar imagem")
    canApply: choice !== null && (choice.directory || (selectionReady && String(selection) !== appliedKey))
    emptyText: browsing && images.status === FolderListModel.Loading ? qsTr("Carregando…")
        : themeCollection && !browsing && collectionEntries.length === 0 && !appliedKey
            ? qsTr("Nenhum papel para este tema. Use Pastas para escolher uma imagem.") : qsTr("Nenhum resultado")
    statusText: playbackError || (isVideo(selection) && videoPreview.status === Loader.Error
        ? qsTr("Reprodução de vídeo indisponível.") : isVideo(selection) && (videoPreview.item?.error ?? 0) !== 0
        ? qsTr("Não foi possível abrir o vídeo.") : preview.status === Image.Error ? qsTr("Não foi possível abrir a imagem.")
        : browsing ? String(folder).replace(/^file:\/\//, "") : "")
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
        id: directoryImages
        folder: picker.themeCollection && picker.visible ? picker.directoryBackground : ""
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.mp4", "*.m4v", "*.mov", "*.webm", "*.mkv", "*.avi"]
        showDirs: false
        sortField: FolderListModel.Name
        onStatusChanged: updateEntries()
        onCountChanged: updateEntries()
        onDataChanged: updateEntries()
        function updateEntries() {
            picker.directoryEntries = status === FolderListModel.Ready
                ? Array.from({length: count}, (_, index) => {
                    const source = get(index, "fileUrl")
                    return {key: String(source), name: get(index, "fileName"), source, directory: false, video: picker.isVideo(source)}
                }) : []
        }
    }

    FolderListModel {
        id: omarchyImages
        folder: picker.themeCollection && picker.visible && picker.safeThemeId && picker.directoryTheme
            ? String(picker.omarchyRoot) + picker.safeThemeId : ""
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.mp4", "*.m4v", "*.mov", "*.webm", "*.mkv", "*.avi"]
        showDirs: false
        sortField: FolderListModel.Name
        onStatusChanged: updateEntries()
        onCountChanged: updateEntries()
        onDataChanged: updateEntries()
        function updateEntries() {
            picker.omarchyEntries = status === FolderListModel.Ready
                ? Array.from({length: count}, (_, index) => {
                    const source = get(index, "fileUrl")
                    return {key: String(source), name: get(index, "fileName"), source, directory: false, video: picker.isVideo(source)}
                }) : []
        }
    }

    FolderListModel {
        id: personalImages
        folder: picker.themeCollection && picker.visible && picker.safeThemeId
            ? String(picker.collectionRoot) + picker.safeThemeId : ""
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.mp4", "*.m4v", "*.mov", "*.webm", "*.mkv", "*.avi"]
        showDirs: false
        sortField: FolderListModel.Name
        onStatusChanged: updateEntries()
        onCountChanged: updateEntries()
        onDataChanged: updateEntries()
        function updateEntries() {
            picker.personalEntries = status === FolderListModel.Ready
                ? Array.from({length: count}, (_, index) => {
                    const source = get(index, "fileUrl")
                    return {key: String(source), name: get(index, "fileName"), source, directory: false, video: picker.isVideo(source)}
                }) : []
        }
    }

    FolderListModel {
        id: bundledImages
        folder: picker.themeCollection && picker.visible && picker.safeThemeId
            ? String(picker.bundledRoot) + picker.safeThemeId : ""
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.mp4", "*.m4v", "*.mov", "*.webm", "*.mkv", "*.avi"]
        showDirs: false
        sortField: FolderListModel.Name
        onStatusChanged: updateEntries()
        onCountChanged: updateEntries()
        onDataChanged: updateEntries()
        function updateEntries() {
            picker.bundledEntries = status === FolderListModel.Ready
                ? Array.from({length: count}, (_, index) => {
                    const source = get(index, "fileUrl")
                    return {key: String(source), name: get(index, "fileName"), source, directory: false, video: picker.isVideo(source)}
                }) : []
        }
    }

    FolderListModel {
        id: images

        folder: picker.browsing ? picker.folder : ""
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.mp4", "*.m4v", "*.mov", "*.webm", "*.mkv", "*.avi"]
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
                        directory: get(index, "fileIsDir"), video: picker.isVideo(source) }
                }) : []
        }
    }

    Image {
        id: preview
        visible: false
        asynchronous: true
        sourceSize.width: 300
        sourceSize.height: 300
        source: picker.isVideo(picker.selection) ? "" : picker.selection
    }

    Loader {
        id: videoPreview
        active: picker.visible && picker.isVideo(picker.selection) && String(picker.selection).startsWith("file:")
        source: active ? Qt.resolvedUrl("VideoWallpaper.qml") : ""
        visible: false
        onLoaded: item.wallpaperSource = Qt.binding(() => picker.selection)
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
