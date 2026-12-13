# Current task — MyArch notification system

- **Round** `notification-system-origin`
- **Status** Authorized
- **Comparison base** `a277f38` on `main`
- **Next actor** Codex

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
