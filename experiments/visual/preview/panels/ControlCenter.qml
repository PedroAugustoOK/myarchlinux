// Partial synthetic visual composition based on Minflair ControlCenterContent / QuickSettings.
// Pinned upstream revision and GPLv3 notices: experiments/visual/README.md.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
ColumnLayout {
    id: root
    property var widget
    required property QtObject state
    property bool animationsEnabled: true
    property int activePageIndex: 0
    // Finish page movement when animation policy changes mid-transition.
    onAnimationsEnabledChanged: if (!animationsEnabled) Qt.callLater(function() {
        if (!root.animationsEnabled) {
            main.x=Qt.binding(function(){ return root.activePageIndex===0 ? 0 : -quick.width })
            secondary.x=Qt.binding(function(){ return root.activePageIndex===0 ? quick.width : 0 })
        }
    })
    objectName: "controlCenter"
    spacing: 16; implicitWidth: Math.max(500, quick.implicitWidth)
    Item {
        id: quick; objectName: "quickSettings"; Layout.fillWidth: true
        implicitWidth: 500; implicitHeight: main.implicitHeight + (root.activePageIndex!==0 ? performance.implicitHeight+16 : 0)
        Layout.preferredHeight: implicitHeight; clip: true
        ColumnLayout {
            id: main; objectName: "quickSettingsMain"; width: quick.width; spacing: 16
            x: root.activePageIndex===0 ? 0 : -quick.width
            Behavior on x { enabled: root.animationsEnabled; NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
            GridLayout {
                Layout.fillWidth: true; columns: 2; rowSpacing: 14; columnSpacing: 14
                QuickTile { objectName: "wifiTile"; Layout.fillWidth: true; label: "Wi-Fi"; subtitle: root.state.wifi ? root.state.networkName : "Off"; symbol: "◉"; active: root.state.wifi; hasMenu: true; animationsEnabled: root.animationsEnabled
                    onToggleRequested: { root.state.wifi=!root.state.wifi; if (!root.state.wifi && root.activePageIndex===1) root.activePageIndex=0 }
                    onMenuRequested: root.activePageIndex=1
                }
                QuickTile { objectName: "bluetoothTile"; Layout.fillWidth: true; label: "Bluetooth"; subtitle: root.state.bluetooth ? "On" : "Off"; symbol: "ᛒ"; active: root.state.bluetooth; hasMenu: true; animationsEnabled: root.animationsEnabled
                    onToggleRequested: { root.state.bluetooth=!root.state.bluetooth; if (!root.state.bluetooth && root.activePageIndex===2) root.activePageIndex=0 }
                    onMenuRequested: root.activePageIndex=2
                }
            }
            GridLayout {
                Layout.fillWidth: true; columns: 2; rowSpacing: 14; columnSpacing: 14
                QuickTile { objectName: "nightTile"; Layout.fillWidth: true; label: "Night Light"; subtitle: active ? "On" : "Off"; symbol: "☾"; active: root.state.night; animationsEnabled: root.animationsEnabled; onToggleRequested: root.state.night=!root.state.night }
                QuickTile { objectName: "caffeineTile"; Layout.fillWidth: true; label: "Caffeine"; subtitle: active ? "On" : "Off"; symbol: "◷"; active: root.state.caffeine; animationsEnabled: root.animationsEnabled; onToggleRequested: root.state.caffeine=!root.state.caffeine }
                QuickTile { objectName: "gameTile"; Layout.fillWidth: true; label: "Game Mode"; subtitle: active ? "On" : "Off"; symbol: "✣"; active: root.state.game; animationsEnabled: root.animationsEnabled; onToggleRequested: root.state.game=!root.state.game }
                QuickTile { objectName: "batteryTile"; Layout.fillWidth: true; label: "Battery Limit"; subtitle: available ? (active ? "On" : "Off") : "Unavailable"; symbol: "▣"; available: root.state.batteryAvailable; active: root.state.battery; animationsEnabled: root.animationsEnabled; onToggleRequested: root.state.battery=!root.state.battery }
            }
            Rectangle {
                Layout.fillWidth: true; implicitHeight: sliders.implicitHeight+32; radius: 12; color: "#191420"
                ColumnLayout { id: sliders; anchors.fill: parent; anchors.margins: 16; spacing: 14
                    LabSlider { objectName: "brightnessSlider"; Layout.fillWidth: true; symbol: "☼"; value: root.state.brightness; onMoved: value=>root.state.brightness=value }
                    LabSlider { objectName: "volumeSlider"; Layout.fillWidth: true; symbol: "♫"; value: root.state.volume; muted: root.state.volumeMuted; onMoved: value=>{ root.state.volume=value; root.state.volumeMuted=false }; onMuteRequested: root.state.volumeMuted=!root.state.volumeMuted }
                    LabSlider { objectName: "micSlider"; Layout.fillWidth: true; symbol: "♩"; value: root.state.mic; muted: root.state.micMuted; onMoved: value=>{ root.state.mic=value; root.state.micMuted=false }; onMuteRequested: root.state.micMuted=!root.state.micMuted }
                }
            }
        }
        ColumnLayout {
            id: secondary; objectName: "secondaryPage"; width: quick.width; height: quick.height; spacing: 12
            x: root.activePageIndex===0 ? quick.width : 0
            Behavior on x { enabled: root.animationsEnabled; NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
            RowLayout { Layout.fillWidth: true
                Text { objectName: "backButton"; text: "‹"; font.pixelSize: 28; color: "#d1d1d1"; MouseArea { anchors.fill: parent; onClicked: root.activePageIndex=0 } }
                Text { Layout.fillWidth: true; text: root.activePageIndex===1 ? "Wi-Fi" : "Bluetooth"; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 16; font.bold: true }
                Text { objectName: "syntheticRefresh"; text: "↻"; color: "#a77ef5"; font.pixelSize: 20
                    MouseArea { anchors.fill: parent; onClicked: { if (root.activePageIndex===1) root.state.wifiScanning=!root.state.wifiScanning; else root.state.bluetoothScanning=!root.state.bluetoothScanning } }
                }
            }
            Text { text: root.activePageIndex===1 ? (root.state.wifiScanning ? "Searching networks…" : "Available networks") : (root.state.bluetoothScanning ? "Searching devices…" : "Devices"); color: "#aaa3b2"; font.family: "Geist"; font.pixelSize: 12 }
            Repeater { model: root.activePageIndex===1 ? ["Studio Network   •   Connected", "Workshop Guest", "Test Access Point"] : ["Studio Headphones   •   Connected", "Workshop Speaker   •   Paired", "Test Device   •   Available"]
                Rectangle { Layout.fillWidth: true; implicitHeight: 52; radius: 12; color: "#191420"
                    Text { anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.leftMargin: 16; text: modelData; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 12 }
                    MouseArea { anchors.fill: parent; onClicked: { if (root.activePageIndex===1) root.state.networkName=modelData.split("   •")[0]; else root.state.bluetoothDevice=modelData.split("   •")[0] } }
                }
            }
            Item { Layout.fillHeight: true }
        }
    }
    Rectangle {
        id: performance; objectName: "performanceWidget"; Layout.fillWidth: true; visible: root.activePageIndex===0
        implicitHeight: 82; radius: 12; color: "#191420"
        ColumnLayout { anchors.fill: parent; anchors.margins: 16; spacing: 5
            RowLayout { Layout.fillWidth: true
                Text { Layout.fillWidth: true; text: "Performance Mode"; color: "#d1d1d1"; font.family: "Geist"; font.pixelSize: 13; font.bold: true }
                ComboBox {
                    id: selector; objectName: "performanceSelect"; model: ["power-saver", "balanced", "performance"]
                    currentIndex: model.indexOf(root.state.performance); onActivated: index=>root.state.performance=model[index]
                    implicitWidth: 130; implicitHeight: 28
                    background: Rectangle { radius: 8; color: "#2d2638" }
                    contentItem: Text { leftPadding: 10; text: selector.displayText; color: "#d1d1d1"; verticalAlignment: Text.AlignVCenter; font.family: "Geist"; font.pixelSize: 11 }
                    indicator: Text { x: selector.width-width-10; y: (selector.height-height)/2; text: "⌄"; color: "#d1d1d1" }
                }
            }
            Text { text: root.state.performance === "power-saver" ? "Reduce power usage" : root.state.performance === "performance" ? "Prioritize performance" : "Balance performance and power"; color: "#aaa3b2"; font.family: "Geist"; font.pixelSize: 10 }
        }
    }
}
