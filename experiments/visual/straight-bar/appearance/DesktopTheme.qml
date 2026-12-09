pragma Singleton
import QtQuick

QtObject {
    property string current: "lavender"
    readonly property var names: [
        { key: "lavender", label: qsTr("Lavanda"), artwork: 5 },
        { key: "amethyst", label: qsTr("Ametista"), artwork: 3 },
        { key: "aurora", label: qsTr("Aurora"), artwork: 1 },
        { key: "sand", label: qsTr("Areia"), artwork: 4 },
        { key: "slate", label: qsTr("Ardósia"), artwork: 2 },
        { key: "coral", label: qsTr("Coral"), artwork: 6 }
    ]
    readonly property var palettes: ({
        lavender: {
            bar: "#15161a", barText: "#e4e3e8", barAccent: "#b39aff",
            desktop: "#2c323d", frame: "#1d1b25", border: "#51485f",
            foreground: "#e9e1f1", muted: "#b2a8bf", accent: "#cbb8f4",
            tile: "#292633", raised: "#383045", selected: "#393047", divider: "#373140",
            iconTheme: "MyArch-Colloid-Purple-Catppuccin"
        },
        amethyst: {
            bar: "#252036", barText: "#e9d8fa", barAccent: "#d4b0f5",
            desktop: "#393045", frame: "#241f32", border: "#614b75",
            foreground: "#f0e2fa", muted: "#c7b3d5", accent: "#d4b0f5",
            tile: "#31283e", raised: "#403050", selected: "#49365c", divider: "#493c57",
            iconTheme: "MyArch-Colloid-Purple-Dracula"
        },
        aurora: {
            bar: "#142822", barText: "#d0eae0", barAccent: "#89d7b5",
            desktop: "#234339", frame: "#1a2f28", border: "#456d5d",
            foreground: "#e1f1e9", muted: "#adcbbb", accent: "#89d7b5",
            tile: "#223d33", raised: "#2c4a3e", selected: "#305648", divider: "#39584b",
            iconTheme: "MyArch-Colloid-Teal-Everforest"
        },
        coral: {
            bar: "#281d33", barText: "#f1dcea", barAccent: "#efa4cd",
            desktop: "#574056", frame: "#301f30", border: "#75516d",
            foreground: "#f5e6ef", muted: "#d3aec6", accent: "#efa4cd",
            tile: "#3e2b3d", raised: "#4d344a", selected: "#583951", divider: "#594157",
            iconTheme: "MyArch-Colloid-Pink-Catppuccin"
        },
        slate: {
            bar: "#111a22", barText: "#e1eef8", barAccent: "#84c8ff",
            desktop: "#253644", frame: "#17232e", border: "#486275",
            foreground: "#e3f0fa", muted: "#a5bdcd", accent: "#9bd3ff",
            tile: "#223341", raised: "#2e4658", selected: "#30495e", divider: "#384f60",
            iconTheme: "Colloid"
        },
        sand: {
            bar: "#211b17", barText: "#f3e9dc", barAccent: "#f2bb86",
            desktop: "#40342b", frame: "#2a211b", border: "#6b5140",
            foreground: "#f7eadb", muted: "#cdb69f", accent: "#f1c398",
            tile: "#3a2d23", raised: "#49382b", selected: "#4e392b", divider: "#594435",
            iconTheme: "MyArch-Colloid-Yellow-Nord"
        }
    })
    readonly property var colors: palettes[current] ?? palettes.lavender
}
