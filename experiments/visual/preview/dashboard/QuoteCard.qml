// Modified from Minflair QuoteWidget.qml at d2d47d005932455ba5dadf82d7b7fec48c0d0ad6.
// Source and GPLv3 license: ../../README.md and ../../LICENSE. Synthetic text only.
import QtQuick
import QtQuick.Layouts
Rectangle {
    id: root
    objectName: "quoteCard"
    property int quoteIndex: 0
    property bool animationsEnabled: true
    property bool advancePending: false
    implicitWidth: 350; implicitHeight: layout.implicitHeight + 32
    radius: 12; color: "#17141d"
    border.color: activeFocus ? "#a77ef5" : "#37313f"
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: qsTr("Next quote")
    Accessible.onPressAction: requestAdvance()
    Keys.onPressed: event => {
        if ([Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter].includes(event.key)) {
            event.accepted = true
            if (!event.isAutoRepeat)
                requestAdvance()
        }
    }
    property var quotes: ["Small steps make meaningful progress.", "Build with care, and leave room to learn."]
    function advanceQuote() {
        advancePending = false
        quoteIndex = (quoteIndex + 1) % quotes.length
    }

    function requestAdvance() {
        if (fade.running)
            return
        if (animationsEnabled) {
            advancePending = true
            fade.start()
        } else {
            advanceQuote()
        }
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

    Text {
        objectName: "quoteOpeningMark"
        anchors.left: layout.left
        anchors.top: layout.top
        anchors.margins: -8
        text: "“"
        font.family: "Geist"
        font.pixelSize: 60
        font.bold: true
        color: Qt.rgba(180 / 255, 151 / 255, 234 / 255, 0.06)
    }
    ColumnLayout {
        id: layout
        objectName: "quoteContent"
        anchors.fill: parent
        anchors.margins: 16
        spacing: 8

        TypewriterText {
            objectName: "quoteText"
            Layout.fillWidth: true
            text: "“" + root.quotes[root.quoteIndex % root.quotes.length] + "”"
            animationsEnabled: root.animationsEnabled
            customSize: 13
            wrapMode: Text.WordWrap
            lineHeight: 1.2
            font.italic: true
            color: "#d1d1d1"
            opacity: clickArea.containsMouse ? 1 : 0.85
            typeInterval: 20
            Behavior on opacity {
                enabled: root.animationsEnabled
                NumberAnimation { duration: 150 }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Item { Layout.fillWidth: true }
            Rectangle {
                objectName: "quoteAuthorDivider"
                Layout.preferredWidth: 12
                Layout.preferredHeight: 1
                color: "#37313f"
            }
            TypewriterText {
                objectName: "quoteAuthor"
                Layout.alignment: Qt.AlignVCenter
                text: "A fictional maker"
                animationsEnabled: root.animationsEnabled
                customSize: 10
                color: Qt.rgba(209 / 255, 209 / 255, 209 / 255, 0.4)
                typeInterval: 40
            }
        }
    }
    MouseArea {
        id: clickArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.requestAdvance()
    }
}
