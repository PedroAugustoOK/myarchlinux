"""Exercise looping video and picker validation using a temporary media file."""
import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path
from string import Template

ROOT = Path(__file__).resolve().parents[1]
LAB = ROOT / "experiments/visual/straight-bar"
RUNNER = Path("/usr/lib/qt6/bin/qmltestrunner")


class VideoWallpaperTest(unittest.TestCase):
    def test_playback_and_invalid_selection(self):
        if not RUNNER.is_file() or not shutil.which("ffmpeg"):
            self.skipTest("Qt Quick Test and ffmpeg are required")
        with tempfile.TemporaryDirectory(prefix="myarch-video-test-") as directory:
            root = Path(directory)
            video = root / "fixture.mp4"
            result = subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i",
                                     "color=c=blue:s=64x64:r=10", "-t", "1", "-c:v", "mpeg4",
                                     "-y", str(video)], check=False, capture_output=True, text=True, timeout=20)
            if result.returncode:
                self.fail(result.stderr)
            audio_only = root / "audio-only.m4v"
            subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i", "anullsrc=r=44100:cl=mono",
                            "-t", "1", "-c:a", "aac", "-f", "mp4", str(audio_only)], check=True, timeout=15)
            test = Template('''import QtQuick
import QtTest
import QtMultimedia
import "$shell" as MyArch
TestCase {
    id: root
    name: "VideoWallpaper"
    when: windowShown
    width: 800; height: 600
    MyArch.WallpaperPicker { id: picker; parent: root; fontFamily: "sans"; iconFamily: "sans" }
    function test_valid_and_invalid_selection() {
        picker.open()
        tryCompare(picker, "opened", true)
        picker.selectFile("$video", false)
        tryCompare(picker, "selectionReady", true, 10000)
        picker.selectFile("$missing", false)
        tryVerify(() => picker.statusText !== "", 10000)
        compare(picker.selectionReady, false)
        picker.close()
    }
    function test_direct_video_selection() {
        const valid = "$video"
        picker.entries = [{key: valid, name: "video", source: valid, video: true}]
        let requested = ""
        picker.wallpaperRequested.connect(source => requested = String(source))
        picker.open()
        tryCompare(picker, "opened", true)
        picker.activateSelection()
        tryCompare(picker, "opened", false, 10000)
        compare(requested, valid)
    }
    function test_desktop_confirmation() {
        const valid = "$video"
        const gallery = createTemporaryObject(Qt.createComponent("$picker"), root, {
            parent: root, fontFamily: "sans", iconFamily: "sans", confirmOnDesktop: true,
            entries: [{key: valid, name: "video", source: valid, video: true}]
        })
        verify(gallery)
        let requested = "", cancelled = ""
        gallery.wallpaperRequested.connect(source => requested = String(source))
        gallery.wallpaperCancelled.connect(source => cancelled = String(source))
        gallery.open()
        tryCompare(gallery, "opened", true)
        gallery.activateSelection()
        compare(requested, valid)
        compare(gallery.opened, true)
        gallery.confirmPresentation("$missing", true)
        compare(gallery.opened, true)
        gallery.confirmPresentation(valid, false)
        compare(gallery.opened, true)
        gallery.activateSelection()
        gallery.close()
        tryCompare(gallery, "opened", false)
        compare(cancelled, valid)
        gallery.open()
        tryCompare(gallery, "opened", true)
        gallery.activateSelection()
        gallery.confirmPresentation(valid, true)
        tryCompare(gallery, "opened", false)
    }
    function test_looping_playback() {
        const c = Qt.createComponent("$player")
        compare(c.status, Component.Ready, c.errorString())
        const video = createTemporaryObject(c, root, {wallpaperSource: "$video"})
        verify(video)
        tryCompare(video, "playbackState", MediaPlayer.PlayingState, 10000)
        verify(video.muted)
        compare(video.loops, MediaPlayer.Infinite)
        tryVerify(() => video.position > 50, 5000)
        wait(1500)
        compare(video.playbackState, MediaPlayer.PlayingState)
        compare(video.error, MediaPlayer.NoError)
    }
    function test_one_shot_finishes() {
        const c = Qt.createComponent("$player")
        const video = createTemporaryObject(c, root, {wallpaperSource: "$video", oneShot: true})
        verify(video)
        let finished = false
        video.finished.connect(() => finished = true)
        tryVerify(() => finished, 10000)
    }
    function test_first_frame_while_suspended() {
        const c = Qt.createComponent("$player")
        const video = createTemporaryObject(c, root, {
            wallpaperSource: "$video", suspended: true, prepareWhileSuspended: true
        })
        verify(video)
        tryCompare(video, "frameReady", true, 5000)
        tryCompare(video, "playbackState", MediaPlayer.PausedState)
        verify(video.muted)
        video.suspended = false
        tryCompare(video, "playbackState", MediaPlayer.PlayingState)
    }
    function test_audio_only_is_rejected() {
        const c = Qt.createComponent("$player")
        const video = createTemporaryObject(c, root, {wallpaperSource: "$audio_only"})
        verify(video)
        tryCompare(video, "failed", true, 5000)
        compare(video.frameReady, false)
    }
    function test_video_transition() {
        const c = Qt.createComponent("$transition")
        compare(c.status, Component.Ready, c.errorString())
        const still = "$still"
        const movie = "$video"
        const display = createTemporaryObject(c, root, {
            width: 180, height: 140, source: still, backgroundColor: "black", transitionDuration: 400
        })
        verify(display)
        tryVerify(() => String(display.displayedSource) === still)
        display.source = movie
        tryCompare(display, "transitioning", true, 10000)
        compare(String(display.displayedSource), still)
        tryVerify(() => String(display.displayedSource) === movie)
        verify(display.videoLoader.item.muted)
        display.suspendVideo = true
        tryCompare(display.videoLoader.item, "playbackState", MediaPlayer.PausedState)
        display.source = still
        tryCompare(display, "transitioning", true)
        tryVerify(() => String(display.displayedSource) === still)
        compare(display.videoLoader, null)
    }
}
''').substitute(shell=LAB.as_uri(), video=video.as_uri(), missing=(root / "missing.mp4").as_uri(),
                   player=(LAB / "VideoWallpaper.qml").as_uri(), audio_only=audio_only.as_uri(),
                   picker=(LAB / "WallpaperPicker.qml").as_uri(),
                   transition=(LAB / "WallpaperTransition.qml").as_uri(),
                   still=(LAB.parent / "preview/wallpapers/synthetic-1.png").as_uri())
            (root / "tst_video.qml").write_text(test)
            env = {**os.environ, "HOME": directory, "XDG_CONFIG_HOME": str(root / "config"),
                   "XDG_CACHE_HOME": str(root / "cache"), "QT_QPA_PLATFORM": "offscreen",
                   "QT_QUICK_BACKEND": "software", "DBUS_SESSION_BUS_ADDRESS": "unix:path=/nonexistent"}
            run = subprocess.run([str(RUNNER), "-input", str(root)], env=env, check=False, text=True,
                                 capture_output=True, timeout=30)
            if "module \"QtMultimedia\" is not installed" in run.stdout + run.stderr:
                self.skipTest("QtMultimedia is not installed")
            self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
            self.assertIn("test_looping_playback()", run.stdout)
            self.assertNotRegex(run.stdout, r"\b(?:TypeError|ReferenceError|Binding loop)\b")


if __name__ == "__main__":
    unittest.main()
