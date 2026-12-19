pragma Singleton
import QtQuick
import "ThemeCatalog.js" as ThemeCatalog

QtObject {
    id: theme
    // Effective compositor frame geometry, refreshed by the live shell.
    property int windowBorder: 2
    property int compositorRadius: 0
    property string cornerStyle: ""
    readonly property int roundedRadius: 12
    readonly property int windowRadius: cornerStyle === "rounded" ? roundedRadius
        : cornerStyle === "sharp" ? 0 : compositorRadius
    property string current: "oraculo-dark"
    property var customThemes: []
    property var directoryThemes: []
    readonly property var allThemes: ThemeCatalog.data.themes.map(entry =>
        directoryThemes.find(item => item.bundled && item.id === entry.id) ?? entry)
    readonly property string mode: current.endsWith("-light") ? "light" : "dark"
    readonly property string family: current.replace(/-(light|dark)$/, "")
    readonly property var names: allThemes.map(entry => ({
        key: entry.id, label: entry.name, artwork: entry.artwork, preview: entry.preview ?? "",
        backgroundDir: entry.backgroundDir ?? "", compatibility: entry.compatibility ?? []
    }))
    readonly property var palettes: {
        const result = {}
        for (const entry of allThemes)
            result[entry.id] = entry.colors
        return result
    }
    readonly property var colors: palettes[current] ?? palettes["oraculo-dark"]

    function loadDirectories(entries: var): bool {
        if (!Array.isArray(entries) || entries.length > 512) return false
        const seen = new Set(ThemeCatalog.data.themes.concat(customThemes).map(entry => entry.id))
        const builtins = new Set(ThemeCatalog.data.themes.map(entry => entry.id))
        const icons = ["Colloid", "MyArch-Colloid-Purple-Catppuccin", "MyArch-Colloid-Purple-Dracula",
                       "MyArch-Colloid-Teal-Everforest", "MyArch-Colloid-Yellow-Nord", "MyArch-Colloid-Pink-Catppuccin"]
        const required = ["bar", "barText", "barAccent", "desktop", "frame", "border", "foreground",
                          "muted", "accent", "tile", "raised", "selected", "divider", "success", "warning", "error"]
        const isColor = value => typeof value === "string" && /^#[0-9a-fA-F]{6}$/.test(value)
        const accepted = []
        for (const entry of entries) {
            if (!entry || typeof entry.id !== "string" || !/^[A-Za-z0-9_][A-Za-z0-9._+-]{0,63}$/.test(entry.id)) continue
            const bundled = entry.bundled === true && builtins.has(entry.id)
            if (seen.has(entry.id) && !bundled) continue
            if (typeof entry.name !== "string" || !entry.colors || !icons.includes(entry.colors.iconTheme)
                    || !required.every(key => isColor(entry.colors[key])) || !Array.isArray(entry.colors.ansi)
                    || entry.colors.ansi.length !== 16 || !entry.colors.ansi.every(isColor)) return false
            seen.add(entry.id)
            accepted.push(entry)
        }
        directoryThemes = JSON.parse(JSON.stringify(accepted))
        return true
    }

    // User catalogs are data only. Validate the complete catalog before
    // replacing the previously accepted set; built-in IDs cannot be shadowed.
    function loadCustom(text: string): bool {
        if (!text) {
            customThemes = []
            return true
        }
        try {
            if (text.length > 262144)
                return false
            const data = JSON.parse(text)
            if (data.version !== 1 || !Array.isArray(data.themes) || data.themes.length > 64)
                return false
            const required = ["bar", "barText", "barAccent", "desktop", "frame", "border",
                              "foreground", "muted", "accent", "tile", "raised", "selected", "divider", "success", "warning", "error"]
            const icons = ["Colloid", "MyArch-Colloid-Purple-Catppuccin", "MyArch-Colloid-Purple-Dracula",
                           "MyArch-Colloid-Teal-Everforest", "MyArch-Colloid-Yellow-Nord", "MyArch-Colloid-Pink-Catppuccin"]
            const seen = new Set(ThemeCatalog.data.themes.map(entry => entry.id))
            const color = value => typeof value === "string" && /^#[0-9a-fA-F]{6}$/.test(value)
            for (const entry of data.themes) {
                if (!entry || typeof entry.id !== "string" || !/^[a-z0-9-]{1,64}$/.test(entry.id)
                        || seen.has(entry.id) || typeof entry.name !== "string" || !entry.name.trim()
                        || entry.name.length > 80 || !Number.isInteger(entry.artwork)
                        || entry.artwork < 1 || entry.artwork > 6 || !entry.colors
                        || !icons.includes(entry.colors.iconTheme)
                        || !Array.isArray(entry.colors.ansi) || entry.colors.ansi.length !== 16
                        || !entry.colors.ansi.every(color) || !required.every(key => color(entry.colors[key])))
                    return false
                seen.add(entry.id)
            }
            customThemes = data.themes
            return true
        } catch (error) {
            return false
        }
    }
}
