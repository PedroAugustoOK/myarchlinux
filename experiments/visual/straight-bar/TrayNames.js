.pragma library

function clean(value) {
    return String(value ?? "").replace(/[\u0000-\u001f\u007f-\u009f]/g, " ").replace(/\s+/g, " ").trim().slice(0, 120)
}

function stripSuffix(value) {
    return clean(value).replace(/(?:[_ .-](?:status[_ .-]?icon|tray[_ .-]?icon|indicator|tray))(?:[_ .-]\d+)?$/i, "")
}

function key(value) {
    return clean(value).toLowerCase().replace(/[^\p{L}\p{N}]/gu, "")
}

function displayName(item, applications) {
    const id = clean(item?.id)
    const title = clean(item?.title)
    // A nontechnical title supplied by the item can be more specific than its app.
    if (title && title !== id && stripSuffix(title) === title && !/[_]/.test(title))
        return title
    const stem = stripSuffix(id || title)
    const wanted = key(stem.split(".").pop())
    if (wanted && Array.isArray(applications)) {
        const matches = applications.filter(app => {
            const desktop = clean(app?.id).replace(/\.desktop$/i, "").split(".").pop()
            return [desktop, app?.name, app?.icon].some(candidate => key(candidate) === wanted)
        })
        const names = [...new Set(matches.map(app => clean(app.name)).filter(Boolean))]
        if (names.length === 1) return names[0]
    }
    const readable = stem.split(".").pop().replace(/[_-]+/g, " ").replace(/\s+/g, " ").trim()
    return readable || title || qsTr("Aplicativo")
}
