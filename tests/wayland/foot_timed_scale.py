import argparse
import json
import subprocess
import tempfile
import time
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("--foot", required=True)
parser.add_argument("--baseline", default="/usr/bin/foot")
parser.add_argument("--labwc-root", required=True)
args = parser.parse_args()
with tempfile.TemporaryDirectory(prefix="fs-", dir="/tmp") as tmp:
    root = Path(tmp)
    run = root / "run"
    run.mkdir(mode=0o700)
    env = {
        "HOME": tmp,
        "PATH": "/usr/bin:/bin",
        "LANG": "C.UTF-8",
        "XDG_RUNTIME_DIR": str(run),
        "XDG_CONFIG_HOME": str(root / "config"),
        "XDG_CACHE_HOME": str(root / "cache"),
        "DBUS_SESSION_BUS_ADDRESS": f"unix:path={root}/no-bus",
        "HYPRLAND_NO_SD_VARS": "1",
        "HYPRLAND_NO_RT": "1",
        "GSETTINGS_BACKEND": "memory",
        "LD_LIBRARY_PATH": str(Path(args.labwc_root) / "usr/lib"),
        "WLR_BACKENDS": "headless",
        "WLR_HEADLESS_OUTPUTS": "1",
        "WLR_RENDERER": "gles2",
        "WLR_RENDER_DRM_DEVICE": "/dev/dri/renderD128",
        "MYARCH_FOOT_SCROLL_MS": "180",
        "MYARCH_FOOT_TEXT_MS": "180",
    }
    labwc = subprocess.Popen(
        [str(Path(args.labwc_root) / "usr/bin/labwc")],
        env=env,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    hypr = foot = None
    try:

        def wait(fn):
            for _ in range(200):
                try:
                    value = fn()
                    if value:
                        return value
                except (OSError, ValueError, subprocess.SubprocessError):
                    pass
                time.sleep(0.05)
            raise RuntimeError("Private session timed out")

        parent = wait(
            lambda: next((p for p in run.glob("wayland-*") if p.is_socket()), None)
        )
        conf = root / "hyprland.lua"
        conf.write_text(
            "hl.config({ animations = { enabled = false }, xwayland = { enabled = false } })\n"
        )
        childenv = {**env, "WAYLAND_DISPLAY": parent.name}
        childenv.pop("LD_LIBRARY_PATH")
        childenv.pop("WLR_BACKENDS")
        childenv.pop("WLR_HEADLESS_OUTPUTS")
        childenv.pop("WLR_RENDERER")
        childenv.pop("WLR_RENDER_DRM_DEVICE")
        hypr = subprocess.Popen(
            ["Hyprland", "-c", str(conf)],
            env=childenv,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        socket = wait(
            lambda: next(
                (p for p in run.glob("wayland-*") if p != parent and p.is_socket()),
                None,
            )
        )
        signature = wait(
            lambda: next(
                (
                    p.parent.name
                    for p in run.glob("hypr/*/.socket.sock")
                    if p.is_socket()
                ),
                None,
            )
        )
        childenv.update(
            WAYLAND_DISPLAY=socket.name, HYPRLAND_INSTANCE_SIGNATURE=signature
        )

        def command(*args):
            return subprocess.check_output(
                args, env=childenv, text=True, timeout=4
            ).strip()

        original = json.loads(command("hyprctl", "-j", "monitors"))[0]["name"]
        assert command("hyprctl", "output", "create", "headless", "MYARCH-TEST") == "ok"
        assert (
            command(
                "hyprctl",
                "eval",
                'hl.monitor({output = "MYARCH-TEST", mode = "1920x1080@60", position = "0x0", scale = 1})',
            )
            == "ok"
        )
        assert command("hyprctl", "output", "remove", original) == "ok"
        foot = subprocess.Popen(
            [
                args.foot,
                "--app-id",
                "foot-anim-isolated",
                "/bin/sh",
                "-c",
                'for n in $(seq 1 500); do echo "synthetic line $n"; sleep .01; done; sleep 4',
            ],
            env=childenv,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.PIPE,
        )
        wait(
            lambda: any(
                x.get("pid") == foot.pid
                for x in json.loads(command("hyprctl", "-j", "clients"))
            )
        )
        for scale in (1, 1.25, 1.5, 2):
            assert (
                command(
                    "hyprctl",
                    "eval",
                    f'hl.monitor({{output = "MYARCH-TEST", mode = "1920x1080@60", position = "0x0", scale = {scale}}})',
                )
                == "ok"
            )
            wait(
                lambda scale=scale: any(
                    abs(m["scale"] - scale) < 0.001
                    for m in json.loads(command("hyprctl", "-j", "monitors"))
                )
            )
            time.sleep(0.35)
            assert foot.poll() is None, foot.stderr.read().decode(errors="replace")
            print("scale", scale, "Foot responsive", flush=True)
    finally:
        for proc in (foot, hypr, labwc):
            if proc and proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=4)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
