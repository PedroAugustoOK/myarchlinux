import argparse
import os
import shutil
import subprocess
import tempfile
import time
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("--foot-baseline", default="/usr/bin/foot")
parser.add_argument("--foot-prototype", required=True)
parser.add_argument("--labwc-root", required=True)
parser.add_argument("--artifacts", type=Path)
args = parser.parse_args()

with tempfile.TemporaryDirectory(prefix="myarch-foot-frames-") as tmp:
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
        shots = []
        for i, binary in enumerate([args.foot_baseline, args.foot_prototype]):
            terminal = subprocess.Popen(
                [
                    binary,
                    "-T",
                    "synthetic",
                    "-o",
                    "key-bindings.scrollback-up-line=Control+Shift+Up",
                    "--window-size-chars",
                    "70x15",
                    "/bin/sh",
                    "-c",
                    "printf '\\033[?25l'; seq 1 60; sleep 8",
                ],
                env=env,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            try:
                time.sleep(1.3)
                image = base / f"{i}.png"
                # Wait until the scrollback indicator proves the virtual key
                # reached the focused terminal. Its default foreground is bright4.
                for _ in range(5):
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
                        stderr=subprocess.PIPE,
                    )
                    time.sleep(0.4)
                    subprocess.run(["grim", str(image)], env=env, check=True)
                    raw = subprocess.check_output(
                        [
                            "ffmpeg",
                            "-loglevel",
                            "error",
                            "-i",
                            str(image),
                            "-f",
                            "rawvideo",
                            "-pix_fmt",
                            "rgb24",
                            "-",
                        ]
                    )
                    if raw.count(bytes.fromhex("5dc5f8")) >= 10:
                        break
                else:
                    raise RuntimeError(
                        "No scrollback indicator after virtual key events"
                    )
                shots.append(raw)
            finally:
                if terminal.poll() is None:
                    terminal.terminate()
                    terminal.wait(timeout=3)
            time.sleep(0.25)
        assert len(shots[0]) == len(shots[1])
        changed = sum(a != b for a, b in zip(*shots))
        print("Final rendered image byte differences", changed, "of", len(shots[0]))
        if changed and args.artifacts:
            args.artifacts.mkdir(parents=True, exist_ok=True)
            for index in range(2):
                shutil.copy(base / f"{index}.png", args.artifacts / f"{index}.png")
        assert changed == 0
    finally:
        compositor.terminate()
        compositor.wait(timeout=4)
