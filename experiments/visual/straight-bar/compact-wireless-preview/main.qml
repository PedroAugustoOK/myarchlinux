import QtQuick
import QtQuick.Window
import QtQuick.Layouts

// Static, synthetic design proposal; no services or personal data.
Window {
    id: window
    width: 760; height: 420; visible: true
    title: "MyArch — prévia compacta"
    color: "#523d50"
    Rectangle { anchors.fill: parent; color: "#523d50"; z: -1 }
    FontLoader { id: plex; source: "../fonts/IBMPlexSans-Regular.ttf" }
    FontLoader { id: symbols; source: "../fonts/MaterialSymbolsRounded-Bar.ttf" }
    Rectangle {
        x: 10; y: 10; width: parent.width - 20; height: 30
        color: "#291c30"; border.color: "#e9a4cf"; border.width: 2
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: "1   2   3   4   5"; color: "#e9a4cf"; font.family: plex.name; font.pixelSize: 12 }
        Text { anchors.centerIn: parent; text: "Sexta-feira   19:58"; color: "#e9a4cf"; font.family: plex.name; font.pixelSize: 12 }
        Text { anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; text: "Wi-Fi    Bluetooth"; color: "#e9a4cf"; font.family: plex.name; font.pixelSize: 12 }
    }
    component Label: Text {
        color: "#e9d9e8"; font.family: plex.name; font.pixelSize: 14
        elide: Text.ElideRight
    }
    component Icon: Text { color: "#eba5d0"; font.family: symbols.name; font.pixelSize: 19 }
    component Toggle: Rectangle {
        implicitWidth: 38; implicitHeight: 20; color: "#eba5d0"
        Rectangle { width: 12; height: 12; color: "#291c30"; anchors.right: parent.right; anchors.rightMargin: 4; anchors.verticalCenter: parent.verticalCenter }
    }
    component RowItem: Rectangle {
        id: row
        property string glyph: ""
        property string label: ""
        property string detail: ""
        property string trailing: ""
        property bool selected: false
        implicitHeight: detail ? 46 : 38
        color: selected ? "#573a54" : "transparent"
        RowLayout {
            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; spacing: 8
            Icon { text: row.glyph; visible: row.glyph !== "" }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 0
                Label { Layout.fillWidth: true; text: row.label }
                Label { visible: text !== ""; Layout.fillWidth: true; text: row.detail; color: "#bd9bb7"; font.pixelSize: 11 }
            }
            Label { text: row.trailing; color: "#e9a4cf"; font.pixelSize: 12 }
        }
    }
    component Panel: Rectangle {
        id: panel
        default property alias contents: body.data
        property string heading
        property string glyph
        width: 320; height: body.implicitHeight + 32
        color: "#291c2b"; border.color: "#e9a4cf"; border.width: 2
        ColumnLayout {
            id: body
            x: 16; y: 16; width: parent.width - 32; spacing: 8
            RowLayout {
                Layout.fillWidth: true; spacing: 8
                Icon { text: panel.glyph }
                Label { Layout.fillWidth: true; text: panel.heading; font.pixelSize: 17; font.weight: Font.Medium }
                Toggle {}
            }
        }
    }
    Panel {
        x: 45; y: 55; heading: "Wi-Fi"; glyph: "\ue63e"
        RowItem { Layout.fillWidth: true; glyph: "\ue63e"; label: "Rede Exemplo"; trailing: "conectado"; selected: true }
        Label { Layout.fillWidth: true; text: "Redes"; color: "#d5a8ca"; font.pixelSize: 12 }
        Label { Layout.fillWidth: true; text: "Nenhuma outra rede disponível."; color: "#bd9bb7"; font.pixelSize: 11 }
        RowItem { Layout.fillWidth: true; label: "Conectar à rede oculta"; trailing: "+" }
    }
    Panel {
        x: 395; y: 55; heading: "Bluetooth"; glyph: "\ue1a7"
        Label { Layout.fillWidth: true; text: "Conectados"; color: "#d5a8ca"; font.pixelSize: 12 }
        RowItem { Layout.fillWidth: true; glyph: "\uf01f"; label: "Fones de ouvido"; detail: "Conectado • bateria 82%"; selected: true }
        Label { Layout.fillWidth: true; text: "Dispositivos salvos"; color: "#d5a8ca"; font.pixelSize: 12 }
        RowItem { Layout.fillWidth: true; glyph: "\ue312"; label: "Teclado"; detail: "Pareado"; trailing: "›" }
    }
    Label { x: 45; y: 376; text: "Prévia ilustrativa • dados fictícios • painéis de 320 px"; color: "#e6c4df"; font.pixelSize: 12 }
}
