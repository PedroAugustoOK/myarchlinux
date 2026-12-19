#!/usr/bin/env python3
"""Deploy the reviewed menu focus and selection update with a guarded recovery snapshot."""
import importlib.util
import os
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("myarch_tray_motion", ROOT / "tools/deploy-tray-motion.py")
motion = importlib.util.module_from_spec(spec)
spec.loader.exec_module(motion)
FILES = {
    "AppearanceGallery.qml": (
        "d72fd75aebc6c4ca532f29cd67c69835c7af912df9adeb96c47a0f6f16f2f637",
        "5fe2e46a2a26bf5a32b79fcaf06c568824efb57e1be622f7f9ab1a23539060c5",
    ),
    "ArchMenu.qml": (
        "c46f2ab1f0c260a5b5bfb141c375570f90ad9890c4cd16a06490068aa50df97d",
        "71500e5d278ab094f304a234a1d231304b3639cf7c6d7cd487c9f3cf894ee8ae",
    ),
    "CalendarPanel.qml": (
        "e7e164d49182c565af419eb6b70c4e42200ec0224ccb597bfdbf2eff445d2958",
        "71552b857b9bba7a2eee7a7a0170438198f7f4ed845840f134a440f1df5165df",
    ),
    "LauncherPanel.qml": (
        "a82206467e7fdd8eb51c064a6e44cbba00806ed2c100f6abf0028b536e7c57c9",
        "9671071ab04da4cc0ff65b4d5d3aa710b96f82ad743483a5ead0439616df37c6",
    ),
    "MonitorPanel.qml": (
        "03bcb8f3eb92c005146b6891aa991981823cdab0fb442c99f1d1c3aff568f268",
        "86a8a681f92767fd1cf977f6b18549ddcee7519a6c1040bfb458dbdce1c5d71d",
    ),
    "PackagePanel.qml": (
        "7a2fcad8a94d7f5285d2bb9b9bbe57be0186966f052d1ae778d9dbcb9760f08f",
        "832f1bff0478fb872186814ff3211cea64da2b7d4b11aa03c0e97628b465b41d",
    ),
    "PanelPicker.qml": (
        "6d2ca5bf599becfbe76884b89636ee7ad9c4dda6404c684ba75c69d41c68e774",
        "89bce886aa6d0afadc91b3e033d78e00ccfc4eddc26acbfc489221f1c0aa5a2d",
    ),
    "PowerPanel.qml": (
        "7d4a4a49392eb8265942c779dd335001b642dbca83c425698a907298c5a887ad",
        "b3fc22d2e99817b40dc1b17ebde28939dfdee2b0632812b5d64e90f4eb7acb72",
    ),
    "RadioRow.qml": (
        "25164a5733db3575ff33636b8af9da8bb3739fa5c1d2fd1fcf348b6e61f14656",
        "bc4fe4a937bcd9422b46b73071adfd3e09873c6b022928e9bf684c31a3adc595",
    ),
    "ScreenRecordPanel.qml": (
        "a5a7cba732410242861ec6303b17a40528c35c888d33ae5950a474df80170c2b",
        "56c88e243a782be5c4f87aeae08aa08a3c260680e69a2a62abb244def60ea065",
    ),
    "SessionPanel.qml": (
        "8b201396f721cf4e680c0c519339d5b90fb4fa6d9aad9d6a90e7fbadd5639419",
        "1e2150fb4437d560d004dcc4ca34ee08be58c99d5f7b14013147b096c06278af",
    ),
    "TrayAppMenu.qml": (
        "3e2ca90b9c35c12b1e1256428953de8a735f1af7c85f1bbc33505303924a559a",
        "9bc93aeef8abfcbe89c97a69edfb25db4eaa4175ed645b24d01b79698d89968c",
    ),
    "TrayPanel.qml": (
        "d7985989cdd7c80954dc79e01d0c9f5b77bf3ef6f1b14df0d68b8e2af2b8ad0e",
        "36fa0736359e3e98ca8b9e3184c910f2091af6cd4093683f4ac734e3ea7a416f",
    ),
    "appearance/ShellStyle.qml": (
        "2fa973eae48197b3e7960c68f1f720601845758b0c0632150a0e422f288aae3b",
        "ad553270ef4f11803aa149e20a10a6a240b418d7034871190333088a9518ce2e",
    ),
}
motion.rollback.module.FILES = FILES
INSTALLED = Path("/usr/local/share/myarchlinux/experiments/visual/straight-bar")
BACKUPS = Path("/usr/local/share/myarchlinux/menu-focus-backups")


def main():
    if os.geteuid() != 0:
        sys.exit("Run with sudo; no files were changed.")
    if len(sys.argv) == 1:
        try:
            backup = motion.rollback.module.deployer.deploy(ROOT / "experiments/visual/straight-bar", INSTALLED, BACKUPS, FILES)
        except (OSError, ValueError) as error:
            sys.exit(f"Menu focus deployment failed: {error}")
        print(f"Previous shell retained at {backup / 'straight-bar'}")
        print("Verify the live shell reloaded; an exchange alone may not trigger it.")
    elif len(sys.argv) == 3 and sys.argv[1] == "--rollback":
        backup = Path(sys.argv[2])
        if backup.is_symlink() or backup.parent != BACKUPS or not backup.name.startswith("shortcut-window-"):
            sys.exit("Expected a direct menu focus and selection update backup directory.")
        try:
            if motion.unchanged_files(INSTALLED, set(FILES)) != motion.unchanged_files(backup / "straight-bar", set(FILES)):
                sys.exit("Other shell files changed; review them before rollback.")
        except (OSError, ValueError) as error:
            sys.exit(f"Could not compare shell snapshots: {error}")
        motion.rollback.rollback(INSTALLED, backup)
    else:
        sys.exit("Usage: sudo python tools/deploy-menu-focus.py [--rollback BACKUP_DIRECTORY]")


if __name__ == "__main__":
    main()
