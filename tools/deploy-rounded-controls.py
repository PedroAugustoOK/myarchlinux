#!/usr/bin/env python3
"""Deploy the reviewed rounded corner update with a guarded recovery snapshot."""
import importlib.util
import os
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("myarch_tray_motion", ROOT / "tools/deploy-tray-motion.py")
motion = importlib.util.module_from_spec(spec)
spec.loader.exec_module(motion)
FILES = {
    "BarControlHighlight.qml": (
        "bd32950e66e4732f4705d00747030742f67c69765e579170e18080e34f906c55",
        "a907ae32a646e3043cd15103a9d081cce65b1edfef6355d4b5a576b5f0c02799",
    ),
    "PowerPanel.qml": (
        "7563b3e687d75f80f775156c799083b52e0e11458faaa7ceb4c51a238c2e7a7c",
        "bf24302fe7ef7007ea1709c95a7d6b5a5a5615ed12f099e69371a5e7585199af",
    ),
    "RadioPanel.qml": (
        "34b864167c36087eed45ba683f45872e44bbd28d0d3df595c29c2113b37f6387",
        "d4e6c014a894a0cf48ffd726eca45a1c33cbc54273a3488b1f8d6d1d0826b867",
    ),
    "TopBar.qml": (
        "d0b090f07c8697eace6e0568f2f2fbafd05ce031d43336dae02761f30202e931",
        "bc4c20acb8d13fd915c8603b02f2c50a846109eed2700278685837adfc07f785",
    ),
    "shell.qml": (
        "094a911a3b655e9ebad4971414f588743e24a971ced8dadebc3bd46c185254f4",
        "96b51849e4f4712de0de9d14bb0c1eadb75c436af36a5ce2fb39ced778fbce9d",
    ),
}
motion.rollback.module.FILES = FILES
INSTALLED = Path("/usr/local/share/myarchlinux/experiments/visual/straight-bar")
BACKUPS = Path("/usr/local/share/myarchlinux/rounded-controls-backups")


def main():
    if os.geteuid() != 0:
        sys.exit("Run with sudo; no files were changed.")
    if len(sys.argv) == 1:
        try:
            backup = motion.rollback.module.deployer.deploy(ROOT / "experiments/visual/straight-bar", INSTALLED, BACKUPS, FILES)
        except (OSError, ValueError) as error:
            sys.exit(f"Rounded corner deployment failed: {error}")
        print(f"Previous shell retained at {backup / 'straight-bar'}")
        print("Verify the live shell reloaded; an exchange alone may not trigger it.")
    elif len(sys.argv) == 3 and sys.argv[1] == "--rollback":
        backup = Path(sys.argv[2])
        if backup.is_symlink() or backup.parent != BACKUPS or not backup.name.startswith("shortcut-window-"):
            sys.exit("Expected a direct rounded corner update backup directory.")
        try:
            if motion.unchanged_files(INSTALLED, set(FILES)) != motion.unchanged_files(backup / "straight-bar", set(FILES)):
                sys.exit("Other shell files changed; review them before rollback.")
        except (OSError, ValueError) as error:
            sys.exit(f"Could not compare shell snapshots: {error}")
        motion.rollback.rollback(INSTALLED, backup)
    else:
        sys.exit("Usage: sudo python tools/deploy-rounded-controls.py [--rollback BACKUP_DIRECTORY]")


if __name__ == "__main__":
    main()
