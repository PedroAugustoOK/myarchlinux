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
with tempfile.TemporaryDirectory(prefix="myarch-foot-bench-") as tmp:
    root = Path(tmp)
    runtime = root / "run"
    runtime.mkdir(mode=0o700)
    env = {
        **os.environ,
        "HOME": tmp,
        "XDG_CONFIG_HOME": str(root / "config"),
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
            sockets = [s for s in runtime.glob("wayland-*") if s.is_socket()]
            if sockets:
                break
            time.sleep(0.05)
        else:
            raise RuntimeError("No Wayland socket")
        env["WAYLAND_DISPLAY"] = sockets[0].name
        results = {"baseline": [], "prototype": []}
        for index in range(6):
            name = ("baseline", "prototype")[index % 2]
            binary = {"baseline": args.baseline, "prototype": args.foot}[name]
            script = 'import time\nfor n in range(400):\n print("synthetic output line", n, flush=True)\n time.sleep(.003)\ntime.sleep(.5)'
            start = time.monotonic()
            p = subprocess.Popen(
                [
                    binary,
                    "--window-size-chars",
                    "80x24",
                    "/usr/bin/python3",
                    "-u",
                    "-c",
                    script,
                ],
                env=env,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            pid, status, usage = os.wait4(p.pid, 0)
            p.returncode = os.waitstatus_to_exitcode(status)
            assert p.returncode == 0
            results[name].append(
                (
                    round((time.monotonic() - start) * 1000),
                    round((usage.ru_utime + usage.ru_stime) * 1000),
                    usage.ru_maxrss,
                )
            )
        for name, rows in results.items():
            print(name, "(wall ms, CPU ms incl child, peak KiB)", rows)
    finally:
        compositor.terminate()
        compositor.wait(timeout=5)
