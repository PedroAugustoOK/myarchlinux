pragma ComponentBehavior: Bound
import QtQuick
import QtMultimedia

Item {
    id: video

    property url wallpaperSource: ""
    property bool audible: false
    property bool suspended: false
    property bool prepareWhileSuspended: false
    property bool oneShot: false
    property bool started: false
    property bool completed: false
    property string failure: ""
    readonly property bool failed: failure !== ""
    readonly property bool frameReady: started && !failed
    readonly property alias error: player.error
    readonly property alias hasVideo: player.hasVideo
    readonly property alias loops: player.loops
    readonly property alias position: player.position
    readonly property alias playbackState: player.playbackState
    readonly property alias muted: audio.muted
    signal playbackError(string message)
    signal finished()

    function updatePlayback(): void {
        if (String(wallpaperSource) === "" || failed || completed)
            return
        if (suspended && (started || !prepareWhileSuspended)) {
            startup.stop()
            if (player.playbackState === MediaPlayer.PlayingState)
                player.pause()
        } else {
            if (!started && !startup.running)
                startup.start()
            if (player.playbackState !== MediaPlayer.PlayingState)
                player.play()
        }
    }

    function fail(message: string): void {
        if (failed)
            return
        startup.stop()
        failure = message || qsTr("Não foi possível reproduzir o vídeo.")
        player.stop()
        playbackError(failure)
    }

    onWallpaperSourceChanged: {
        startup.stop()
        started = false
        completed = false
        failure = ""
        output.clearOutput()
        Qt.callLater(updatePlayback)
    }
    onSuspendedChanged: Qt.callLater(updatePlayback)
    onPrepareWhileSuspendedChanged: Qt.callLater(updatePlayback)
    Component.onCompleted: Qt.callLater(updatePlayback)

    Timer {
        id: startup
        interval: 8000
        onTriggered: video.fail(qsTr("O vídeo demorou para carregar."))
    }

    MediaPlayer {
        id: player
        source: video.wallpaperSource
        loops: video.oneShot ? 1 : MediaPlayer.Infinite
        videoOutput: output
        audioOutput: AudioOutput {
            id: audio
            muted: !video.audible || video.suspended || !video.frameReady
        }
        onErrorOccurred: (_, message) => {
            if (String(video.wallpaperSource) !== "")
                video.fail(message)
        }
        onMediaStatusChanged: {
            if (mediaStatus === MediaPlayer.LoadedMedia || mediaStatus === MediaPlayer.BufferedMedia) {
                if (!hasVideo)
                    video.fail(qsTr("O arquivo não contém imagem de vídeo."))
            } else if (mediaStatus === MediaPlayer.EndOfMedia && video.oneShot && video.frameReady && !video.completed) {
                video.completed = true
                video.finished()
            }
        }
    }

    VideoOutput {
        id: output
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
        endOfStreamPolicy: VideoOutput.KeepLastFrame
    }

    Connections {
        target: output.videoSink
        enabled: !video.started && !video.failed
        function onVideoSizeChanged() {
            // The sink obtains its size from the first decoded frame.
            if (target.videoSize.width > 0 && target.videoSize.height > 0 && String(video.wallpaperSource) !== "") {
                startup.stop()
                video.started = true
                Qt.callLater(video.updatePlayback)
            }
        }
    }
}
