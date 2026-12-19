#!/usr/bin/env python3
"""Deploy the reviewed accent motion and retain a guarded recovery snapshot."""
import importlib.util
import os
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("myarch_tray_motion", ROOT / "tools/deploy-tray-motion.py")
motion = importlib.util.module_from_spec(spec)
spec.loader.exec_module(motion)
FILES = {
    'TrayAppMenu.qml': ('517557d19c5702835cad9f3b15a7d9d96cb29e7d632e5bb5a5fa2068162192ae', '3a4532a684fe31e291348bb7e17026262249143feae8cfffd6ba8e88df49786e'),
    'shell.qml': ('59635bc7d741535921621c6d8d376e28d8617ad4158ff830de1bd484f39276dc', 'de4fe32693312bd5a9e7cb0b93b7bbff3cb1e36924abeb8131c1d4a077b61a9d'),
}
COMPANIONS = {
    'BarPanelSurface.qml': '4bf447c3be1dc739277efc2cbf82f8efbb67943ef215ed33d2f7244818f59231',
    'appearance/ShellStyle.qml': 'f080db586ca134e55ce1671b59be0c2f117f8e2217fcc606e8fb91095431f294',
}
motion.rollback.module.FILES = FILES
INSTALLED = Path("/usr/local/share/myarchlinux/experiments/visual/straight-bar")
BACKUPS = Path("/usr/local/share/myarchlinux/accent-menu-motion-backups")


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
            sys.exit(f"Accent motion deployment failed: {error}")
        print(f"Previous shell retained at {backup / 'straight-bar'}")
        print("Verify the live shell reloaded; an exchange alone may not trigger it.")
    elif len(sys.argv) == 3 and sys.argv[1] == "--rollback":
        backup = Path(sys.argv[2])
        if backup.is_symlink() or backup.parent != BACKUPS or not backup.name.startswith("shortcut-window-"):
            sys.exit("Expected a direct accent-motion backup directory.")
        try:
            if motion.unchanged_files(INSTALLED, set(FILES)) != motion.unchanged_files(backup / "straight-bar", set(FILES)):
                sys.exit("Other shell files changed; review them before rollback.")
        except (OSError, ValueError) as error:
            sys.exit(f"Could not compare shell snapshots: {error}")
        motion.rollback.rollback(INSTALLED, backup)
    else:
        sys.exit("Usage: sudo python tools/deploy-accent-menu-motion.py [--rollback BACKUP_DIRECTORY]")


if __name__ == "__main__":
    main()
