# Complete straight-bar design review

Run `./experiments/visual/straight-bar/run.sh` from the repository root
in a graphical Qt 6 session. The table maps all 19 surfaces to their
entry points and design evidence. The 26 px bar sits above the mock desktop
and carries the Arch mark, workspaces, clock and status controls.

| Surface | Open from the standalone preview | Design evidence |
| --- | --- | --- |
| Arch menu | Arch mark or `F11` | [Centered window and categories](../installer-menu/README.md#arch-menu) |
| Launcher | `F2` | [Comparison](../minimal/launcher.png) |
| Clipboard | `F3` | [Clipboard design](../clipboard/README.md) |
| Energy and Battery | `F4` | [Charging and desktop examples](../power/README.md) |
| Session | `F5` | [Menu and confirmation](../power/README.md) |
| Emoji Picker | `F6` | [Emoji design](../emoji/README.md) |
| System Resource Monitor | `F7` | [Resource Monitor design](../resources/README.md) |
| Official packages | `F8` | [Official packages window](../installer-menu/official-packages.png) |
| AUR | `F9` | [AUR window](../installer-menu/aur.png) |
| Flatpak | `F10` | [Flatpak window](../installer-menu/flatpak.png) |
| Calendar and clock | Center clock | [Calendar design](../calendar/README.md) |
| System tray | Tray chevron | [Comparison with sample tray entries](../minimal/tray.png) |
| IA | IA button | [IA design](../agent/README.md) |
| Notifications | Bell | [Notifications design](../notifications/README.md) |
| Wi-Fi | Wi-Fi button | [Wireless designs](../wireless/README.md) |
| Bluetooth | Bluetooth button | [Wireless designs](../wireless/README.md) |
| Volume | Volume button | [Volume design](../volume/README.md) |
| Monitors | Monitor button | [Monitors design](../monitors/README.md) |
| Level indicator | `Alt+Up` or `Alt+Down` for volume, add Shift for brightness | [OSD design](../osd/README.md) |

## Installers and Arch menu

[Installer controls and captures](../installer-menu/README.md) cover the
three independent windows and the Arch menu's **Instalar** submenu.

## Appearance windows

The live MyArch session offers independent theme and local wallpaper windows
through **Aparência**. The fixture preview keeps its existing surface set.
[Live appearance controls](../runtime-pilots.md#start-the-local-runtime-pilot).

The previous fixture pickers remain in Git history.
[Previous implementation and captures](https://github.com/PedroAugustoOK/myarchlinux/blob/ba0b72f/docs/visual/straight-bar/completion/README.md) ·
[Original sketches](../README.md#themes-and-wallpapers)
