import QtQuick

QtObject {
    id: controller
    property bool active: false
    property string selectedId: ""
    property string pendingId: ""
    property var cache: ({})
    property var order: []
    property int revision: 0
    property int pendingRevision: 0
    readonly property int maxBytes: 8 * 1024 * 1024
    signal requested(string identifier)
    signal ready(var entry)
    signal failed()

    onActiveChanged: {
        if (!active) {
            cache = ({})
            order = []
            revision++
        } else {
            sync()
        }
    }
    onSelectedIdChanged: sync()

    function invalidate() {
        cache = ({})
        order = []
        revision++
        if (!pendingId) Qt.callLater(sync)
    }

    function sync() {
        if (!active || !selectedId) return
        if (cache[selectedId] !== undefined) {
            ready(cache[selectedId])
        } else if (!pendingId) {
            pendingId = selectedId
            pendingRevision = revision
            requested(pendingId)
        }
    }

    function complete(id, entry) {
        if (id !== pendingId) return
        pendingId = ""
        if (pendingRevision !== revision) {
            Qt.callLater(sync)
            return
        }
        if (active && entry && entry.id === id) {
            // Cache only images, and cap their encoded size and count.
            const size = entry.image ? entry.image.length : 0
            if (size > 0 && size <= maxBytes) {
                let next = Object.assign({}, cache)
                let keys = order.filter(key => key !== id)
                next[id] = entry
                keys.push(id)
                let total = keys.reduce((sum, key) => sum + next[key].image.length, 0)
                while (keys.length > 4 || total > maxBytes) {
                    const removed = keys.shift()
                    total -= next[removed].image.length
                    delete next[removed]
                }
                cache = next
                order = keys
            }
            if (selectedId === id) ready(entry)
        } else if (active && selectedId === id) {
            failed()
        }
        if (active && selectedId && selectedId !== id) sync()
    }
}
