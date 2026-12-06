# Complete straight-bar design review

Run `./experiments/visual/straight-bar/run.sh` from the repository root
in a graphical Qt 6 session. The table maps all 19 surfaces to their
entry points and design evidence. The 26 px bar sits above the mock desktop
and carries the Arch mark, workspaces, clock and status controls.

| Surface | Open from the standalone preview | Design evidence |
| --- | --- | --- |
| Arch menu | Arch mark or `F11` | [Wide](arch-menu.png) · [Compact](compact-arch-menu.png) |
| Launcher | `F2` | [Comparison](../minimal/launcher.png) |
| Clipboard | `F3` | [Clipboard design](../clipboard/README.md) |
| Energy and Battery | `F4` | [Charging and desktop examples](../power/README.md) |
| Session | `F5` | [Menu and confirmation](../power/README.md) |
| Emoji Picker | `F6` | [Emoji design](../emoji/README.md) |
| System Resource Monitor | `F7` | [Resource Monitor design](../resources/README.md) |
| Package Installer | `F8` | [Wide](packages.png) · [Compact](compact-packages.png) |
| Theme Picker | `F9` | [Themes](themes.png) |
| Wallpaper Picker | `F10` | [Wide](wallpapers.png) · [Compact](compact-wallpapers.png) |
| Calendar and clock | Center clock | [Calendar design](../calendar/README.md) |
| System tray | Tray chevron | [Comparison with sample tray entries](../minimal/tray.png) |
| IA | IA button | [IA design](../agent/README.md) |
| Notifications | Bell | [Notifications design](../notifications/README.md) |
| Wi-Fi | Wi-Fi button | [Wireless designs](../wireless/README.md) |
| Bluetooth | Bluetooth button | [Wireless designs](../wireless/README.md) |
| Volume | Volume button | [Volume design](../volume/README.md) |
| Monitors | Monitor button | [Monitors design](../monitors/README.md) |
| Level indicator | `Alt+Up` or `Alt+Down` for volume, add Shift for brightness | [OSD design](../osd/README.md) |

## Package installer

The filter switches between all entries, Official and AUR. Use the arrows
to select a package and Ctrl+Space to mark it. The footer shows the count
and offers a simulated installation. For compact windows use Ctrl+D or
**Detalhes** to switch between results and details. Page Up and Page Down
scroll long details while search has focus. The metadata and warning are
illustrative and the list runs entirely in the preview.

## Themes and wallpapers

Search by name. Use Tab to enter the grid and the arrows to navigate.
Enter applies the choice to the mock desktop. A check mark identifies the
applied entry. Theme selection colors the mock desktop and sample windows.
Wallpaper selection changes the mock desktop backdrop. Both reset when
the preview exits.

The thumbnails use the existing [project-created wallpaper fixtures](../../visual-assets-and-licenses.md#stage-31-wallpaper-fixtures).
The theme palettes are local sample values. The original sketches and
assets are indexed in the [visual reference set](../README.md#reference-index).

## Arch menu

The menu links to preview windows. Use arrows and Enter to open the
highlighted entry or Escape to dismiss the menu. The status controls
continue to open their own surfaces.
