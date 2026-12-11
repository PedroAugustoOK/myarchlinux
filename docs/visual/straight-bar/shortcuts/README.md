# Keyboard shortcuts window

Open **Configuração → Atalhos de teclado** in the central menu. The centered
window follows the owner's sharp reference, adapted to the active MyArch theme.
Type to filter either the key combination or description; Up and Down select a
row and scroll it into view. Escape closes the window. The entries are
informational and never execute an action when selected.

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

## Verification and recovery

The isolated tests cover search, keyboard navigation, compact geometry, plain
text, malicious or missing descriptions, keycodes, bounds, timeout and failure.
A private nested Hyprland test exercises the actual window and a changing user
binding and verifies polling stops when the panel closes. A separate private
compositor checks the window bounds at scales 1, 1.25, 1.5 and 2.
The [active round](../../../project/current-task.md) records deployment, the
live check and the exact backup. For rollback, compare current files with the
backup before exchanging the saved and installed shell directories; the
[documented snapshot exchange](../themes/theme-system.md#validation-and-recovery)
explains the watcher and the fact that an exchange swaps backup contents.
Restore the matching Hyprland binding file only after checking for later edits;
reload may change monitor scale. Never delete an unreconciled backup.
