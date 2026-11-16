// Modified Minflair TypewriterText.qml; see ../../README.md and LICENSE.
import QtQuick

Item {
    id: rootItem

    property bool animationsEnabled: true
    property string text: ""
    property int customSize: 12
    property font font
    property color color: "#d1d1d1"
    property int elide: Text.ElideRight
    property int wrapMode: Text.NoWrap
    property int horizontalAlignment: Text.AlignLeft
    property real lineHeight: 1
    property int typeInterval: 30
    property int _charCount: text.length
    property string _prevText: ""

    implicitWidth: hiddenText.implicitWidth
    implicitHeight: hiddenText.implicitHeight
    onAnimationsEnabledChanged: if (!animationsEnabled) { typeTimer.stop(); _charCount = text.length }
    onTextChanged: {
        if (text === _prevText)
            return ;

        _prevText = text;
        if (!animationsEnabled) { _charCount = text.length; return }
        _charCount = 0;
        typeTimer.restart();
    }

    Timer {
        id: typeTimer

        interval: rootItem.typeInterval
        repeat: true
        running: rootItem.animationsEnabled && rootItem._charCount < rootItem.text.length
        onTriggered: {
            rootItem._charCount++;
        }
    }

    Text {
        id: hiddenText

        width: rootItem.width
        text: rootItem.text
        font.pixelSize: rootItem.customSize
        font.weight: rootItem.font.weight
        font.bold: rootItem.font.bold
        font.italic: rootItem.font.italic
        font.family: "Geist"
        wrapMode: rootItem.wrapMode
        horizontalAlignment: rootItem.horizontalAlignment
        lineHeight: rootItem.lineHeight
        visible: false
    }

    Text {
        id: mainText

        anchors.fill: parent
        text: rootItem.text.substring(0, rootItem._charCount)
        font.pixelSize: rootItem.customSize
        font.weight: rootItem.font.weight
        font.bold: rootItem.font.bold
        font.italic: rootItem.font.italic
        font.family: "Geist"
        color: rootItem.color
        elide: rootItem.elide
        wrapMode: rootItem.wrapMode
        horizontalAlignment: rootItem.horizontalAlignment
        lineHeight: rootItem.lineHeight
    }

}
