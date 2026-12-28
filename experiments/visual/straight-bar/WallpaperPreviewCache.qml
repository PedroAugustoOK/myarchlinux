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
    property int generation: 0
    visible: false

    onCandidatesChanged: delay.restart()
    onThemeIdChanged: {
        ++generation
        thumbnails = ({})
        delay.restart()
    }
    onPickerOpenChanged: {
        if (pickerOpen) {
            refreshVisible = true
            delay.restart()
        }
    }
    Component.onCompleted: delay.restart()

    function remember(key: string, source: string): void {
        const updated = Object.assign({}, thumbnails)
        delete updated[key]
        updated[key] = source
        const keys = Object.keys(updated)
        for (let index = 0; index < keys.length - 256; ++index)
            delete updated[keys[index]]
        thumbnails = updated
    }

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
                if (entry.previewKey && (refresh || !(entry.previewKey in cache.thumbnails)) && !batch[entry.key]) {
                    batch[entry.key] = entry
                    sources.push(entry.key)
                    if (sources.length === 6)
                        break
                }
            }
            if (!sources.length)
                return
            worker.batch = batch
            worker.generation = cache.generation
            worker.received = ({})
            worker.command = ["/usr/bin/python3", Quickshell.shellDir + "/wallpaper_thumbnails.py", ...sources]
            worker.running = true
        }
    }

    Process {
        id: worker
        property var batch: ({})
        property int generation: 0
        property var received: ({})
        stdout: SplitParser {
            onRead: line => {
                if (worker.generation !== cache.generation)
                    return
                try {
                    const result = JSON.parse(line)
                    const entry = worker.batch[result.source]
                    if (entry) {
                        worker.received[result.source] = true
                        cache.remember(entry.previewKey, result.thumbnail || (entry.video ? "" : entry.key))
                    }
                } catch (error) {}
            }
        }
        onExited: {
            // Keep the gallery usable if the helper or cache is unavailable.
            if (generation === cache.generation) {
                for (const entry of Object.values(batch)) {
                    if (!received[entry.key])
                        cache.remember(entry.previewKey, entry.video ? "" : entry.key)
                }
            }
            batch = ({})
            delay.restart()
        }
    }
}
