"""Run the fixture-based straight-bar Qt suite without desktop services."""

from pathlib import Path
import tempfile
import unittest

from qt_runner import RUNNER, run_qt_tests


ROOT = Path(__file__).resolve().parents[1]
QML_TESTS = ROOT / "experiments" / "visual" / "straight-bar" / "tests"


class StraightBarPreviewTest(unittest.TestCase):
    def run_preview(self, source, heading):
        if not RUNNER.is_file():
            self.skipTest("Qt 6 qmltestrunner unavailable")

        with tempfile.TemporaryDirectory(prefix="myarch-straight-bar-") as directory:
            home = Path(directory)
            runtime = home / "runtime"
            runtime.mkdir(mode=0o700)
            unavailable_bus = f"unix:path={runtime / 'no-bus'}"
            environment = {
                "PATH": "/usr/bin:/bin",
                "LANG": "C.UTF-8",
                "HOME": str(home),
                "XDG_CONFIG_HOME": str(home / "config"),
                "XDG_DATA_HOME": str(home / "data"),
                "XDG_CACHE_HOME": str(home / "cache"),
                "XDG_RUNTIME_DIR": str(runtime),
                "DBUS_SESSION_BUS_ADDRESS": unavailable_bus,
                "DBUS_SYSTEM_BUS_ADDRESS": unavailable_bus,
                "QT_QPA_PLATFORM": "offscreen",
                "QT_QUICK_BACKEND": "software",
                "QT_SCALE_FACTOR": "1",
            }
            result = run_qt_tests(
                [str(RUNNER), "-input", str(source)],
                cwd=ROOT,
                env=environment,
                timeout=55,
                heading=heading,
            )

        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertNotRegex(result.stdout, r"\b(?:TypeError|ReferenceError|Binding loop)\b")
        return result.stdout

    def test_offscreen_preview(self):
        output = self.run_preview(QML_TESTS, "Straight-bar Qt Quick Test output")
        self.assertIn("PASS   : qmltestrunner::StraightBarStyle::test_preview(wide)", output)

    def test_surface_matrix(self):
        output = self.run_preview(QML_TESTS / "SurfaceMatrix.qml", "Straight-bar surface matrix output")
        self.assertIn("StraightBarSurfaceMatrix::test_surfaces(veredas-dark-320-r12)", output)
