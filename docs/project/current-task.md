# Active development round

- **Round** `keypad-circular-workspaces`
- **Status** Authorized; investigation and implementation pending.
- **Comparison base** `5b3ccbab5fd7aa3909c795366a6655c634151810`
- **Previous round** [Circular workspace shortcuts](https://github.com/PedroAugustoOK/myarchlinux/blob/5b3ccb/docs/project/current-task.md).

> Não está funcionando. Será que tem a ver com num lock

The owner confirmed the keys used:

> Teclado numérico

The owner authorizes correcting and deploying the existing circular workspace
shortcuts. The active keyboard reports Num Lock enabled; the local XKB keypad
mapping assigns KP_Prior/KP_Next with Num Lock off and KP_9/KP_3 with it on.
The previous round verified callbacks and registration, but did not establish
physical key input. This makes the separate keypad symbols a supported
explanation, not yet a physical-input observation.

## Plan and acceptance

Determine the appropriate Hyprland bindings for both keypad states without
interfering with dedicated Page keys or existing shortcuts. Exercise their
callbacks and registration, and investigate whether isolated input can verify
actual dispatch. Back up the installed binding module, apply the reviewed change
directly, reload and inspect config errors, binding conflicts and monitor
geometry. Record verification limits, recovery and the next physical check.
