#!/usr/bin/env python3
"""Deploy the reviewed menu motion and retain a guarded recovery snapshot."""
import importlib.util
import os
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("myarch_tray_motion", ROOT / "tools/deploy-tray-motion.py")
motion = importlib.util.module_from_spec(spec)
spec.loader.exec_module(motion)
FILES = {
    'ArchMenu.qml': ('2302429284ed8ecade2c2a1ad35024bd6916b663b57581967e28e1444a33b75d', 'c749bc029e4b92b715c8edae056961bdf861fad5728ba4f7d220e97e42096f46'),
    'InlineTray.qml': ('1d73d2ab0003cbe155b08ef0c9bdb654af49e4d258adb9634fcbd1681c1db9e0', 'ae58e8f32a74249030d60e65394022d4d72c94183cb07198e22404a688128f77'),
    'MonitorPanel.qml': ('dea8368d31b86641d120e805022947a28b8a9df58ca286e2d4c5b6971a427251', '0735d5944dc6531ef0840db8fe3ba0403e4ceecec817a6650fbcf18044b739e8'),
    'PowerService.qml': ('a64d48f57a369deee434c32067f9d0ebd336cda2770f0238e137b30fc197ea58', '95fa29679c4b6ee2abb3dc04a3a92e635423e7c43d1f4187499a61fc429bbea6'),
    'TopBar.qml': ('27374de68885cb307e2807283963dfb6fd89477fe7431a3c8c285010458cbd8e', 'f0fd5e6744f1939bebe01e475f25bd5426508647f6bea4012aa58578ca295e16'),
    'TrayAppMenu.qml': ('228ec85032986f441301a07478b3a3b735f2e344ba50f99f9f9197e17fbcc1ec', '517557d19c5702835cad9f3b15a7d9d96cb29e7d632e5bb5a5fa2068162192ae'),
    'WallpaperTransition.qml': ('5bb58a5c08b02235feda98ebe97eac57067821c5083112035ea97671ae395312', '6b4b3922e031c33649e2d1d9a75636d35b497088442c5dc9dfb03a0fc0af016c'),
    'appearance/ShellStyle.qml': ('54f1a38ef25dba08ae45b061218590cfc36fbbb7bb5deb01ddb7dc6e08c939b8', 'f080db586ca134e55ce1671b59be0c2f117f8e2217fcc606e8fb91095431f294'),
    'shell.qml': ('c1a18500e82d71a02a3ee7d3d173c8fd02c2db75e3f065590f7417d9f6bb5640', '59635bc7d741535921621c6d8d376e28d8617ad4158ff830de1bd484f39276dc'),
    'motion_control.py': (None, 'c604d7e479e452d7826623daf62110cef48b05c6ad3fc36f6d8a897dc7513b19'),
}
COMPANIONS = {
    'BarPanelSurface.qml': '4bf447c3be1dc739277efc2cbf82f8efbb67943ef215ed33d2f7244818f59231',
    'TrayNames.js': '5500590f83d24c547727df2cedf124408edc2ea847f81067315711eb2957fdcb',
}
motion.rollback.module.FILES = FILES
INSTALLED = Path("/usr/local/share/myarchlinux/experiments/visual/straight-bar")
BACKUPS = Path("/usr/local/share/myarchlinux/menu-motion-backups")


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
            sys.exit(f"Menu motion deployment failed: {error}")
        print(f"Previous shell retained at {backup / 'straight-bar'}")
        print("Verify the live shell reloaded; an exchange alone may not trigger it.")
    elif len(sys.argv) == 3 and sys.argv[1] == "--rollback":
        backup = Path(sys.argv[2])
        if backup.is_symlink() or backup.parent != BACKUPS or not backup.name.startswith("shortcut-window-"):
            sys.exit("Expected a direct menu-motion backup directory.")
        try:
            if motion.unchanged_files(INSTALLED, set(FILES)) != motion.unchanged_files(backup / "straight-bar", set(FILES)):
                sys.exit("Other shell files changed; review them before rollback.")
        except (OSError, ValueError) as error:
            sys.exit(f"Could not compare shell snapshots: {error}")
        motion.rollback.rollback(INSTALLED, backup)
    else:
        sys.exit("Usage: sudo python tools/deploy-menu-motion.py [--rollback BACKUP_DIRECTORY]")


if __name__ == "__main__":
    main()
