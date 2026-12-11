# Hyprland binding regression audit

Owner-requested read-only audit after deployment. Source comparison base is
`86240c0ab527469fe18a2613fe666f8d296d1c1c`; inspected consolidated code is
`db71ab515f0371ad6a331bf2caeb3aa03d51677b`. The running Hyprland is 0.57.2.
The owner reported missing basic functions, without identifying individual keys.
No compositor reload, input injection or installed configuration change was
performed during the audit.

## Observed active-session mismatch

Both installed binding files match the consolidated repository files. The sole
running Hyprland process uses the installed MyArch entry point; its user override
has no active declarations. Read-only `hyprctl -i 0 -j binds` reported **20**
registered bindings and `hyprctl -i 0 configerrors` returned no errors. The
consolidated configuration in a fresh private nested compositor produced **51**
bindings. Live observations are a point-in-time registration inventory, not
physical key tests or proof that a registered action works.

The following 31 intended bindings were absent from the active inventory:

- Four Super+arrow focus controls.
- Twenty Super+0–9 and Super+Shift+0–9 workspace and move-to-workspace controls.
- Super+left/right mouse drag for moving and resizing a window.
- Hardware microphone mute, next, previous, play and pause.

These are declared in [the installed-equivalent source](https://github.com/PedroAugustoOK/myarchlinux/blob/f01da0f/experiments/visual/hyprland/myarch/bindings.lua#L45).
Volume, output mute and brightness bindings were registered, as were the
remaining 15 application, shell, screenshot and window bindings. Registration
alone does not verify their runtime dependencies or physical operation.

### Cause assessment and test gap

The live set corresponds to the intermediate state obtained when the old
example module has been replaced but the old MyArch module is still loaded.
The [deployment helper](../../tools/apply-hyprland-bindings.py#L31) replaces two
files separately and verifies their contents, but does not check the resulting
compositor inventory or force a final reload. It is therefore possible for disk
success to be reported without verifying the live result. This is a deployment
and verification defect, regardless of the exact watcher behavior.

A disposable nested Hyprland test deliberately waited for reload after replacing
only the default file: the former aliases and the arrow focus bindings then
both disappeared, demonstrating that this intermediate configuration is
possible. Replacing the second file restored arrow focus in that run. A separate
single run of the actual helper in another disposable compositor loaded all 51
bindings after three seconds; a private explicit reload also loaded the complete
set. Thus neither test reproduced the persistent active-session mismatch or
proves exactly why the second update was not reflected on the notebook. The
previous [nested configuration test](../../tests/wayland/myarch_hyprland_config.py#L231)
started with both files already updated; its atomic exchange check applies to
Quickshell's directory, not the two Hyprland binding files. The helper unit test
verified files and rollback, not automatic compositor reload or active binds.
I failed to validate that critical end-to-end path before recommending deployment.

The configuration guide had incorrectly continued to say installation was
pending; it has now been corrected. The shortcut guide describes intended source,
not the incomplete active inventory observed here.

## Deliberately removed functionality

In the prior example bindings at `86240c0`, the following were independent
functions, not duplicate shortcuts:

| Removed binding | Former function | Current project binding |
| --- | --- | --- |
| Super+S | Toggle the special workspace named `magic`. | None. |
| Super+Shift+S | Move a window to that special workspace. | None. |
| Super+J | Toggle Dwindle split direction. | None. |
| Super+P | Toggle Dwindle pseudo-tiling for a window. | None. |
| Super+mouse wheel | Move among existing workspaces. | Number keys address workspaces directly; this relative navigation was removed. |

Classifying these distinct operations as nonessential without checking the
owner's usage was an error in the prior review. The arrow/workspace and drag
bindings above were *intended* to remain and are a different active-session
regression.

The prior Super+Q/C/E/V/R were alternative shortcuts for terminal, close window,
file manager, float and launcher; corresponding MyArch alternatives are
registered, respectively Super+Enter/W/Shift+F/T/Space. Physical behavior was
not tested. Super+M previously invoked `hyprshutdown` if available, otherwise
exited Hyprland; Super+Shift+Escape exits directly. `hyprshutdown` was not
found on PATH during this audit, but those two commands are not universally
identical when that tool exists. Removing familiar aliases changes muscle memory
even when another route exists.

## Related pre-existing gaps and configuration

- The [central menu](../../experiments/visual/straight-bar/ArchMenu.qml#L42)
  marks lock, suspend, hibernate, logout, restart and poweroff unavailable. This
  predates the binding change; no `hyprlock` was found on PATH. It does not prove
  that these operations are unavailable by every system route. A direct
  Super+Shift+Escape session exit is registered; it is not a power menu.
- The [clipboard panel](../visual/straight-bar/clipboard/README.md#clipboard-history-design)
  uses sample data and simulated copy; it is not a real clipboard history. This
  predates the binding review and does not affect ordinary application copy and
  paste by itself.
- Terminal helper, `wpctl`, `brightnessctl`, `playerctl` and Quickshell were
  found on PATH. Read-only role resolution found configured terminal, file,
  browser and editor selections, but no usable music default. These checks do
  not launch applications or establish the status of the running services.
- The active monitor scale was 1.0. The unchanged
  [monitor fallback](../../experiments/visual/hyprland/defaults/monitors.lua#L4)
  specifies automatic scale; a reload can change the current scale. The active
  main keyboard reported English (US), consistent with the unchanged
  [input defaults](../../experiments/visual/hyprland/defaults/input.lua#L3).
  These observations do not establish that either setting changed during this
  deployment. The owner must decide the preferred keyboard layout.

## Proposed next action

First restore and verify essential active navigation in a controlled and
reversible round, including a final `hyprctl` inventory and physical check;
account for monitor scale and avoid assuming that a reload alone explains the
original mismatch. Separately review the five intentionally removed functions
and the pre-existing system-menu gaps with the owner before choosing bindings
or adding implementations. Retain the existing private backup and the
[recovery procedure](https://github.com/PedroAugustoOK/myarchlinux/blob/f01da0f/docs/project/hyprland-configuration.md#apply-the-reviewed-binding-revision).
This audit itself authorizes no additional deployment.
