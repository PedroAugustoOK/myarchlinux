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
with tempfile.TemporaryDirectory(prefix="myarch-foot-nvim-") as tmp:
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
        for i, binary in enumerate([args.baseline, args.foot]):
            output = base / f"check{i}.txt"
            terminal = subprocess.Popen(
                [
                    binary,
                    "-T",
                    "nvim synthetic",
                    "nvim",
                    "-u",
                    "NONE",
                    "-i",
                    "NONE",
                    "-n",
                    str(output),
                ],
                env=env,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            try:
                time.sleep(1.5)
                subprocess.run(
                    ["wtype", "iSynthetic clipboard and editor test"],
                    env=env,
                    check=True,
                    timeout=5,
                    stderr=subprocess.PIPE,
                )
                subprocess.run(
                    ["wtype", "-k", "Escape", ":wq", "-k", "Return"],
                    env=env,
                    check=True,
                    timeout=5,
                    stderr=subprocess.PIPE,
                )
                terminal.wait(timeout=6)
                assert output.read_text() == "Synthetic clipboard and editor test\n"
                print(("baseline", "timed prototype")[i], "Neovim edit and save passed")
            finally:
                if terminal.poll() is None:
                    terminal.terminate()
                    terminal.wait(timeout=3)
            time.sleep(0.3)
    finally:
        compositor.terminate()
        compositor.wait(timeout=4)
