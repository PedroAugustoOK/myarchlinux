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
    "AppearanceGallery.qml": (
        "2c4294032895d681e10506d131c3983185ba438cace02e9d55d6efb8a01bea48",
        "d72fd75aebc6c4ca532f29cd67c69835c7af912df9adeb96c47a0f6f16f2f637",
    ),
    "ArchMenu.qml": (
        "c749bc029e4b92b715c8edae056961bdf861fad5728ba4f7d220e97e42096f46",
        "c46f2ab1f0c260a5b5bfb141c375570f90ad9890c4cd16a06490068aa50df97d",
    ),
    "PanelPicker.qml": (
        "059b0d88d210ba8778a05d7750788f2eed3097d970d3f0b44fbcbbc7c9fd5d6a",
        "6d2ca5bf599becfbe76884b89636ee7ad9c4dda6404c684ba75c69d41c68e774",
    ),
    "TopBar.qml": (
        "f0fd5e6744f1939bebe01e475f25bd5426508647f6bea4012aa58578ca295e16",
        "d0b090f07c8697eace6e0568f2f2fbafd05ce031d43336dae02761f30202e931",
    ),
    "appearance/DesktopTheme.qml": (
        "b8c985762605451aee6196398bd66fc2bb4044e917481a81c1f7b773fd7e522e",
        "bb29de181798204aab98bdf790c362385bf4ba991acbca8dc8b0ea6f24679ce2",
    ),
    "appearance/ShellStyle.qml": (
        "f080db586ca134e55ce1671b59be0c2f117f8e2217fcc606e8fb91095431f294",
        "2fa973eae48197b3e7960c68f1f720601845758b0c0632150a0e422f288aae3b",
    ),
    "shell.qml": (
        "79ebe66235014c6667f35f9a9e1a13b7f1e512742a60767b1ce3f12b5a2c0bf0",
        "094a911a3b655e9ebad4971414f588743e24a971ced8dadebc3bd46c185254f4",
    ),
    "window_design.py": (
        "caf0c5dab49d26bee06bae3c745baeebcefc443e3112afda211b7cb6d5330708",
        "62f20e4b1afda8aa326b20f65b46899bb2c1f7290d80955b40f64f6f0e72d24b",
    ),
}
motion.rollback.module.FILES = FILES
INSTALLED = Path("/usr/local/share/myarchlinux/experiments/visual/straight-bar")
BACKUPS = Path("/usr/local/share/myarchlinux/rounded-corners-backups")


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
        sys.exit("Usage: sudo python tools/deploy-rounded-corners.py [--rollback BACKUP_DIRECTORY]")


if __name__ == "__main__":
    main()
