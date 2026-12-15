pragma ComponentBehavior: Bound
import QtQuick
import QtCore
import Qt.labs.folderlistmodel

AppearanceGallery {
    id: picker

    property url wallpaper: ""
    property url selection: ""
    property string pendingSelection: ""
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
    readonly property var thumbnailCandidates: visible
        ? (choice ? [choice, ...visibleChoices] : visibleChoices) : entries.slice(0, 6)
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
        const gallery = themeCollection ? collectionEntries : featured
        if (!appliedKey || gallery.some(entry => entry.key === appliedKey))
            return gallery
        return [{ key: appliedKey, previewKey: appliedKey, name: qsTr("Papel atual"), source: wallpaper, directory: false,
                  video: isVideo(wallpaper) }, ...gallery]
    }
    appliedKey: String(wallpaper)
    canApply: choice !== null
    emptyText: qsTr("Nenhum papel para este tema.")
    statusText: playbackError || (isVideo(selection) && videoPreview.status === Loader.Error
        ? qsTr("Reprodução de vídeo indisponível.") : isVideo(selection) && (videoPreview.item?.error ?? 0) !== 0
        ? qsTr("Não foi possível abrir o vídeo.") : preview.status === Image.Error ? qsTr("Não foi possível abrir a imagem.")
        : pendingSelection !== "" ? qsTr("Preparando papel de parede…") : "")
    onChoiceChanged: {
        const nextSource = choice?.source ?? ""
        if (String(selection) !== String(nextSource)) {
            pendingSelection = ""
            selection = nextSource
        }
    }
    onSelectionReadyChanged: if (selectionReady && pendingSelection !== "") Qt.callLater(confirmPending)
    onClosed: pendingSelection = ""
    onActivated: {
        if (choice.key === appliedKey)
            close()
        else if (selectionReady && (isVideo(selection) || String(preview.source) === String(selection)))
            applySelection()
        else {
            pendingSelection = String(selection)
            Qt.callLater(confirmPending)
        }
    }

    function selectFile(file: url, directory: bool): void {
        if (!directory && String(file).startsWith("file:")) {
            selection = file
        }
    }

    function applySelection(): void {
        if (selectionReady) {
            wallpaperRequested(selection)
            close()
        }
    }

    function confirmPending(): void {
        if (visible && selectionReady && pendingSelection !== "" && pendingSelection === String(selection)
                && (isVideo(selection) || String(preview.source) === pendingSelection))
            applySelection()
    }

    function imageEntries(folder): var {
        return folder.status === FolderListModel.Ready
            ? Array.from({length: folder.count}, (_, index) => {
                const source = folder.get(index, "fileUrl")
                const key = String(source)
                const previewKey = key + "\n" + folder.get(index, "fileModified").getTime() + "\n" + folder.get(index, "fileSize")
                return {key, previewKey, name: folder.get(index, "fileName"), source,
                    directory: false, video: picker.isVideo(source)}
            }) : []
    }

    FolderListModel {
        id: directoryImages
        folder: picker.themeCollection && (picker.wallpaperPreviews !== null || picker.visible) ? picker.directoryBackground : ""
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.mp4", "*.m4v", "*.mov", "*.webm", "*.mkv", "*.avi"]
        showDirs: false
        sortField: FolderListModel.Name
        onStatusChanged: updateEntries()
        onCountChanged: updateEntries()
        onDataChanged: updateEntries()
        function updateEntries() {
            picker.directoryEntries = picker.imageEntries(this)
        }
    }

    FolderListModel {
        id: omarchyImages
        folder: picker.themeCollection && (picker.wallpaperPreviews !== null || picker.visible) && picker.safeThemeId && picker.directoryTheme
            ? String(picker.omarchyRoot) + picker.safeThemeId : ""
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.mp4", "*.m4v", "*.mov", "*.webm", "*.mkv", "*.avi"]
        showDirs: false
        sortField: FolderListModel.Name
        onStatusChanged: updateEntries()
        onCountChanged: updateEntries()
        onDataChanged: updateEntries()
        function updateEntries() {
            picker.omarchyEntries = picker.imageEntries(this)
        }
    }

    FolderListModel {
        id: personalImages
        folder: picker.themeCollection && (picker.wallpaperPreviews !== null || picker.visible) && picker.safeThemeId
            ? String(picker.collectionRoot) + picker.safeThemeId : ""
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.mp4", "*.m4v", "*.mov", "*.webm", "*.mkv", "*.avi"]
        showDirs: false
        sortField: FolderListModel.Name
        onStatusChanged: updateEntries()
        onCountChanged: updateEntries()
        onDataChanged: updateEntries()
        function updateEntries() {
            picker.personalEntries = picker.imageEntries(this)
        }
    }

    FolderListModel {
        id: bundledImages
        folder: picker.themeCollection && (picker.wallpaperPreviews !== null || picker.visible) && picker.safeThemeId
            ? String(picker.bundledRoot) + picker.safeThemeId : ""
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.mp4", "*.m4v", "*.mov", "*.webm", "*.mkv", "*.avi"]
        showDirs: false
        sortField: FolderListModel.Name
        onStatusChanged: updateEntries()
        onCountChanged: updateEntries()
        onDataChanged: updateEntries()
        function updateEntries() {
            picker.bundledEntries = picker.imageEntries(this)
        }
    }

    Image {
        id: preview
        visible: false
        asynchronous: true
        autoTransform: true
        sourceSize.width: 380
        sourceSize.height: 380
        source: !picker.visible || picker.isVideo(picker.selection) ? ""
            : picker.pendingSelection === "" && picker.wallpaperPreviews !== null && picker.choice?.key === String(picker.selection)
                ? picker.wallpaperPreviews[picker.choice.previewKey] ?? "" : picker.selection
    }

    Loader {
        id: videoPreview
        active: picker.visible && picker.isVideo(picker.selection) && String(picker.selection).startsWith("file:")
        source: active ? Qt.resolvedUrl("VideoWallpaper.qml") : ""
        visible: false
        onLoaded: item.wallpaperSource = Qt.binding(() => picker.selection)
    }

}
