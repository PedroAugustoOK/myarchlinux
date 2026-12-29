# Central menu

[Menu redesign in light and compact dark](menu-redesign/menus.png) ·
[Confirmation before and after](menu-redesign/confirmation.png)

The [central menu](../../../experiments/visual/straight-bar/ArchMenu.qml)
follows the sharp variant of the owner's December reference, using the active
MyArch palette and square border. Open it with **Super+Alt+Space** or the Arch
icon in the bar. Up and Down choose a row; Enter or Right opens the selected
entry. Left or Escape returns from a submenu or closes the root menu.
The menu keeps a stable window height while changing submenus.

Start typing to reveal the search field in the heading. Search covers
the central menu and its submenus, including from inside an open submenu.
Results display the parent path. Search ignores case and accents, so
`area` finds **Área de transferência**. Up and Down move between results.
Enter or a click opens the selected result through its normal route.
Escape or deleting the query returns to the original menu and selection.

The redesign uses the same IBM Plex Mono, selection marker and keyboard
focus outline as the launcher. Submenu arrows, shortcuts and availability
share a right-hand rail. Deferred rows show **Em breve**. Existing actions
whose capability is missing show **Indisponível** and are skipped by
keyboard navigation. The preview exposes simulated session actions in the
System group so the route to confirmation is reviewable from either menu.

The design's main sections are Applications, Appearance, Trigger, Settings,
Install, Remove, Update and System. [**Atualizar**](installer-menu/README.md#update-the-system)
starts the system update directly in the package terminal.
Existing launcher, themes, wallpapers,
clipboard, calendar, notifications, wireless, volume, display and resource
panels are connected where available. **Configuração → Atalhos de teclado**
opens the [live shortcuts window](shortcuts/README.md). Package and system actions that have no
live implementation are marked **Em breve** and cannot be activated. The
fixture preview can expose simulated installer surfaces; these are not live
package management. The System submenu now opens the saver, requests a lock and
offers sleep according to [session capabilities](../../project/notebook-power.md).
Both menus enable [hibernation](../../project/notebook-power.md#hibernation) when the adapter confirms resume support. Logout, restart and poweroff open the
session menu with the requested action selected for confirmation.

**Super+Escape** opens the session menu directly. Up and Down select an action;
Enter or Right activates it, opening confirmation for logout, restart and
poweroff. Left closes the action list. Confirmation starts on **Cancelar**.
Right moves focus to the button named for the action, such as **Desligar**.
Left returns to **Cancelar** or the action list, and Escape cancels. Enter
activates the focused button. A capability that disappears during confirmation
disables that action and returns focus to **Cancelar**. The menu sends logout to the current Hyprland
compositor and asks systemd to reboot or power off. The active session's
authorization and inhibitors still apply, and a failed request is reported in
the menu. Saver, lock and supported sleep use the existing power service.

The source image remains in the owner's Downloads directory as
`NOVOS-extraidos-2026-12-09/menu_central_rounded_sharp.png` (SHA-256
`a0115c166cbfe393747974e9bb2d7913e890e9004f76ec51d424d5bf90584bc5`).
The menu uses the [shared Material Symbols Rounded subset](visual-coherence.md)
for its system actions.

The captures use Oráculo light at 800 × 600 and Oráculo dark at 320 × 220.
The confirmation image shows the comparison base in the left column and the
redesign in the right column. Reproduce with the
[standalone preview](../../../README.md#run-the-straight-bar-preview), F11
for the central menu and F5 for the session menu. The preview simulates
session actions. See the [active round](../../project/current-task.md)
for the private Wayland and keyboard checks.

The earlier live central-menu rollout preserved its runtime directories at
`/usr/local/share/myarchlinux/resource-backups/menu-resource-20261211-i9ylcaon/`.
Before recovery, compare both saved directories with the current installation
and preserve subsequent changes. The atomic exchange procedure in the
[theme recovery guide](themes/theme-system.md#validation-and-recovery) can be
adapted to exchange the `straight-bar` and `hyprland` directories from this
backup; reload Hyprland and inspect `hyprctl configerrors`. Check the live
Quickshell inotify inode before notifying its watched `shell.qml`, then verify
its reload log. A directory exchange swaps what the backup path contains.
