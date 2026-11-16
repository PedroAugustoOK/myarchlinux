import QtQuick
// Synthetic fixed workspace indicators; no compositor connection.
Item {
    property bool compact: true
    property color bgColor: "transparent"
    property int containerPadding: 0
    property int dotSpacing: 5
    implicitWidth: dots.width; implicitHeight: 6
    Row {
        id: dots; spacing: parent.dotSpacing
        Repeater { model: 3; Rectangle { width: index === 0 ? 18 : 6; height: 6; radius: 3; color: index === 0 ? "#a77ef5" : "#77717f" } }
    }
}
