# Active development round

- **Round** `clock-launcher-feedback`
- **Status** Authorized; implementation pending.
- **Comparison base** `353e47c40e8f05a1f210bda25fcedf01b659be51`
- **Previous round** [Bar icon states](https://github.com/PedroAugustoOK/myarchlinux/blob/353e47c/docs/project/current-task.md).

> Agora uma série de correções:
> Ao clicar no relógio ele fica com o texto colorido para sempre, mesmo depois de fechar o calendário.
> Remover o texto "iniciando" ao abrir um aplicativo no AppLauncher.

## Plan and acceptance

The owner authorizes these corrections and their deployment. Make clock text
follow the open calendar state rather than persistent focus while retaining a
visible keyboard focus cue. Remove only the launcher starting message; preserve
the in-flight guard, completion and failure feedback. Test mouse and keyboard
calendar open/close and launcher success, failure and duplicate activation with
fixtures. Compare installed files, save verified originals, apply directly,
verify reload and IPC, document recovery and physical acceptance, and publish.

## Delivery and verification

The clock text now uses the accent when the Calendar is open, rather than
remaining accented solely because focus persisted. A separate outline marks
keyboard focus while the bar's window is active. The AppLauncher no longer
shows a starting message or reserves its row during activation; it retains its
in-flight duplicate-activation guard, success close and failure message.

`python -m unittest discover -s tests -p 'test_straight_bar_preview.py' -v`
passed all 59 Qt cases with offscreen software rendering. The mouse and keyboard
calendar test checks normal text after closing and the keyboard focus outline;
the launcher test checks no starting status or height change, duplicate
activation, success and error recovery. The first run exposed a Qt Row
positioner warning from an initially misplaced outline; it was moved outside
the Row before the passing run.

Before deployment, installed `TopBar.qml` and `LauncherPanel.qml` matched the
comparison base; byte-verified copies are at
`~/.local/state/myarchlinux/backups/clock-launcher-before-NcDUOVtn/`. Codex
applied the two files directly. Both installed files matched the reviewed
source. Quickshell logged configuration loaded at 20:57 and panel and launcher
IPC remained available. The native notification backend was disabled at the
check. Physical interaction and launching a real application remain for the
owner's review.

For recovery compare the current installed files and preserve later changes,
then restore the two saved files with administrative access and touch the
installed `shell.qml` to reload. Check the bar and launcher afterward.

The complete `python -m unittest discover -s tests -v` ran 84 tests in
117.197 s with three failures, two errors and three skips. It reproduced the
previously recorded missing `magick`, Island compact-focus and notification
geometry failures. The straight-bar suite passed. `git diff --check` passed.

**Review:** No blocking issue was identified in the requested scope. The live
reload and IPC check do not replace physical interaction or an actual app launch.

**Status:** Deployed; owner physical review pending. **Next action:** the owner
checks calendar close and AppLauncher activation; Codex addresses any reported
regression without discarding later work.
