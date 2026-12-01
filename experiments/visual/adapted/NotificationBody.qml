// Partial synthetic notification content based on Minflair NotificationDelegateContent.qml.
// GPLv3 provenance: ../README.md. Artwork uses the bundled synthetic image only.
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
Item {
    id: root
    property var notifData: ({})
    property string fontFamily: "Geist"
    readonly property bool artworkRequested: !!root.notifData.artwork
    readonly property int artworkSize: 42
    objectName: "notificationBody"
    function polishContent() {
        contentRow.ensurePolished()
        texts.ensurePolished()
    }
    // The visible text determines the required height at its actual allocated width.
    implicitHeight: Math.max(artworkRequested ? artworkSize : 24,
        (app.visible ? app.implicitHeight : 0) +
        (title.visible ? title.implicitHeight : 0) +
        (message.visible ? message.implicitHeight : 0))
    RowLayout {
        id: contentRow
        anchors.fill: parent; spacing: 12
        Canvas {
            readonly property bool critical: !!root.notifData.critical
            objectName: "notificationIcon"
            visible: !root.artworkRequested
            Layout.alignment: Qt.AlignTop | Qt.AlignLeft
            Layout.topMargin: 2
            Layout.preferredWidth: 16
            Layout.preferredHeight: 16
            onCriticalChanged: requestPaint()
            onPaint: {
                const c = getContext("2d")
                c.reset()
                c.clearRect(0, 0, width, height)
                c.strokeStyle = "#a77ef5"
                c.lineWidth = 1.5
                c.lineCap = "round"
                c.lineJoin = "round"
                c.beginPath()
                if (critical) {
                    c.moveTo(8, 2)
                    c.lineTo(14.5, 13.5)
                    c.lineTo(1.5, 13.5)
                    c.closePath()
                    c.moveTo(8, 6.5)
                    c.lineTo(8, 9)
                    c.moveTo(8, 11)
                    c.lineTo(8, 11.1)
                } else {
                    c.arc(8, 8, 6, 0, 2 * Math.PI)
                    c.moveTo(8, 5)
                    c.lineTo(8, 5.1)
                    c.moveTo(8, 7.5)
                    c.lineTo(8, 11)
                }
                c.stroke()
            }
        }
        Loader {
            objectName: "notificationArtwork"
            active: root.artworkRequested
            visible: active
            Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
            Layout.preferredWidth: root.artworkSize
            Layout.preferredHeight: root.artworkSize
            sourceComponent: Item {
                id: artwork
                readonly property bool software: GraphicsInfo.api === GraphicsInfo.Software

                Rectangle {
                    objectName: "notificationArtworkFallback"
                    anchors.fill: parent
                    radius: 8
                    visible: !image.visible
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#765091" }
                        GradientStop { position: 1; color: "#30243e" }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: "✦"
                        color: "#d1d1d1"
                        font.pixelSize: 16
                    }
                }
                Image {
                    id: image
                    objectName: "notificationArtworkImage"
                    anchors.fill: parent
                    source: artwork.software ? "" : Qt.resolvedUrl("../preview/wallpapers/synthetic-2.png")
                    sourceSize: Qt.size(width, height)
                    fillMode: Image.PreserveAspectCrop
                    horizontalAlignment: Image.AlignLeft
                    visible: status === Image.Ready
                    layer.enabled: visible
                    layer.effect: MultiEffect {
                        maskEnabled: true
                        maskThresholdMin: 0.5
                        maskSpreadAtMin: 1
                        maskSource: ShaderEffectSource {
                            visible: false
                            hideSource: true
                            smooth: true
                            sourceItem: Rectangle {
                                width: image.width
                                height: image.height
                                radius: 8
                                antialiasing: true
                                color: "white"
                            }
                        }
                    }
                }
            }
        }
        ColumnLayout {
            id: texts; Layout.fillWidth: true; Layout.alignment: Qt.AlignVCenter; spacing: 0
            Text { id: app; objectName: "notificationApp"; Layout.fillWidth: true; Layout.preferredHeight: implicitHeight; text: root.notifData.app || ""; color: "#90899a"; font.family: root.fontFamily; font.pixelSize: 9; maximumLineCount: 1; elide: Text.ElideRight; visible: text!=="" }
            Text { id: title; objectName: "notificationTitle"; Layout.fillWidth: true; Layout.preferredHeight: implicitHeight; text: root.notifData.title || ""; color: "#d1d1d1"; font.family: root.fontFamily; font.pixelSize: 12; font.weight: Font.DemiBold; maximumLineCount: 1; elide: Text.ElideRight; wrapMode: Text.Wrap; visible: text!=="" }
            Text { id: message; objectName: "notificationMessage"; Layout.fillWidth: true; Layout.preferredHeight: implicitHeight; text: root.notifData.body || ""; color: Qt.rgba(0.82,0.82,0.82,0.4); font.family: root.fontFamily; font.pixelSize: 10; maximumLineCount: 2; elide: Text.ElideRight; wrapMode: Text.Wrap; visible: text!=="" }
        }
    }
}
