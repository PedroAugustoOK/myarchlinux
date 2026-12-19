#!/usr/bin/env python3
"""Deploy the reviewed tray menu toggle with a guarded recovery snapshot."""
import importlib.util
import os
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("myarch_tray_motion", ROOT / "tools/deploy-tray-motion.py")
motion = importlib.util.module_from_spec(spec)
spec.loader.exec_module(motion)
FILES = {
    'shell.qml': ('02e98e785cf2bc672b64b71d36499371a6e39d04a671245ec7bdc531b27a7d10', '79ebe66235014c6667f35f9a9e1a13b7f1e512742a60767b1ce3f12b5a2c0bf0'),
}
COMPANIONS = {
    'TrayMenuGate.qml': '2a7dbaba3caea024085240c51437ae7238414318d9698e5582e6227d367f4d82',
    'TrayAppMenu.qml': '3e2ca90b9c35c12b1e1256428953de8a735f1af7c85f1bbc33505303924a559a',
    'InlineTray.qml': 'ae58e8f32a74249030d60e65394022d4d72c94183cb07198e22404a688128f77',
    'TopBar.qml': 'f0fd5e6744f1939bebe01e475f25bd5426508647f6bea4012aa58578ca295e16',
    'BarPanelSurface.qml': '4bf447c3be1dc739277efc2cbf82f8efbb67943ef215ed33d2f7244818f59231',
}
motion.rollback.module.FILES = FILES
INSTALLED = Path("/usr/local/share/myarchlinux/experiments/visual/straight-bar")
BACKUPS = Path("/usr/local/share/myarchlinux/tray-menu-toggle-backups")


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
            sys.exit(f"Tray menu toggle deployment failed: {error}")
        print(f"Previous shell retained at {backup / 'straight-bar'}")
        print("Verify the live shell reloaded; an exchange alone may not trigger it.")
    elif len(sys.argv) == 3 and sys.argv[1] == "--rollback":
        backup = Path(sys.argv[2])
        if backup.is_symlink() or backup.parent != BACKUPS or not backup.name.startswith("shortcut-window-"):
            sys.exit("Expected a direct tray menu toggle backup directory.")
        try:
            if motion.unchanged_files(INSTALLED, set(FILES)) != motion.unchanged_files(backup / "straight-bar", set(FILES)):
                sys.exit("Other shell files changed; review them before rollback.")
        except (OSError, ValueError) as error:
            sys.exit(f"Could not compare shell snapshots: {error}")
        motion.rollback.rollback(INSTALLED, backup)
    else:
        sys.exit("Usage: sudo python tools/deploy-tray-menu-toggle.py [--rollback BACKUP_DIRECTORY]")


if __name__ == "__main__":
    main()
