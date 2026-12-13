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

with tempfile.TemporaryDirectory(prefix="mp-") as tmp:
    root = Path(tmp)
    run = root / "run"
    run.mkdir(mode=0o700)
    source = Path(__file__).resolve().parent
    xml = source / "protocols/wlr-virtual-pointer-unstable-v1.xml"
    subprocess.run(
        ["wayland-scanner", "client-header", str(xml), str(root / "virtual.h")],
        check=True,
    )
    subprocess.run(
        ["wayland-scanner", "private-code", str(xml), str(root / "virtual.c")],
        check=True,
    )
    subprocess.run(
        [
            "cc",
            "-Wall",
            "-Wextra",
            "-I",
            str(root),
            "-o",
            str(root / "probe"),
            str(source / "foot_timed_pointer.c"),
            str(root / "virtual.c"),
            "-lwayland-client",
        ],
        check=True,
    )

    env = {
        **os.environ,
        "HOME": tmp,
        "XDG_CONFIG_HOME": str(root / "config"),
        "XDG_RUNTIME_DIR": str(run),
        "LD_LIBRARY_PATH": str(Path(args.labwc_root) / "usr/lib"),
        "WLR_BACKENDS": "headless",
        "WLR_HEADLESS_OUTPUTS": "1",
        "WLR_RENDERER": "gles2",
        "WLR_RENDER_DRM_DEVICE": "/dev/dri/renderD128",
        "MYARCH_FOOT_TRACE": "1",
    }
    lab = subprocess.Popen(
        [str(Path(args.labwc_root) / "usr/bin/labwc")],
        env=env,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    foot = None
    try:
        for _ in range(100):
            sockets = [p for p in run.glob("wayland-*") if p.is_socket()]
            if sockets:
                break
            time.sleep(0.05)
        else:
            raise RuntimeError("No private socket")
        env["WAYLAND_DISPLAY"] = sockets[0].name
        with open(root / "log", "w+") as log:
            foot = subprocess.Popen(
                [
                    args.foot,
                    "-d",
                    "info",
                    "--window-size-chars",
                    "70x15",
                    "/bin/sh",
                    "-c",
                    "printf 'SYNTHETIC_SELECTION\n'; sleep 8",
                ],
                env=env,
                stdout=subprocess.DEVNULL,
                stderr=log,
            )
            time.sleep(1.4)
            subprocess.run([str(root / "probe")], env=env, check=True, timeout=5)
            paste = subprocess.run(
                ["wl-paste", "--primary", "--no-newline"],
                env=env,
                capture_output=True,
                timeout=3,
                check=True,
            ).stdout
            print("Primary selection matches synthetic text:", b"SYNTHETIC" in paste)
            assert b"SYNTHETIC" in paste
            foot.terminate()
            foot.wait(timeout=4)
            foot = subprocess.Popen(
                [
                    args.foot,
                    "-d",
                    "info",
                    "--window-size-chars",
                    "70x15",
                    "/bin/sh",
                    "-c",
                    "seq 1 60; sleep 8",
                ],
                env=env,
                stdout=subprocess.DEVNULL,
                stderr=log,
            )
            time.sleep(1.4)
            subprocess.run(
                [str(root / "probe"), "scroll"], env=env, check=True, timeout=5
            )
            time.sleep(0.3)
            log.seek(0)
            content = log.read()
            print(
                "Mouse wheel reached scrollback:", "MYARCH_PROBE navigate-up" in content
            )
            assert "MYARCH_PROBE navigate-up" in content
    finally:
        if foot and foot.poll() is None:
            foot.terminate()
            foot.wait(timeout=4)
        lab.terminate()
        lab.wait(timeout=4)
