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
with tempfile.TemporaryDirectory(prefix="myarch-foot-stress-") as tmp:
    base = Path(tmp)
    runtime = base / "runtime"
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
    env.pop("MYARCH_FOOT_TRACE", None)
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
        scenarios = {
            "unicode-and-control": "printf '\\033[?25l\\033[1;35mAção 漢字 é 🚀\\033[0m\\n'; printf 'normal\\033[2DXX\\n'; sleep .4",
            "alternate-screen": "printf '\\033[?1049h\\033[2J\\033[H'; seq 1 400; printf '\\033[?1049l'; sleep .4",
            "partial-scroll-region": "printf '\\033[2;12r\\033[12;1H'; seq 1 250; printf '\\033[r'; sleep .4",
            "sustained-output": "seq 1 50000; sleep .4",
            "rapid-screen-switch": "for x in $(seq 1 100); do printf '\\033[?1049hXYZ\\033[?1049l'; done; sleep .4",
            "sixel": "printf '\\033Pq\\0421;1;8;8#1;2;100;0;0#1!8~\\033\\\\'; sleep .4",
        }
        for name, script in scenarios.items():
            p = subprocess.run(
                [args.foot, "--window-size-chars", "80x24", "/bin/sh", "-c", script],
                env=env,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.PIPE,
                timeout=15,
                check=False,
            )
            print(name, "exit", p.returncode, "stderr bytes", len(p.stderr), flush=True)
            assert p.returncode == 0, p.stderr.decode(errors="replace")[-1000:]
    finally:
        compositor.terminate()
        compositor.wait(timeout=4)
