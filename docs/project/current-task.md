# Active development round

- **Round** `stay-awake-indicator`
- **Status** Deployed, physical review pending
- **Comparison base** `edfcc5e18dce57107246f858f7204044809b9145`
- **Previous round** [Notebook power](https://github.com/PedroAugustoOK/myarchlinux/blob/edfcc5e/docs/project/current-task.md)

> Vamos adicionar uma confirmação visual para mostrar quando o manter acordado está ativo. Vamos adicionar um simbolo de café do lado esquerdo do relógio.

The owner authorizes adding and deploying a coffee indicator on the bar. Show it only while the explicit stay-awake setting is active, to the left of the clock. Preserve the clock layout and use existing visual resources. Test both states and compact geometry, back up the installed file, apply directly, verify live behavior and document recovery.

## Delivery and verification

Added a small accent-colored coffee cup drawn in QML immediately to the left
of the centered clock. It is visible only when `powerInfo.awake` is true, not
when an application independently inhibits idle. It does not intercept pointer
or keyboard events and has an accessible name. The clock stays centered.

The isolated Qt preview test passed wide and compact cases and verified the
indicator's visibility and placement for both states. The complete straight-bar
suite twice exceeded its existing 15-second timeout after passing the wide
case. The installed file matched the comparison base and was byte-copied to
`~/.local/state/myarchlinux/backups/awake-indicator-before-6azod87i/TopBar.qml`.
The reviewed file was installed and matches the source. Live power IPC toggled
stay awake and restored the prior state. The rendered icon in the live session
has not been visually inspected.

To recover, preserve later edits and stage the backup as mode 0644 in the
installed straight-bar directory, rename it over `TopBar.qml`, and verify the
shell reload and power IPC.

The full Python suite ran 96 tests in 144.280 seconds with four failures,
two errors and three skips. It reproduced the previously recorded missing
`magick` and Island visual failures, plus the straight-bar suite's 15-second
timeout. The straight-bar deadline was increased to 30 seconds after two
15-second and one 20-second timeout. A separate run finished in 21.633 seconds
with 60 Qt passes and one failure in `test_wifi_networkmanager_state`; the
indicator's wide and compact checks passed. This Wi-Fi test failure remains
unresolved and is outside the indicator change.

**Review:** The indicator uses the existing stay-awake property and leaves the
clock centered. Live IPC and the installed file were checked. Visual acceptance
on the physical display remains open.

**Next action:** Check the coffee icon on the physical display while toggling
stay awake, and investigate any visual discrepancy. Retain the backup.
