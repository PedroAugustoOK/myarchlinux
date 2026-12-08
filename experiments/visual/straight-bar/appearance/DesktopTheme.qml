pragma Singleton
import QtQuick

QtObject {
    property string current: "lavender"
    readonly property var names: [
        { key: "lavender", label: qsTr("Lavanda") },
        { key: "slate", label: qsTr("Ardósia") },
        { key: "sand", label: qsTr("Areia") }
    ]
    readonly property var palettes: ({
        lavender: {
            bar: "#15161a", barText: "#e4e3e8", barAccent: "#b39aff",
            desktop: "#2c323d", frame: "#1d1b25", border: "#51485f",
            foreground: "#e9e1f1", muted: "#b2a8bf", accent: "#cbb8f4",
            tile: "#292633", raised: "#383045", selected: "#393047", divider: "#373140"
        },
        slate: {
            bar: "#111a22", barText: "#e1eef8", barAccent: "#84c8ff",
            desktop: "#253644", frame: "#17232e", border: "#486275",
            foreground: "#e3f0fa", muted: "#a5bdcd", accent: "#9bd3ff",
            tile: "#223341", raised: "#2e4658", selected: "#30495e", divider: "#384f60"
        },
        sand: {
            bar: "#211b17", barText: "#f3e9dc", barAccent: "#f2bb86",
            desktop: "#40342b", frame: "#2a211b", border: "#6b5140",
            foreground: "#f7eadb", muted: "#cdb69f", accent: "#f1c398",
            tile: "#3a2d23", raised: "#49382b", selected: "#4e392b", divider: "#594435"
        }
    })
    readonly property var colors: palettes[current] ?? palettes.lavender
}
