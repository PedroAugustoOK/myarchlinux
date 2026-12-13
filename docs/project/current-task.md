# Current task — Terminal bell and bar activity confirmations

- **Round** `terminal-bell-bar-activity`
- **Status** Deployed; physical review pending
- **Comparison base** `2a80f5f` on `main`
- **Plan checkpoint** `1a08764`
- **Next actor** Owner

## Owner instruction and authorization

> Remova esse som.
> Vamos deixar as confirmações visuais com cores padrão no na bar, não com a cor do tema ativo.
> Vamos criar uma corfirmação visual para a gravação de tela.
> Todas as configurações visuais devem aparecer no lado esquerdo do relógio, assim como o manter acordado.

Disable Foot's system bell. Give the existing stay-awake activity confirmation
a fixed color and add a fixed red recording confirmation beside it to the left
of the centered clock. Use the existing MyArch recording controller as the
source of truth, including startup, cancellation, errors, stop and shell
reload; do not report region selection as active recording. Keep unrelated
status icons and themes unchanged. Publish the plan before implementation.
Validate controller transitions and QML layout with isolated tests, validate
Foot settings, inspect deployed files and apply a reversible update to the
running shell where supported. Record verification, limitations and recovery.

The [previous round](https://github.com/PedroAugustoOK/myarchlinux/blob/2a80f5f/docs/project/current-task.md)
records the terminal prompt and readability work.

## Result and verification

Disabled the system bell in the installed and tracked Foot configuration. The
bar uses a fixed amber coffee icon and fixed red dot for the MyArch screen
recorder, grouped on the left of the centered clock. Workspace width accounts
for the visible group. The recording controller responds to status requests;
a persistent watcher reports state changes to Quickshell. Selection does not
show recording, the indicator starts after the recorder creates its output,
and the watcher reconnects after shell reload. This only reports the MyArch
controller, not independent recording applications. Abrupt controller failure,
real display transitions and physical timing remain to be reviewed.

The five recording controller tests passed with disposable fake tools,
including idle, region selection, active recording, stop, cancellation,
recorder error and persistent watcher transitions. Focused offscreen Qt tests
passed in wide and compact layouts, including simultaneous indicators and
fixed colors across themes. The private nested Wayland geometry test passed at
scales 1, 1.25, 1.5 and 2 and on a rotated second output. The initial full
straight-bar suite included a previously recorded Wi-Fi fixture failure and
initially exposed two indicator test timing failures; the latter were fixed
and the focused tests passed. The final full-suite outcome is recorded below.

`foot --check-config` passed and the installed settings match the repository.
The three installed runtime files matched the reviewed sources after atomic
replacement. The existing Quickshell process reloaded successfully, started the
new watcher and its recording status IPC reported false while idle. The
pre-change Foot settings and runtime files were saved in
`~/.local/state/myarchlinux/backups/activity-indicators-kJvGcpT8/`.
Compare for later edits before restoring the corresponding files and triggering
a shell reload; new Foot windows load bell changes. No actual screen recording
was started during this round. The owner's physical check of the bell, colors
and recording start/stop is the next action.

The final full straight-bar Qt suite reported 66 passed and one failed. The
remaining failure was `test_wifi_networkmanager_state`, with actual value 285
and expected 227, the same unrelated failure recorded in the previous general
run. The indicator tests passed in both widths. A complete repository suite was
not rerun for this bounded change.
