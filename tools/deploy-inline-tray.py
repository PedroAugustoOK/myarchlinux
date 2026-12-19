#!/usr/bin/env python3
"""Install the reviewed inline tray with the existing atomic shell deployment."""
import importlib.util
import os
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
MODULE = ROOT / "tools/deploy-shortcut-window.py"
spec = importlib.util.spec_from_file_location("myarch_shell_deploy", MODULE)
deployer = importlib.util.module_from_spec(spec)
spec.loader.exec_module(deployer)

FILES = {
    "TopBar.qml": ("b4dd038fa9e7a13df9027e76179e9ab2a6ac0c3761cbd513194d287eda5edde3",
                   "77c788d5ff75d8cd133c29b2391833538f861f5da46b6eab4b8acb69a283e526"),
    "shell.qml": ("d1994976eab097eb450e10940ec90a89298c138761a98177db52039b7a06517d",
                  "891e16542c0bcb15e2209cc5576358f3cc13a5c78fe6b0ac35b729764825d4e6"),
    "InlineTray.qml": (None, "755a3a8eb14eb306bd1d830b37e76ebbc54c0299aa564ec9fd16db620f066717"),
}


def main():
    if os.geteuid() != 0:
        sys.exit("Run with sudo; no files were changed.")
    try:
        backup = deployer.deploy(ROOT / "experiments/visual/straight-bar",
                                 Path("/usr/local/share/myarchlinux/experiments/visual/straight-bar"),
                                 Path("/usr/local/share/myarchlinux/inline-tray-backups"), FILES)
    except (OSError, ValueError) as error:
        sys.exit(f"Inline tray deployment failed: {error}")
    print(f"Previous shell retained at {backup / 'straight-bar'}")
    print("Verify the running bar, application activation and context menu.")


if __name__ == "__main__":
    main()
