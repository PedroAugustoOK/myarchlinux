pragma ComponentBehavior: Bound
import QtQuick
import QtCore
import Qt.labs.folderlistmodel

AppearanceGallery {
    id: picker

    property url wallpaper: ""
    property url selection: ""
    property string pendingSelection: ""
    property string applyingSelection: ""
    property bool confirmOnDesktop: false
    property bool themeCollection: false
    property string themeId: ""
    property url collectionRoot: String(StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)) + "/myarchlinux/backgrounds/"
    property url omarchyRoot: String(StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)) + "/omarchy/backgrounds/"
    property url bundledRoot: Qt.resolvedUrl("appearance/backgrounds/")
    property url directoryBackground: ""
    property bool directoryTheme: false
    property string playbackError: ""
    readonly property string safeThemeId: /^[A-Za-z0-9_][A-Za-z0-9._+-]{0,63}$/.test(themeId) ? themeId : ""
    readonly property var collectionEntries: {
        const seen = new Set()
        return directoryImages.entries.concat(bundledImages.entries, omarchyImages.entries, personalImages.entries)
            .filter(entry => {
                if (seen.has(entry.key))
                    return false
                seen.add(entry.key)
                return true
            })
    }
    readonly property var thumbnailCandidates: visible
        ? (choice ? [choice, ...visibleChoices] : visibleChoices) : entries.slice(0, 6)
    readonly property bool selectionReady: isVideo(selection)
        ? (videoPreview.item?.frameReady ?? false) : preview.status === Image.Ready
    signal wallpaperRequested(url source)
    signal wallpaperCancelled(string source)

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
    statusText: applyingSelection !== "" ? qsTr("Preparando papel de parede…")
        : videoPreview.status === Loader.Error ? qsTr("Reprodução de vídeo indisponível.")
        : (videoPreview.item?.failure ?? "") || (preview.status === Image.Error
            ? qsTr("Não foi possível abrir a imagem.") : pendingSelection !== ""
            ? qsTr("Preparando papel de parede…") : playbackError)
    onChoiceChanged: {
        const nextSource = choice?.source ?? ""
        if (String(selection) !== String(nextSource)) {
            pendingSelection = ""
            selection = nextSource
        }
    }
    onSelectionReadyChanged: if (selectionReady && pendingSelection !== "") Qt.callLater(confirmPending)
    onOpened: {
        for (const folder of [directoryImages, bundledImages, omarchyImages, personalImages])
            folder.refreshEmpty()
    }
    onClosed: {
        pendingSelection = ""
        const cancelled = applyingSelection
        applyingSelection = ""
        if (cancelled)
            wallpaperCancelled(cancelled)
    }
    onActivated: {
        if (choice.key === appliedKey && !playbackError) {
            close()
        } else if (confirmOnDesktop) {
            if (applyingSelection !== String(selection)) {
                applyingSelection = String(selection)
                wallpaperRequested(selection)
            }
        } else if (selectionReady && (isVideo(selection) || String(preview.source) === String(selection))) {
            applySelection()
        } else {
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

    function confirmPresentation(source: string, success: bool): void {
        if (applyingSelection !== source)
            return
        applyingSelection = ""
        if (success)
            close()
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
                const modified = folder.get(index, "fileModified")?.getTime() ?? 0
                const previewKey = key + "\n" + modified + "\n" + folder.get(index, "fileSize")
                return {key, previewKey, name: folder.get(index, "fileName"), source,
                    directory: false, video: picker.isVideo(source)}
            }) : []
    }

    component WallpaperFolder: FolderListModel {
        id: listing
        property var entries: []
        property url requestedFolder: ""
        property bool refreshing: false
        folder: refreshing ? "" : requestedFolder
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.mp4", "*.m4v", "*.mov", "*.webm", "*.mkv", "*.avi"]
        showDirs: false
        sortField: FolderListModel.Name
        onFolderChanged: entries = []
        onStatusChanged: updateEntries()
        onCountChanged: updateEntries()
        onDataChanged: updateEntries()
        function updateEntries() {
            entries = picker.imageEntries(listing)
        }
        function refreshEmpty(): void {
            if (!entries.length && String(requestedFolder) !== "" && status !== FolderListModel.Loading) {
                refreshing = true
                Qt.callLater(() => listing.refreshing = false)
            }
        }
    }

    readonly property bool loadCollections: themeCollection && (wallpaperPreviews !== null || visible)

    WallpaperFolder {
        id: directoryImages
        requestedFolder: picker.loadCollections ? picker.directoryBackground : ""
    }

    WallpaperFolder {
        id: omarchyImages
        requestedFolder: picker.loadCollections && picker.safeThemeId && picker.directoryTheme
            ? String(picker.omarchyRoot) + picker.safeThemeId : ""
    }

    WallpaperFolder {
        id: personalImages
        requestedFolder: picker.loadCollections && picker.safeThemeId ? String(picker.collectionRoot) + picker.safeThemeId : ""
    }

    WallpaperFolder {
        id: bundledImages
        requestedFolder: picker.loadCollections && picker.safeThemeId ? String(picker.bundledRoot) + picker.safeThemeId : ""
    }

    Image {
        id: preview
        visible: false
        asynchronous: true
        autoTransform: true
        sourceSize.width: 380
        sourceSize.height: 380
        source: picker.confirmOnDesktop || !picker.visible || picker.isVideo(picker.selection) ? "" : picker.selection
    }

    Loader {
        id: videoPreview
        active: !picker.confirmOnDesktop && picker.visible && picker.isVideo(picker.selection) && String(picker.selection).startsWith("file:")
        source: active ? Qt.resolvedUrl("VideoWallpaper.qml") : ""
        visible: false
        onLoaded: {
            item.suspended = true
            item.prepareWhileSuspended = true
            item.wallpaperSource = Qt.binding(() => picker.selection)
        }
    }

}
