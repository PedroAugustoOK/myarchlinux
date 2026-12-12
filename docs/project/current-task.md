# Active development round

- **Round** `clipboard-window-size`
- **Status** Deployed; physical review pending.
- **Comparison base** `68ecd93b24015505e44e6079a56210f40be2c9a0`
- **Previous round** [Keypad circular workspaces](https://github.com/PedroAugustoOK/myarchlinux/blob/68ecd93/docs/project/current-task.md).

> aumente um pouco o tamanho da janela de área de tranferência, atualmente está pequena. Também aumente mais na vertical para aparecer mais itens.

The owner authorizes resizing the existing clipboard window and applying the
change to the current MyArch session. Keep its existing design, controls and
behavior. The prior workspace round remains deployed with physical acceptance
pending.

## Plan and acceptance

Increase preferred width modestly and height more substantially, while keeping
existing screen-size limits, centered positioning and scrolling. Verify the
fixture window and small-screen behavior, and inspect the private Wayland
surface where practical. Compare the installed file against the base, save a
verified private backup, deploy directly and verify that the running shell
loads the new dimensions without accessing clipboard history. Record actual
checks, recovery and remaining physical review.

## Delivery and verification

The preferred size is now 768 × 500 logical pixels instead of 704 × 306.
The history and preview expand with the available space; visual styling, row
size, controls and centered positioning are unchanged. Existing parent and
output size limits and list scrolling remain in effect.

`python3 -m unittest discover -s tests -p test_straight_bar_preview.py -v`
passed all 61 Qt cases. The clipboard fixture verified the requested dimensions,
additional history height, centered position, narrow 320 × 220 viewport,
keyboard navigation and scroll.
`python3 tests/wayland/straight_bar_scale_geometry.py --labwc-root
/tmp/myarch-private-labwc/root` passed in a private nested compositor using
the DRM render node and synthetic services. It checked all panel bounds and
confirmed the clipboard's centered size at scales 1, 1.25, 1.5 and 2.

The installed `ClipboardPanel.qml` matched the comparison base. Its original
was byte-verified in
`~/.local/state/myarchlinux/backups/clipboard-size-before-o1vxqqoy/`. Codex
installed the reviewed file directly. The shell watcher loaded it; the live
clipboard layer measured 768 × 500 at (576, 290) on the 1920 × 1080 logical
output, and shell IPC remained responsive. The verification did not inspect
clipboard entries. The panel was left in its prior visibility state.

For recovery, compare and preserve later installed changes, stage the saved
`ClipboardPanel.qml` in the installed straight-bar directory with mode 0644,
then rename it over the installed file. Verify the shell reload, panel size
and IPC. The backup does not alter clipboard history.

The full `python3 -m unittest discover -s tests -v` ran 92 tests in 119.780 s
with three failures, two errors and three skips. It reproduced the prior
missing `magick`, Island compact-focus and notification geometry failures;
the straight-bar preview passed. `git diff --check` passed.

**Review:** The change touches only the clipboard's preferred dimensions and
matching fixture and private compositor checks. The live layer size and the
private small-screen and scaling checks match the plan. Physical appearance
and use by the owner remain to be reviewed.

**Next action:** The owner opens the clipboard with Super+Ctrl+V and checks the
window size and number of visible history items; adjust within this round if
needed.
