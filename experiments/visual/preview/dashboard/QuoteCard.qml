// Synthetic text and partial visual based on Minflair QuoteWidget.qml.
import QtQuick
import QtQuick.Layouts
Rectangle {
    id: root
    objectName: "quoteCard"
    property int quoteIndex: 0
    property bool animationsEnabled: true
    implicitWidth: 350; implicitHeight: layout.implicitHeight + 32
    radius: 12; color: "#17141d"; border.color: "#37313f"
    property var quotes: ["Small steps make meaningful progress.", "Build with care, and leave room to learn."]
    ColumnLayout { id: layout; anchors.fill: parent; anchors.margins: 16; spacing: 8
        TypewriterText { objectName: "quoteText"; Layout.fillWidth: true; text: "“" + root.quotes[root.quoteIndex % root.quotes.length] + "”"; animationsEnabled: root.animationsEnabled; customSize: 13; wrapMode: Text.WordWrap; font.italic: true; color: "#d1d1d1"; typeInterval: 20 }
        TypewriterText { Layout.alignment: Qt.AlignRight; text: "— A fictional maker"; animationsEnabled: root.animationsEnabled; customSize: 10; color: "#a77ef5"; typeInterval: 40 }
    }
    MouseArea { anchors.fill: parent; onClicked: root.quoteIndex=(root.quoteIndex+1)%root.quotes.length }
}
