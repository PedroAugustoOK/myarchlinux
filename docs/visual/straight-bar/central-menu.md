# Central menu

The [central menu](../../../experiments/visual/straight-bar/ArchMenu.qml)
follows the sharp variant of the owner's December reference, using the active
MyArch palette and square border. Open it with **Super+Alt+Space** or the Arch
icon in the bar. Up and Down choose a row; Enter or Right opens the selected
entry. Left or Escape returns from a submenu or closes the root menu.
The menu keeps a stable window height while changing submenus.

The design's main sections are Applications, Appearance, Trigger, Settings,
Install, Remove, Update and System. Existing launcher, themes, wallpapers,
clipboard, calendar, notifications, wireless, volume, display and resource
panels are connected where available. **Configuração → Atalhos de teclado**
opens the [live shortcuts window](shortcuts/README.md). Package and system actions that have no
live implementation are marked **Em breve** and cannot be activated. The
fixture preview can expose simulated installer surfaces; these are not live
package management. The System submenu now opens the saver, requests a lock and
offers sleep according to [session capabilities](../../project/notebook-power.md).
Disk hibernation remains disabled. Logout, restart and poweroff open the
session menu with the requested action selected for confirmation.

**Super+Escape** opens the session menu directly. Up and Down select an action;
Enter or Right activates it, opening confirmation for logout, restart and
poweroff. Left closes the action list. Confirmation starts on Cancel; Right
moves focus to Confirm, Left returns to Cancel or the action list, and Escape
cancels. Enter activates the focused button. The menu sends logout to the current Hyprland
compositor and asks systemd to reboot or power off. The active session's
authorization and inhibitors still apply, and a failed request is reported in
the menu. Saver, lock and supported sleep use the existing power service.

The source image remains in the owner's Downloads directory as
`NOVOS-extraidos-2026-12-09/menu_central_rounded_sharp.png` (SHA-256
`a0115c166cbfe393747974e9bb2d7913e890e9004f76ec51d424d5bf90584bc5`).
It is not bundled with the shell. The menu reuses existing packaged Nerd Font
symbols and the existing Material Symbols subset.

The previous runtime directories for this round are preserved at
`/usr/local/share/myarchlinux/resource-backups/menu-resource-20261211-i9ylcaon/`.
Before recovery, compare both saved directories with the current installation
and preserve subsequent changes. The atomic exchange procedure in the
[theme recovery guide](themes/theme-system.md#validation-and-recovery) can be
adapted to exchange the `straight-bar` and `hyprland` directories from this
backup; reload Hyprland and inspect `hyprctl configerrors`. Check the live
Quickshell inotify inode before notifying its watched `shell.qml`, then verify
its reload log. A directory exchange swaps what the backup path contains.
