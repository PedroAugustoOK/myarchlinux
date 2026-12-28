pragma ComponentBehavior: Bound
import QtQuick
import "appearance"
import "WallpaperMedia.js" as Media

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
    signal loadFailed(bool video, string media)
    signal presented(url media)

    onSourceChanged: Qt.callLater(stage)
    Connections {
        target: ShellStyle
        function onAnimationsEnabledChanged() {
            if (!ShellStyle.animationsEnabled && fade.running) {
                fade.stop()
                wallpaper.present()
            }
        }
    }
    Component.onCompleted: Qt.callLater(stage)

    function stage(): void {
        if (pendingFrame && String(pendingFrame.media) === String(source))
            return
        if (fade.running)
            fade.stop()
        if (pendingFrame) {
            loadDeadline.stop()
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
        loadDeadline.restart()
        Qt.callLater(present)
    }

    function present(): void {
        const frame = pendingFrame
        if (!frame)
            return
        if (frame.failed) {
            rejectPending()
        } else if (frame.ready && !fade.running && String(frame.media) === String(source)) {
            loadDeadline.stop()
            if (!currentFrame || transitionDuration <= 0 || !ShellStyle.animationsEnabled)
                finish()
            else
                fade.start()
        }
    }

    function rejectPending(): void {
        const frame = pendingFrame
        if (!frame)
            return
        loadDeadline.stop()
        fade.stop()
        const media = String(frame.media)
        const isVideo = frame.video
        pendingFrame = null
        frame.release()
        if (media === String(source))
            loadFailed(isVideo, media)
        else
            Qt.callLater(stage)
    }

    function finish(): void {
        if (!pendingFrame || String(pendingFrame.media) !== String(source)) {
            stage()
            return
        }
        const previous = currentFrame
        currentFrame = pendingFrame
        pendingFrame = null
        currentFrame.opacity = 1
        if (previous)
            previous.release()
        currentFrame.z = 0
        presented(displayedSource)
        if (String(displayedSource) !== String(source))
            Qt.callLater(stage)
    }

    Timer {
        id: loadDeadline
        interval: 10000
        onTriggered: wallpaper.rejectPending()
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
        readonly property bool video: Media.isVideo(media)
        readonly property alias player: videoLoader
        readonly property bool ready: enabledMedia && (String(media) === "" || (video
            ? (videoLoader.item?.frameReady ?? false)
            : image.status === Image.Ready))
        readonly property bool failed: enabledMedia && (video
            ? videoLoader.status === Loader.Error || (videoLoader.item?.failed ?? false)
            : image.status === Image.Error)

        anchors.fill: parent
        color: wallpaper.backgroundColor
        opacity: 0
        visible: enabledMedia
        onReadyChanged: Qt.callLater(wallpaper.present)
        onFailedChanged: {
            if (failed && frame === wallpaper.currentFrame)
                wallpaper.loadFailed(video, String(media))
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
                item.prepareWhileSuspended = true
                item.audible = Qt.binding(() => wallpaper.allowAudio && !wallpaper.transitioning
                    && frame === wallpaper.currentFrame)
            }
        }
    }
}
