pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.folderlistmodel
import "WallpaperMedia.js" as Media

FolderListModel {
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

    function updateEntries(): void {
        entries = status === FolderListModel.Ready ? Array.from({length: count}, (_, index) => {
            const source = get(index, "fileUrl")
            const key = String(source)
            const modified = get(index, "fileModified")?.getTime() ?? 0
            const previewKey = key + "\n" + modified + "\n" + get(index, "fileSize")
            return {key, previewKey, name: get(index, "fileName"), source, directory: false, video: Media.isVideo(source)}
        }) : []
    }

    function refreshEmpty(): void {
        if (!entries.length && String(requestedFolder) !== "" && status !== FolderListModel.Loading) {
            refreshing = true
            Qt.callLater(() => listing.refreshing = false)
        }
    }
}
