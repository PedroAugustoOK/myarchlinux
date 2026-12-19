#!/usr/bin/env python3
"""Deploy the reviewed themed tray and retain a guarded recovery snapshot."""
import importlib.util
import os
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("myarch_tray_motion", ROOT / "tools/deploy-tray-motion.py")
motion = importlib.util.module_from_spec(spec)
spec.loader.exec_module(motion)
FILES = {
    "InlineTray.qml": ("f965ab861a8b40a645e1314fd7613f445db97b6b4d16d0549487447450ade8ef", "1d73d2ab0003cbe155b08ef0c9bdb654af49e4d258adb9634fcbd1681c1db9e0"),
    "TopBar.qml": ("77c788d5ff75d8cd133c29b2391833538f861f5da46b6eab4b8acb69a283e526", "27374de68885cb307e2807283963dfb6fd89477fe7431a3c8c285010458cbd8e"),
    "shell.qml": ("891e16542c0bcb15e2209cc5576358f3cc13a5c78fe6b0ac35b729764825d4e6", "c1a18500e82d71a02a3ee7d3d173c8fd02c2db75e3f065590f7417d9f6bb5640"),
    "TrayPanel.qml": ("1d282847847442d85d6c4be0aa224c4d0334aa5319eed891e7344b901da2449f", "d7985989cdd7c80954dc79e01d0c9f5b77bf3ef6f1b14df0d68b8e2af2b8ad0e"),
    "TrayNames.js": (None, "5500590f83d24c547727df2cedf124408edc2ea847f81067315711eb2957fdcb"),
    "TrayAppMenu.qml": (None, "228ec85032986f441301a07478b3a3b735f2e344ba50f99f9f9197e17fbcc1ec"),
}
COMPANIONS = {
    "PanelFrame.qml": "a641636834ae20b443b694da2cc17badbcdb1d9b97c198d0594263d5c1ea9220",
    "BarPanelSurface.qml": "4bf447c3be1dc739277efc2cbf82f8efbb67943ef215ed33d2f7244818f59231",
}
motion.rollback.module.FILES = FILES
INSTALLED = Path("/usr/local/share/myarchlinux/experiments/visual/straight-bar")
BACKUPS = Path("/usr/local/share/myarchlinux/themed-tray-backups")


def main():
    if os.geteuid() != 0:
        sys.exit("Run with sudo; no files were changed.")
    if len(sys.argv) == 1:
        try:
            for name, expected in COMPANIONS.items():
                target = INSTALLED / name
                if target.is_symlink() or not target.is_file() or motion.rollback.module.deployer.digest(target.read_bytes()) != expected:
                    raise ValueError(f"Installed companion differs from the reviewed version: {name}")
            backup = motion.rollback.module.deployer.deploy(ROOT / "experiments/visual/straight-bar", INSTALLED, BACKUPS, FILES)
        except (OSError, ValueError) as error:
            sys.exit(f"Themed tray deployment failed: {error}")
        print(f"Previous shell retained at {backup / 'straight-bar'}")
        print("Verify the live shell reloaded; an exchange alone may not trigger it.")
    elif len(sys.argv) == 3 and sys.argv[1] == "--rollback":
        backup = Path(sys.argv[2])
        if backup.is_symlink() or backup.parent != BACKUPS or not backup.name.startswith("shortcut-window-"):
            sys.exit("Expected a direct themed-tray backup directory.")
        try:
            if motion.unchanged_files(INSTALLED, set(FILES)) != motion.unchanged_files(backup / "straight-bar", set(FILES)):
                sys.exit("Other shell files changed; review them before rollback.")
        except (OSError, ValueError) as error:
            sys.exit(f"Could not compare shell snapshots: {error}")
        motion.rollback.rollback(INSTALLED, backup)
    else:
        sys.exit("Usage: sudo python tools/deploy-themed-tray.py [--rollback BACKUP_DIRECTORY]")


if __name__ == "__main__":
    main()
