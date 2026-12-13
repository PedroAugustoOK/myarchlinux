# Current task — MyArch notification system

- **Round** `notification-system-origin`
- **Status** Deployed; physical acceptance pending
- **Comparison base** `a277f38` on `main`
- **Next actor** Owner for physical acceptance

## Owner instruction and authorization

> Vamos implementar agora o sistema de notifições.
> Deixei um documento de estudo e o design na pasta de downloads.

The owner requests implementation based on `Notificações do Omarchy.md` and
`omarchy_notificacoes_com_origem.png`. The current MyArch backend uses
Quickshell NotificationServer but is disabled in the active session; the D-Bus
notification name was observed unowned. Implement and enable the existing
server without displacing another daemon. Develop source-aware, theme-aware
notification cards and banners with app icons, person initials and fallback,
progress, urgency and usable native actions. Implement quiet and bounded
history persistence with private file permissions, atomic writes and sensitive
code redaction; transient messages must not persist. Preserve notifications
across shell reloads where supported, and keep existing keyboard access.
Validate D-Bus lifecycle, replacement, dismiss, quiet, persistence, sensitive
handling and visual geometry in private sessions before reversible deployment.
The owner reference is a study and visual guide, not permission to import
Omarchy code or third-party assets. Publish this plan before implementation.

The [previous round](https://github.com/PedroAugustoOK/myarchlinux/blob/a277f38/docs/project/current-task.md)
records the deployed recording feature and its remaining physical checks.

## Fullscreen behavior within the owner reference

The study also describes suppressing ordinary banners during true fullscreen.
Include a bounded Hyprland context adapter that distinguishes internal
fullscreen from maximization on the focused monitor, with critical notices
still visible. Treat unavailable context as unknown rather than modifying
compositor state. Verify the policy using disposable JSON fixtures and the
private D-Bus/Wayland environment before deployment.

## Keyboard controls from the owner reference

The supplied study describes notification shortcuts and keyboard interaction.
The live binding registry showed no existing comma-key bindings. Add the six
reference combinations for latest action, dismiss visible notices, open the
keyboard-accessible center, dismiss the latest, open history and toggle quiet.
Preserve application actions and do not run arbitrary shell commands from
notification text. Test the IPC and bindings in a private compositor and
check the live configuration and user overrides before reversible deployment.

## Explicit notification actions from the owner reference

The study describes detected verification codes and links. Add optional actions
only for an explicit user gesture: copy a recognized code with wl-clipboard's
sensitive flag and clear it after one minute only if unchanged, or open a
validated HTTP/HTTPS link. Do not persist detected codes, image payloads or
native action objects; never pass codes as command-line arguments. Check the
existing clipboard watcher, test copying and compare-before-clear with fake
clipboard tools, and preserve normal application-provided actions.

## Implementation, verification and review

The notification server is active in the current session and owns the formerly
free D-Bus name. A transient synthetic `notify-send` notice appeared and did
not enter history. The bar status after deployment reported the service and
history ready. The source-aware center, persistence, focus/fullscreen policy,
code and link actions, and the six shortcuts are documented in the
[notification guide](../visual/straight-bar/notifications/README.md). The
server checks for another owner on startup and does not replace it. The owner
reference was inspected without copying its implementation or assets.

- Plan and scope checkpoints were published in `262369d`, `34ecf40`,
  `fd66da3` and `dabc058`; the comparison base is `a277f38`.
- Thirteen focused Python tests passed for private D-Bus ownership, startup,
  fullscreen classification, state privacy and retention, and code copy.
  Two private D-Bus lifecycle tests passed, including actions, link validation,
  code transfer through stdin, quiet startup, reload and process recovery.
- The private Wayland fixture passed notification enablement, shell reload,
  IPC, fullscreen versus maximization, history, four scales and a rotated
  second output. The isolated Hyprland binding suite checks the six additional
  combinations. Focused Qt tests cover center geometry, keyboard and banner.
- The live Hyprland reload returned `ok`, reported no configuration errors,
  registered the six comma modifier combinations, and preserved output
  geometry. Physical shortcuts and real-application content, actions and
  appearance require owner acceptance.
- A full repository suite run during development had four failures, two errors
  and three skips; missing ImageMagick `magick` affected capture tests, and
  unrelated historical Island focus/geometry and Wi-Fi fixture checks also
  failed. These results do not establish a clean full suite. Focused checks
  above cover this round.

Review limitations: application-supplied source and images are not verified;
the display has one current banner and a same-source count rather than an
expandable banner stack. History can include private text; code redaction is a
heuristic. Restored notifications cannot retain original native actions or
images. Fullscreen events can briefly lag. Clipboard cleanup compares before
clearing and therefore is not atomic with a concurrent clipboard change.
Dependencies include Quickshell, Python, `busctl`, Hyprland/`hyprctl`, and
`wl-copy`/`wl-paste` for the optional code action.

## Recovery and exact next action

Before the first deployment the installed shell files and desktop settings
were copied to `~/.local/state/myarchlinux/backups/notification-system-2dLArUng/`.
A second snapshot of the deployed shell and previous Hyprland binding file is
at `~/.local/state/myarchlinux/backups/notification-controls-DC0AsMlM/`.
To restore the pre-round shell, compare the first snapshot with current files,
then install its `LiveNotifications.qml`, `NotificationBanner.qml`,
`NotificationsPanel.qml`, `shell.qml` and `run_live.py` under
`/usr/local/share/myarchlinux/experiments/visual/straight-bar/` with their
original modes. Restore `bindings.lua` from the second snapshot to
`/usr/local/share/myarchlinux/experiments/visual/hyprland/defaults/` and reload
Hyprland. The first snapshot's `desktop.ini` contains the previous settings;
review it before restoring, because other settings may have changed since.
The new helper files can remain unused. History is separate under the user's
state directory; preserve or remove it only by explicit owner choice.

Next: the owner opens the bell and tests real app notifications, source images,
keyboard shortcuts, quiet/fullscreen behavior and optional code/link buttons;
record observations and make bounded adjustments as needed.
