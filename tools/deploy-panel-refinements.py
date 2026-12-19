#!/usr/bin/env python3
"""Deploy the reviewed panel refinements with a guarded recovery snapshot."""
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
        "a907ae32a646e3043cd15103a9d081cce65b1edfef6355d4b5a576b5f0c02799",
        "2188aa6af2fd29e29ee095d856b31aa48f286177c4d358d44650a8b5911ba844",
    ),
    "CalendarPanel.qml": (
        "7bf64627c7f9ade4707d250c26044e413034ae2a4436993e7b10f8c0c6aa4bcf",
        "e7e164d49182c565af419eb6b70c4e42200ec0224ccb597bfdbf2eff445d2958",
    ),
    "MonitorPanel.qml": (
        "0735d5944dc6531ef0840db8fe3ba0403e4ceecec817a6650fbcf18044b739e8",
        "03bcb8f3eb92c005146b6891aa991981823cdab0fb442c99f1d1c3aff568f268",
    ),
    "PowerPanel.qml": (
        "bf24302fe7ef7007ea1709c95a7d6b5a5a5615ed12f099e69371a5e7585199af",
        "7d4a4a49392eb8265942c779dd335001b642dbca83c425698a907298c5a887ad",
    ),
    "TopBar.qml": (
        "bc4c20acb8d13fd915c8603b02f2c50a846109eed2700278685837adfc07f785",
        "6315b04af26385f5b4a1427b631463f8e3dad1aa1c26301ed055d08da588b84a",
    ),
    "shell.qml": (
        "96b51849e4f4712de0de9d14bb0c1eadb75c436af36a5ce2fb39ced778fbce9d",
        "f1797056809120b8794509f427502b67904662a20cf9d2291724f9b530f58144",
    ),
}
motion.rollback.module.FILES = FILES
INSTALLED = Path("/usr/local/share/myarchlinux/experiments/visual/straight-bar")
BACKUPS = Path("/usr/local/share/myarchlinux/panel-refinements-backups")


def main():
    if os.geteuid() != 0:
        sys.exit("Run with sudo; no files were changed.")
    if len(sys.argv) == 1:
        try:
            backup = motion.rollback.module.deployer.deploy(ROOT / "experiments/visual/straight-bar", INSTALLED, BACKUPS, FILES)
        except (OSError, ValueError) as error:
            sys.exit(f"Panel refinement deployment failed: {error}")
        print(f"Previous shell retained at {backup / 'straight-bar'}")
        print("Verify the live shell reloaded; an exchange alone may not trigger it.")
    elif len(sys.argv) == 3 and sys.argv[1] == "--rollback":
        backup = Path(sys.argv[2])
        if backup.is_symlink() or backup.parent != BACKUPS or not backup.name.startswith("shortcut-window-"):
            sys.exit("Expected a direct panel refinements backup directory.")
        try:
            if motion.unchanged_files(INSTALLED, set(FILES)) != motion.unchanged_files(backup / "straight-bar", set(FILES)):
                sys.exit("Other shell files changed; review them before rollback.")
        except (OSError, ValueError) as error:
            sys.exit(f"Could not compare shell snapshots: {error}")
        motion.rollback.rollback(INSTALLED, backup)
    else:
        sys.exit("Usage: sudo python tools/deploy-panel-refinements.py [--rollback BACKUP_DIRECTORY]")


if __name__ == "__main__":
    main()
