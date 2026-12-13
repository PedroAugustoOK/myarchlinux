# Current task — Modern Wi-Fi bar icon

- **Round** `wifi-bar-icon-refresh`
- **Status** Deployed; owner visual review pending
- **Comparison base** `0d22da4` on `main`
- **Next actor** Owner: review the icon on the display

## Owner instruction and authorization

> você consegue trocar os ícones do wifi da bar para algum mais moderno?

Refresh the bar's Wi-Fi icon family with a cohesive, modern, minimal design
that fits the existing bar and remains readable in normal and compact sizes.
Preserve the existing connection states, signal thresholds, accessibility,
color treatment, panel interaction and Wi-Fi behavior. Prefer project-owned
geometry and existing assets. Verify the states using isolated Qt fixtures and
inspect rendered samples. Compare the installed file with the base and preserve
a reversible snapshot before updating the running bar. Record checks, limits
and the next owner review, then commit, push and verify synchronization.

The preceding [notification round](https://github.com/PedroAugustoOK/myarchlinux/blob/0d22da4/docs/project/current-task.md)
remains deployed, with physical acceptance pending.

## Result and review

A single project-drawn rounded Wi-Fi icon now covers connected signal levels,
unknown signal, disconnected, disabled and unavailable states. The original
thresholds, accessible descriptions, markers, foreground/focus color and
panel interaction are unchanged. No assets or dependencies were added.

- Published plan: `d76cacf`; comparison base: `0d22da4`.
- Offscreen Qt tests for the status states and wide/compact bar previews
  passed (5 Qt test cases). A synthetic screenshot of all seven signal and
  availability examples was inspected at bar scale; physical appearance and
  real hardware transitions remain for the owner to review.
- Full `python -m unittest discover -s tests -v`: 124 tests in 167.505 s;
  four failures, two errors and three skips. The failures reproduce the
  previously documented capture/ImageMagick, compact Island focus, integrated
  Island preview and Wi-Fi panel fixture issues from the notification round;
  the focused bar status and geometry tests passed. The two errors also require
  the unavailable ImageMagick `magick` command.
- The installed `TopBar.qml` matched the comparison base before deployment.
  It was backed up at
  `~/.local/state/myarchlinux/backups/wifi-bar-icon-fo7bCUEO/TopBar.qml`.
  The deployed file matches the reviewed source, the running Quickshell
  reloaded, and its notification IPC reported ready after the reload.
- Recovery: compare the current installed file and the snapshot, preserve any
  later work, then install the saved file at
  `/usr/local/share/myarchlinux/experiments/visual/straight-bar/TopBar.qml` and
  touch the installed `shell.qml` to trigger a reload.

Next: owner reviews the new icon on the actual display and can request visual
adjustments. The prior notification round's real-application acceptance also
remains open.
