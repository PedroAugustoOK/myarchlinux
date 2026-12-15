# Keyboard shortcuts window

Open **Configuração → Atalhos de teclado** in the central menu. The centered
window follows the owner's sharp reference, adapted to the active MyArch theme.
Type to filter by key combination, description or submap. The search accepts
unaccented words and key combinations with or without spaces around plus signs.
Up and Down select a row and scroll it into view. Page Up and Page Down move
through the list, and Ctrl+Home or Ctrl+End jump to either end. Escape closes
the window. The entries are informational and never execute an action when
selected.

The [redesigned compact preview](refinement.png) stacks the description,
submap and key combination so long labels can wrap. Wide windows use
separate description and key columns. Inventory updates retain the selected
entry by its displayed fields while the entry is present.

![Synthetic shortcuts window](preview.png)

This screenshot uses synthetic workspace data in a private compositor at
scale 1.5. It does not show personal shortcuts. The owner reference is
`~/Downloads/NOVOS/atalhos.png` with SHA-256
`51782cb3033758e8f31c1d2d894c62c2083b4ae7d07c80001eeef7d5f99df238`;
the reference's example shortcuts are not assumed to be installed.

## Live inventory and privacy

When open, the window obtains a fresh read-only `hyprctl -j binds` snapshot
and refreshes every three seconds; it stops polling when closed. It reads the
bindings actually registered in the current Hyprland instance, including
user overrides and submaps. Changes appear after Hyprland has loaded them.
MyArch's bindings carry human-readable descriptions in their own declarations,
using the [Hyprland description option](https://wiki.hypr.land/0.57.0/configuring/core/binds/flags/).
User-defined bindings without descriptions appear as **Atalho sem descrição**;
add a `description` to that binding to explain it. A description is supplied
by its author, so the panel cannot verify that it accurately describes an action.

The [adapter](../../../../experiments/visual/straight-bar/shortcut_inventory.py)
never evaluates a binding and emits only keys, descriptions and submap names;
it does not expose or persist command arguments. It removes control characters,
limits field lengths, accepts at most 2,000 bindings and 2 MiB of input, and
stops a query after three seconds. Text is rendered as plain text. If the
compositor cannot be queried or the data is invalid, the panel shows
**Atalhos indisponíveis** rather than presenting stale data. The Qt preview uses
synthetic data and does not query a compositor.

The window also opens with Super+Ctrl+K. Entries are ordered by their
descriptions into application and shell actions, window operations, workspaces,
hardware and media controls, session actions, and other descriptions. Workspace
numbers sort numerically. Personal descriptions that do not match a known
prefix remain visible at the end. The inventory comes from the active compositor,
so user binding overrides appear after reload.

## Verification and recovery

The isolated tests cover search, keyboard navigation, compact geometry, plain
text, malicious or missing descriptions, keycodes, bounds, timeout and failure.
A private nested Hyprland test exercises the actual window and a changing user
binding and verifies polling stops when the panel closes. A separate private
compositor checks the window bounds at scales 1, 1.25, 1.5 and 2.
The live shell was backed up at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-nlvcpnxc/straight-bar`,
and the prior binding module at
`/var/backups/myarch-hyprland/bindings-eup8er44/myarch/bindings.lua`.
The [active round](../../../project/current-task.md) records deployment and the
live check. Before rollback, compare current files to the installed revision
and preserve subsequent changes. To reverse the shell exchange, use the tested
[exchange procedure](../themes/theme-system.md#validation-and-recovery),
replacing its backup path with
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-nlvcpnxc` and
its `names` tuple with `('straight-bar',)`. The exchange swaps what the backup
contains; trigger and verify the watcher as shown in that procedure.

The following recovery applies only to the **older two-directory layout**.
For the current installation, use the [Hyprland migration recovery](../../../project/hyprland-configuration.md#deployment-and-recovery)
first. The previous procedure is preserved here for older installations.

```sh
backup=/var/backups/myarch-hyprland/bindings-eup8er44
base=/usr/local/share/myarchlinux/experiments/visual/hyprland/myarch
sudo install -m 644 "$backup/myarch/bindings.lua" "$base/.bindings-restore.lua"
sudo mv -f "$base/.bindings-restore.lua" "$base/bindings.lua"
```

Capture the current monitor scale **before** replacing watched files. Reload
and verify both the binding inventory and the shell after recovery; restore the
scale if needed. The previous binding module has no descriptions, so the window
will correctly label its entries as undescribed if the shell is retained.
Never delete an unreconciled backup.

The shortcut ordering and binding deployment saved the previous files at
`/var/backups/myarch-hyprland/shortcut-order-a98ah4rc`. After comparing later
changes, restore both files using staged copies and reload Hyprland. The monitor
scale should be checked before and after reload.
