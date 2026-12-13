import argparse
import os
import subprocess
import tempfile
import time
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("--foot", required=True)
parser.add_argument("--baseline", default="/usr/bin/foot")
parser.add_argument("--labwc-root", required=True)
args = parser.parse_args()
with tempfile.TemporaryDirectory(prefix="foot-anim-frames-") as tmp:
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
        "MYARCH_FOOT_TEXT_MS": "500",
        "MYARCH_FOOT_SCROLL_MS": "500",
    }
    compositor = subprocess.Popen(
        [str(Path(args.labwc_root) / "usr/bin/labwc")],
        env=env,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    try:
        for _ in range(100):
            sockets = [p for p in runtime.glob("wayland-*") if p.is_socket()]
            if sockets:
                break
            time.sleep(0.05)
        else:
            raise RuntimeError("No Wayland socket")
        env["WAYLAND_DISPLAY"] = sockets[0].name

        def capture(name):
            file = base / name
            subprocess.run(["grim", str(file)], env=env, check=True)
            return subprocess.check_output(
                [
                    "ffmpeg",
                    "-loglevel",
                    "error",
                    "-i",
                    str(file),
                    "-f",
                    "rawvideo",
                    "-pix_fmt",
                    "rgb24",
                    "-",
                ]
            )

        trigger = base / "trigger"
        script = f"printf '\\033[?25l'; while [ ! -e '{trigger}' ]; do sleep .01; done; printf 'ANIMATED TEXT'; sleep 5"
        term = subprocess.Popen(
            [
                args.foot,
                "-T",
                "synthetic",
                "--window-size-chars",
                "70x15",
                "/bin/sh",
                "-c",
                script,
            ],
            env=env,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        try:
            time.sleep(1.2)
            before = capture("a.png")
            trigger.touch()
            time.sleep(0.10)
            middle = capture("b.png")
            time.sleep(0.65)
            after = capture("c.png")
            diff = lambda a, b: sum(x != y for x, y in zip(a, b))
            print(
                "text frame differences old-mid",
                diff(before, middle),
                "mid-final",
                diff(middle, after),
                "old-final",
                diff(before, after),
            )
            assert before != middle and middle != after and before != after
        finally:
            term.terminate()
            term.wait(timeout=3)
        term = subprocess.Popen(
            [
                args.foot,
                "-T",
                "synthetic",
                "-o",
                "key-bindings.scrollback-up-line=Control+Shift+Up",
                "--window-size-chars",
                "70x15",
                "/bin/sh",
                "-c",
                "printf '\\033[?25l'; seq 1 60; sleep 6",
            ],
            env=env,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        try:
            time.sleep(1.4)
            before = capture("d.png")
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
            )
            time.sleep(0.1)
            middle = capture("e.png")
            time.sleep(0.65)
            after = capture("f.png")
            print(
                "scroll frame differences old-mid",
                diff(before, middle),
                "mid-final",
                diff(middle, after),
                "old-final",
                diff(before, after),
            )
            assert before != middle and middle != after and before != after
        finally:
            term.terminate()
            term.wait(timeout=3)
    finally:
        compositor.terminate()
        compositor.wait(timeout=5)
