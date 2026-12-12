# Active development round

- **Round** `bar-status-icons`
- **Status** Authorized; implementation pending.
- **Comparison base** `db14fb928b70e1eeaf1bff2309df07c74896ca10`
- **Previous round** [Wi-Fi detail refinement](https://github.com/PedroAugustoOK/myarchlinux/blob/db14fb9/docs/project/current-task.md).

> Agora vamos rever os ícones da bar, eles atualmente só possuem um estado de conexão/atividade. Eles poderiam ter mais de um estado indicando diferentes estados. O único que poderiam se manter intactos é o monitor. (Não vamos mexer no IA ainda.)

Review and implement meaningful bar icon states using existing live data. The
owner excludes the IA and monitor icons. Retain established style, layouts,
panel actions and focus; avoid fabricating states or adding background polling.
The navigation-only Arch and clock do not imply connectivity. Do not call an
active notification unread without a read-state source.

## Plan and acceptance

Map the existing Wi-Fi, Bluetooth, audio, notification and tray data and its
availability. Implement distinguishable and accessible states for supported
conditions; retain a clear unknown state when data is unavailable. Use existing
licensed font assets or simple project-owned drawing. Verify synthetic state
transitions and accessibility in the isolated Qt suite and visually inspect at
bar scale. Confirm live installed baselines, save originals, directly deploy the
reviewed files and check reload and IPC. Preserve unrelated work and keep real
network, audio and physical acceptance separate from fixtures. Record exact
mappings, constraints and recovery, then publish the delivery and review.

## Delivery and verification

Added [documented icon states](../visual/straight-bar/status-icons.md) using
existing models: Wi-Fi connection and signal, Bluetooth power and connection,
output volume and mute, active non-transient notifications and tray items.
Unknown adapters are not represented as connected. Notification dots do not
claim unread status; Wi-Fi association is not proof of internet access. The
resource sampler still runs only while its panel is open. IA and Monitors retain
their existing glyphs and behavior. Accessible descriptions and hover text
explain the indicators. The normal-size synthetic captures of connected,
disconnected, off and unknown states were inspected.

The isolated Qt suite `python -m unittest discover -s tests -p
 test_straight_bar_preview.py -v` passed 59 cases with Qt 6.12.1, including
threshold boundaries, unavailable states, notifications, tray, compact width
and unchanged IA/monitor glyphs. It does not exercise real hardware. The shell
uses finite, clamped signal readings and falls back to unknown strength when
no valid connected-network value is available. No extra service or poller was
added.

Installed `TopBar.qml` and `shell.qml` matched the comparison base before
deployment; their verified copies are in
`~/.local/state/myarchlinux/backups/bar-icons-before-pZIcIitq/`. Codex applied
reviewed files directly, including a follow-up signal fallback. Both installed
files match the repository. The existing Quickshell process logged configuration
loaded at 20:46 and responded to IPC without a new QML error in the inspected
log. The native notification backend was disabled in this session; real service
transitions, hover placement and physical display acceptance remain open.
[Recovery](../visual/straight-bar/status-icons.md#verification-and-recovery).

The complete `python -m unittest discover -s tests -v` ran 84 tests in
117.716 s with three failures, two errors and three skips. It reproduced the
previously documented missing `magick`, Island compact-focus and notification
geometry failures. The embedded straight-bar suite passed all 59 cases.
`git diff --check` passed. The installed files still match the reviewed source.

**Review:** No blocking issue was identified in the synthetic state mapping or
the live reload. The live notification backend was disabled and the check did
not simulate actual connection changes or physical pointer interaction.

**Status:** Deployed; physical and real-service acceptance pending. **Next
  action:** owner reviews the bar and hover labels while changing Wi-Fi,
Bluetooth and audio states; Codex investigates any reported discrepancy.
