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
