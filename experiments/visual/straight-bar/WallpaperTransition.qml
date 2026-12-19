pragma ComponentBehavior: Bound
import QtQuick
import "appearance"

Item {
    id: wallpaper

    required property url source
    required property color backgroundColor
    property real pixelRatio: 1
    property bool suspendVideo: false
    property bool allowAudio: false
    property int transitionDuration: 280
    readonly property url displayedSource: currentFrame?.media ?? ""
    readonly property bool transitioning: fade.running
    readonly property var videoLoader: (pendingFrame?.video ? pendingFrame
        : currentFrame?.video ? currentFrame : null)?.player ?? null
    property Frame currentFrame: null
    property Frame pendingFrame: null
    signal loadFailed(bool video)

    onSourceChanged: Qt.callLater(stage)
    Connections {
        target: ShellStyle
        function onAnimationsEnabledChanged() {
            if (!ShellStyle.animationsEnabled && fade.running) {
                fade.stop()
                wallpaper.finish()
            }
        }
    }
    Component.onCompleted: Qt.callLater(stage)

    function stage(): void {
        if (fade.running)
            return
        if (pendingFrame && String(pendingFrame.media) === String(source))
            return
        if (pendingFrame) {
            pendingFrame.release()
            pendingFrame = null
        }
        if (currentFrame && String(displayedSource) === String(source))
            return
        const frame = currentFrame === first ? second : first
        pendingFrame = frame
        frame.z = 1
        frame.media = source
        frame.enabledMedia = true
        Qt.callLater(present)
    }

    function present(): void {
        const frame = pendingFrame
        if (!frame || String(frame.media) !== String(source) || fade.running)
            return
        if (frame.failed) {
            const video = frame.video
            pendingFrame = null
            frame.release()
            loadFailed(video)
        } else if (frame.ready && (!currentFrame || transitionDuration <= 0 || !ShellStyle.animationsEnabled)) {
            finish()
        } else if (frame.ready) {
            fade.start()
        }
    }

    function finish(): void {
        const previous = currentFrame
        currentFrame = pendingFrame
        pendingFrame = null
        currentFrame.opacity = 1
        if (previous)
            previous.release()
        currentFrame.z = 0
        if (String(displayedSource) !== String(source))
            Qt.callLater(stage)
    }

    NumberAnimation {
        id: fade
        target: wallpaper.pendingFrame
        property: "opacity"
        from: 0
        to: 1
        duration: wallpaper.transitionDuration
        easing.type: Easing.InOutQuad
        onFinished: wallpaper.finish()
    }

    Frame { id: first }
    Frame { id: second }

    component Frame: Rectangle {
        id: frame

        property bool enabledMedia: false
        property url media: ""
        readonly property bool video: /\.(mp4|m4v|mov|webm|mkv|avi)$/i.test(String(media))
        readonly property alias player: videoLoader
        readonly property bool ready: enabledMedia && (String(media) === "" || (video
            ? (videoLoader.item?.started ?? false) && (videoLoader.item?.hasVideo ?? false) && videoLoader.item.error === 0
            : image.status === Image.Ready))
        readonly property bool failed: enabledMedia && (video
            ? videoLoader.status === Loader.Error || (videoLoader.item?.error ?? 0) !== 0
            : image.status === Image.Error)

        anchors.fill: parent
        color: wallpaper.backgroundColor
        opacity: 0
        visible: enabledMedia
        onReadyChanged: Qt.callLater(wallpaper.present)
        onFailedChanged: {
            if (failed && frame === wallpaper.currentFrame)
                wallpaper.loadFailed(video)
            else
                Qt.callLater(wallpaper.present)
        }

        function release(): void {
            enabledMedia = false
            media = ""
            opacity = 0
            z = 0
        }

        Image {
            id: image
            anchors.fill: parent
            asynchronous: true
            autoTransform: true
            cache: false
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: Math.ceil(width * wallpaper.pixelRatio)
            sourceSize.height: Math.ceil(height * wallpaper.pixelRatio)
            source: frame.enabledMedia && !frame.video ? frame.media : ""
        }

        Loader {
            id: videoLoader
            anchors.fill: parent
            active: frame.enabledMedia && frame.video
            source: active ? Qt.resolvedUrl("VideoWallpaper.qml") : ""
            onLoaded: {
                item.wallpaperSource = Qt.binding(() => frame.media)
                item.suspended = Qt.binding(() => wallpaper.suspendVideo)
                item.audible = Qt.binding(() => wallpaper.allowAudio
                    && frame === (wallpaper.transitioning ? wallpaper.pendingFrame : wallpaper.currentFrame))
            }
        }
    }
}
