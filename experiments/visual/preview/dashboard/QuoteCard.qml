// Synthetic text and partial visual based on Minflair QuoteWidget.qml.
import QtQuick
import QtQuick.Layouts
Rectangle {
    id: root
    objectName: "quoteCard"
    property int quoteIndex: 0
    property bool animationsEnabled: true
    property bool advancePending: false
    implicitWidth: 350; implicitHeight: layout.implicitHeight + 32
    radius: 12; color: "#17141d"; border.color: "#37313f"
    property var quotes: ["Small steps make meaningful progress.", "Build with care, and leave room to learn."]
    function advanceQuote() {
        advancePending = false
        quoteIndex = (quoteIndex + 1) % quotes.length
    }

    onAnimationsEnabledChanged: {
        if (!animationsEnabled && fade.running) {
            fade.stop()
            if (advancePending)
                advanceQuote()
            layout.opacity = 1
        }
    }

    SequentialAnimation {
        id: fade
        NumberAnimation { target: layout; property: "opacity"; to: 0; duration: 150 }
        ScriptAction { script: root.advanceQuote() }
        NumberAnimation { target: layout; property: "opacity"; to: 1; duration: 250; easing.type: Easing.OutQuad }
    }

    ColumnLayout { id: layout; objectName: "quoteContent"; anchors.fill: parent; anchors.margins: 16; spacing: 8
        TypewriterText { objectName: "quoteText"; Layout.fillWidth: true; text: "“" + root.quotes[root.quoteIndex % root.quotes.length] + "”"; animationsEnabled: root.animationsEnabled; customSize: 13; wrapMode: Text.WordWrap; font.italic: true; color: "#d1d1d1"; typeInterval: 20 }
        TypewriterText { Layout.alignment: Qt.AlignRight; text: "— A fictional maker"; animationsEnabled: root.animationsEnabled; customSize: 10; color: "#a77ef5"; typeInterval: 40 }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: {
            if (fade.running)
                return
            if (root.animationsEnabled) {
                root.advancePending = true
                fade.start()
            } else {
                root.advanceQuote()
            }
        }
    }
}
