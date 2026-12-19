#!/usr/bin/env python3
"""Deploy stable tray menu opening and retain a guarded recovery snapshot."""
import importlib.util
import os
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("myarch_tray_motion", ROOT / "tools/deploy-tray-motion.py")
motion = importlib.util.module_from_spec(spec)
spec.loader.exec_module(motion)
FILES = {
    'shell.qml': ('de4fe32693312bd5a9e7cb0b93b7bbff3cb1e36924abeb8131c1d4a077b61a9d', '02e98e785cf2bc672b64b71d36499371a6e39d04a671245ec7bdc531b27a7d10'),
    'TrayMenuGate.qml': (None, '2a7dbaba3caea024085240c51437ae7238414318d9698e5582e6227d367f4d82'),
}
COMPANIONS = {
    'TrayAppMenu.qml': '3e2ca90b9c35c12b1e1256428953de8a735f1af7c85f1bbc33505303924a559a',
    'BarPanelSurface.qml': '4bf447c3be1dc739277efc2cbf82f8efbb67943ef215ed33d2f7244818f59231',
    'appearance/ShellStyle.qml': 'f080db586ca134e55ce1671b59be0c2f117f8e2217fcc606e8fb91095431f294',
}
motion.rollback.module.FILES = FILES
INSTALLED = Path("/usr/local/share/myarchlinux/experiments/visual/straight-bar")
BACKUPS = Path("/usr/local/share/myarchlinux/stable-tray-menu-backups")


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
            sys.exit(f"Tray menu deployment failed: {error}")
        print(f"Previous shell retained at {backup / 'straight-bar'}")
        print("Verify the live shell reloaded; an exchange alone may not trigger it.")
    elif len(sys.argv) == 3 and sys.argv[1] == "--rollback":
        backup = Path(sys.argv[2])
        if backup.is_symlink() or backup.parent != BACKUPS or not backup.name.startswith("shortcut-window-"):
            sys.exit("Expected a direct stable tray menu backup directory.")
        try:
            if motion.unchanged_files(INSTALLED, set(FILES)) != motion.unchanged_files(backup / "straight-bar", set(FILES)):
                sys.exit("Other shell files changed; review them before rollback.")
        except (OSError, ValueError) as error:
            sys.exit(f"Could not compare shell snapshots: {error}")
        motion.rollback.rollback(INSTALLED, backup)
    else:
        sys.exit("Usage: sudo python tools/deploy-stable-tray-menu.py [--rollback BACKUP_DIRECTORY]")


if __name__ == "__main__":
    main()
