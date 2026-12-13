"""Exercise looping video and picker validation using a temporary media file."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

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
                                     "-y", str(video)], capture_output=True, text=True, timeout=20)
            if result.returncode:
                self.fail(result.stderr)
            test = '''import QtQuick
import QtTest
import QtMultimedia
import "file:%s" as MyArch
TestCase {
    id: root
    name: "VideoWallpaper"
    when: windowShown
    width: 800; height: 600
    MyArch.WallpaperPicker { id: picker; parent: root; fontFamily: "sans"; iconFamily: "sans" }
    function test_valid_and_invalid_selection() {
        picker.open()
        tryCompare(picker, "opened", true)
        picker.selectFile("%s", false)
        tryCompare(picker, "selectionReady", true, 10000)
        picker.selectFile("%s", false)
        tryVerify(() => picker.statusText !== "", 10000)
        compare(picker.selectionReady, false)
        picker.close()
    }
    function test_direct_video_selection() {
        const valid = "%s"
        picker.entries = [{key: valid, name: "video", source: valid, video: true}]
        let requested = ""
        picker.wallpaperRequested.connect(source => requested = String(source))
        picker.open()
        tryCompare(picker, "opened", true)
        picker.activateSelection()
        tryCompare(picker, "opened", false, 10000)
        compare(requested, valid)
    }
    function test_looping_playback() {
        const c = Qt.createComponent("%s")
        compare(c.status, Component.Ready, c.errorString())
        const video = createTemporaryObject(c, root, {wallpaperSource: "%s"})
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
        const c = Qt.createComponent("%s")
        const video = createTemporaryObject(c, root, {wallpaperSource: "%s", oneShot: true})
        verify(video)
        let finished = false
        video.finished.connect(() => finished = true)
        tryVerify(() => finished, 10000)
    }
}
''' % (LAB, video.as_uri(), (root / "missing.mp4").as_uri(), video.as_uri(),
       (LAB / "VideoWallpaper.qml").as_uri(), video.as_uri(),
       (LAB / "VideoWallpaper.qml").as_uri(), video.as_uri())
            (root / "tst_video.qml").write_text(test)
            env = {**os.environ, "HOME": directory, "XDG_CONFIG_HOME": str(root / "config"),
                   "XDG_CACHE_HOME": str(root / "cache"), "QT_QPA_PLATFORM": "offscreen",
                   "QT_QUICK_BACKEND": "software", "DBUS_SESSION_BUS_ADDRESS": "unix:path=/nonexistent"}
            run = subprocess.run([str(RUNNER), "-input", str(root)], env=env, text=True,
                                 capture_output=True, timeout=30)
            if "module \"QtMultimedia\" is not installed" in run.stdout + run.stderr:
                self.skipTest("QtMultimedia is not installed")
            self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
            self.assertIn("test_looping_playback()", run.stdout)
            self.assertNotRegex(run.stdout, r"\b(?:TypeError|ReferenceError|Binding loop)\b")


if __name__ == "__main__":
    unittest.main()
