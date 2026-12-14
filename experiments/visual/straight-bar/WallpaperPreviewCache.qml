pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: cache

    required property var candidates
    required property string themeId
    required property bool pickerOpen
    property var thumbnails: ({})
    property bool refreshVisible: false
    visible: false

    onCandidatesChanged: delay.restart()
    onThemeIdChanged: thumbnails = ({})
    onPickerOpenChanged: {
        if (pickerOpen) {
            refreshVisible = true
            delay.restart()
        }
    }
    Component.onCompleted: delay.restart()

    Timer {
        id: delay
        interval: cache.pickerOpen ? 45 : 180
        onTriggered: {
            if (worker.running)
                return
            const refresh = cache.refreshVisible
            cache.refreshVisible = false
            const batch = ({})
            const sources = []
            for (const entry of cache.candidates) {
                if (!entry.video && entry.previewKey && (refresh || !cache.thumbnails[entry.previewKey]) && !batch[entry.key]) {
                    batch[entry.key] = entry.previewKey
                    sources.push(entry.key)
                    if (sources.length === 12)
                        break
                }
            }
            if (!sources.length)
                return
            worker.batch = batch
            worker.command = ["/usr/bin/python3", Quickshell.shellDir + "/wallpaper_thumbnails.py", ...sources]
            worker.running = true
        }
    }

    Process {
        id: worker
        property var batch: ({})
        stdout: SplitParser {
            onRead: line => {
                try {
                    const result = JSON.parse(line)
                    const key = worker.batch[result.source]
                    if (key) {
                        const updated = Object.assign({}, cache.thumbnails)
                        updated[key] = result.thumbnail || result.source
                        cache.thumbnails = updated
                    }
                } catch (error) {}
            }
        }
        onExited: {
            // Keep the gallery usable if the helper or cache is unavailable.
            const fallback = Object.assign({}, cache.thumbnails)
            for (const [source, key] of Object.entries(batch)) {
                if (!fallback[key])
                    fallback[key] = source
            }
            cache.thumbnails = fallback
            delay.restart()
        }
    }
}
