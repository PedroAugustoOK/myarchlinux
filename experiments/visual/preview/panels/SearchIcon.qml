import QtQuick

// Project-drawn magnifier for the synthetic search fields; no external asset.
Item {
    id: root
    objectName: "searchIcon"
    property color color: "#aaa3b3"
    implicitWidth: 16; implicitHeight: 16
    width: implicitWidth; height: implicitHeight

    Rectangle {
        objectName: "searchIconLens"
        x: 2; y: 2; width: 9; height: 9; radius: width / 2
        color: "transparent"; border.color: root.color; border.width: 1.5
        antialiasing: true
    }
    Rectangle {
        objectName: "searchIconHandle"
        x: 9; y: 10; width: 5.5; height: 1.5; radius: height / 2
        color: root.color; rotation: 45; antialiasing: true
    }
}
