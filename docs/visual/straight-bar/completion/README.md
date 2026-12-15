# Complete straight-bar design review

Run `./experiments/visual/straight-bar/run.sh` from the repository root
in a graphical Qt 6 session. The table maps all 19 surfaces to their
entry points and design evidence. The 26 px bar sits above the mock desktop
and carries the Arch mark, workspaces, clock and status controls.

| Surface | Open from the standalone preview | Design evidence |
| --- | --- | --- |
| Arch menu | Arch mark or `F11` | [Centered window and categories](../installer-menu/README.md#arch-menu) |
| Launcher | `F2` | [Redesign and shared rules](../launcher/README.md) |
| Clipboard | `F3` | [Clipboard design](../clipboard/README.md) |
| Energy and Battery | `F4` | [Charging and desktop examples](../power/README.md) |
| Session | `F5` | [Menu and confirmation](../power/README.md) |
| Emoji Picker | `F6` | [Emoji design](../emoji/README.md) |
| System Resource Monitor | `F7` in preview; bar icon in the live session | [Resource Monitor design](../resources/README.md) |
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

The live session and Qt preview open **Temas** and **Papéis de parede**
from **Aparência**. Both use the square frame, underlined search and
two-column gallery. Theme cards show a miniature bar and window in each
palette. Wallpaper cards show the original project-authored artwork.
The live wallpaper window also browses local folders and can restore the
theme's background color.

[Live Themes capture](live-themes.png) · [Live Wallpapers capture](live-wallpapers.png).

[Live controls and shortcuts](../runtime-pilots.md#start-the-local-runtime-pilot) ·
[Original sketches](../README.md#themes-and-wallpapers) ·
[Historical theme preview](themes.png) ·
[Historical wallpaper preview](wallpapers.png) ·
[Historical compact preview](compact-wallpapers.png).
