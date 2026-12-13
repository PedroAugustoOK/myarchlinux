import argparse
import os
import subprocess
import tempfile
import time
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("--foot", required=True)
parser.add_argument("--labwc-root", required=True)
args = parser.parse_args()

with tempfile.TemporaryDirectory(prefix="myarch-foot-probe-") as tmp:
    base = Path(tmp)
    runtime = base / "run"
    runtime.mkdir(mode=0o700)
    env = {
        **os.environ,
        "HOME": tmp,
        "XDG_CONFIG_HOME": str(base / "config"),
        "XDG_RUNTIME_DIR": str(runtime),
        "LD_LIBRARY_PATH": str(Path(args.labwc_root) / "usr/lib"),
        "WLR_BACKENDS": "headless",
        "WLR_HEADLESS_OUTPUTS": "1",
        "WLR_RENDERER": "gles2",
        "WLR_RENDER_DRM_DEVICE": "/dev/dri/renderD128",
        "MYARCH_FOOT_TRACE": "1",
    }
    compositor = subprocess.Popen(
        [str(Path(args.labwc_root) / "usr/bin/labwc")],
        env=env,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    terminal = None
    try:
        for _ in range(100):
            paths = [p for p in runtime.glob("wayland-*") if p.is_socket()]
            if paths:
                break
            time.sleep(0.05)
        else:
            raise RuntimeError("No Wayland socket")
        env["WAYLAND_DISPLAY"] = paths[0].name
        with open(base / "foot.log", "w+") as log:
            terminal = subprocess.Popen(
                [
                    args.foot,
                    "-d",
                    "info",
                    "-o",
                    "key-bindings.scrollback-up-line=Control+Shift+Up",
                    "--window-size-chars",
                    "70x15",
                    "/bin/sh",
                    "-c",
                    'sleep 0.8; printf "synthetic text"; sleep 0.3; for n in $(seq 1 60); do echo "synthetic line $n"; sleep 0.01; done; sleep 0.8; echo "after burst"; sleep 5',
                ],
                env=env,
                stdout=subprocess.DEVNULL,
                stderr=log,
            )
            time.sleep(3.2)
            subprocess.run(
                [
                    "wtype",
                    "-M",
                    "ctrl",
                    "-M",
                    "shift",
                    "-k",
                    "Up",
                    "-m",
                    "shift",
                    "-m",
                    "ctrl",
                ],
                env=env,
                check=True,
                timeout=5,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.PIPE,
            )
            time.sleep(0.6)
            log.seek(0)
            content = log.read()
            scrolls = content.count("MYARCH_PROBE render-scroll")
            navigations = content.count("MYARCH_PROBE navigate-up")
            print(
                "Synthetic output scroll callbacks",
                scrolls,
                "keyboard scrollback requests",
                navigations,
                "output frames",
                content.count("MYARCH_PROBE timed frame kind=output"),
                "history frames",
                content.count("MYARCH_PROBE timed frame kind=history"),
                "text frames",
                content.count("MYARCH_PROBE text frame"),
            )
            assert (
                scrolls > 0
                and navigations > 0
                and "MYARCH_PROBE text frame" in content
                and "MYARCH_PROBE timed frame kind=output" in content
                and "MYARCH_PROBE timed frame kind=history" in content
            )
    finally:
        if terminal and terminal.poll() is None:
            terminal.terminate()
            terminal.wait(timeout=4)
        compositor.terminate()
        compositor.wait(timeout=4)
