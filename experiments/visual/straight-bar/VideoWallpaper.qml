import QtQuick
import QtMultimedia

Video {
    id: video
    property url wallpaperSource: ""
    property bool audible: false
    property bool suspended: false
    property bool oneShot: false
    property bool started: false
    signal playbackError(string message)
    signal finished()
    source: wallpaperSource
    autoPlay: !suspended
    loops: oneShot ? 1 : MediaPlayer.Infinite
    muted: !audible
    fillMode: VideoOutput.PreserveAspectCrop
    onPlaying: started = true
    onStopped: {
        if (oneShot && started) {
            started = false
            finished()
        }
    }
    onErrorOccurred: (error, errorString) => {
        playbackError(errorString)
        if (oneShot) finished()
    }
    onWallpaperSourceChanged: {
        started = false
        if (wallpaperSource !== "" && !suspended)
            Qt.callLater(() => { if (!suspended && wallpaperSource !== "") play() })
    }
    onSuspendedChanged: {
        if (suspended) pause()
        else if (wallpaperSource !== "") play()
    }
}
