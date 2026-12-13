# Current task — Dismissal and focus for Quickshell windows

- **Round** `shell-window-dismissal`
- **Status** Deployed; physical review pending
- **Comparison base** `97786ce` on `main`
- **Next actor** Owner: review dismissal and backdrop on the physical screens

## Owner instruction and authorization

> Agora precisamos melhorar algo em todas as janelas do quickshell.
> 1- A janela precisa fechar se eu clicar com o mouse fora dela.
> 2- Toda janela precisa fechar ao clicar ESC.
> 3- Algumas janelas especificas como AppLauncher e Central de Capturas ao aparecer podiam colocar uma máscara preto de leve na tela para ela ficar em foco/evidência.

Apply consistent outside-click and Escape dismissal to the interactive MyArch
Quickshell bar surfaces and launcher. Dim the background lightly for the app
launcher and capture center. Preserve panel transitions, focus, capture
selection and system notifications. Inspect existing surfaces and test in
isolated Qt and Wayland sessions before a reversible live update. Record the
coverage, limitations, recovery and owner review. Transient banners, the bar,
OSD and desktop background are not interactive windows to dismiss.

The [previous Wi-Fi round](https://github.com/PedroAugustoOK/myarchlinux/blob/97786ce/docs/project/current-task.md)
and [notification round](https://github.com/PedroAugustoOK/myarchlinux/blob/0d22da4/docs/project/current-task.md)
remain deployed pending physical acceptance.

## Result and verification

The shared bar surfaces now map a transparent outside-click target on every
output, and request keyboard focus so Escape closes the open panel. The
launcher dismisses on outside click and Escape; launcher and capture center use
a translucent black backdrop, including other outputs. The backdrop closes
with the panel before capture selection starts. The Arch menu's Escape now
closes its submenu and window in one step, as requested. Passive bar, OSD and
notification banners remain outside the dismissal model. A click on the
outside target is consumed to dismiss the current panel.

- Plan checkpoint `a23e1c8`; comparison base `97786ce`.
- Isolated Qt Quick checks: 7 passed, including normal/compact launcher,
  capture menu, and Arch menu navigation and Escape.
- A private Labwc/Hyprland session with a virtual keyboard and a separately
  compiled temporary Wayland virtual-pointer probe confirmed that Escape and a
  genuine outside click close each of the 17 panel surfaces and the launcher.
  The same private run passed four scales and rotated-output geometry; the
  cross-output dismissal itself remains for physical review. The pointer probe
  was built in `/tmp` from the wlroots protocol and is not shipped as an asset;
  the test accepts its path via `MYARCH_TEST_POINTER`.
- Before deployment, the five installed files matched the base and were
  saved at `~/.local/state/myarchlinux/backups/shell-dismiss-Avgva9r1/`.
  After atomic installation the files matched source and the running shell's
  notification IPC reported ready. Physical appearance, pointer behavior and
  selection with real applications remain for owner review.
- The full repository suite was not repeated; the preceding Wi-Fi round
  recorded its existing unrelated failures. The focused and private tests
  above were run for this change.

## Recovery and next action

To recover, compare the five files in the backup with the current installed
files, preserve any subsequent changes, restore them to
`/usr/local/share/myarchlinux/experiments/visual/straight-bar/` and touch
`shell.qml` to reload. Next, the owner tests clicking outside, Escape and the
launcher/capture background on the physical screens, including capture and
switching between panels. Review the strength of the backdrop by eye.

## Owner-authorized extension — additional backdrops

> aplique a eles então.

Following the owner's approval of the proposed list, apply the existing light
backdrop to the main menu, recording, themes, wallpapers, shortcuts and
clipboard surfaces. Keep the existing launcher and capture treatment and
outside-click/Escape behavior. Verify the selected surfaces and the surrounding
panels in a private session, snapshot the installed file, and update the live
shell reversibly. Record results and the remaining physical review.

### Extension result and recovery

The same translucent black backdrop is enabled for the main Arch menu, screen
recording options, themes, wallpapers, shortcuts and clipboard history. The
launcher and capture center retain their existing treatment; smaller bar
panels remain undimmed. Backdrops use the existing per-output dismissal
surfaces, so their lifetime follows the window.

The plan was published as `7d8dde5`. The private Wayland test checked the
backdrop property for all 17 panels, then exercised Escape and real virtual
pointer outside clicks for each panel and the launcher; geometry checks passed
at scales 1, 1.25, 1.5 and 2 with a rotated second output. The running session
reloaded successfully, reported notification IPC ready, and the installed
`shell.qml` matches the source. The original installed file matched `9f96eda`
and was saved at
`~/.local/state/myarchlinux/backups/window-backdrop-p3SERwsM/shell.qml`.
Compare and preserve later changes before restoring that snapshot to
`/usr/local/share/myarchlinux/experiments/visual/straight-bar/shell.qml`.

Next: the owner reviews backdrop strength, window transitions and physical
multi-output behavior. Full-suite historical failures remain recorded in the
Wi-Fi round; this bounded extension uses focused private Wayland checks.
