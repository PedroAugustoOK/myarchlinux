# Notifications

[Recent notices and compact expanded card](refinement.png)

The bell opens the notification center. Recent cards and the current banner
identify their source with an application icon, a supplied image, initials for
recognized messaging applications, or a generic fallback. Cards show progress
and critical urgency when supplied. The banner shows a count for additional
recent notices from the same source; the individual entries remain in the
center. Select a card to read its details and use its application actions.
The source and images are supplied by applications and are not authenticated.

The redesigned cards give the title its own line, align the time with the
summary and use a marker to distinguish expansion from keyboard focus.
Up and Down move between cards. An incoming notification preserves the focus
and expansion of an existing card by ID. Available actions wrap within the
card area as needed. The history and archive controls stay below the
scrolling list.

**Limpar histórico** opens a confirmation with **Manter** focused.
Escape cancels and returns focus to the clear-history control. Confirming
clears the archived entries and returns focus to **Recentes**.
[Compact and light confirmation](history-confirmation.png)

## Transient banner refinement

The banner uses the shell text family, displays **Urgente** for a critical
notice and shows a numeric percentage beside the progress track. An
accessible description includes urgency, progress and the number of other
notices from the source. Two message lines fit in the ordinary banner.
The low-battery notice is informational. Its pointer interaction is
disabled, so it cannot activate or pause a different notification.

[Grouped, progress and urgent fixture banners](banner-refinement.png)

## Live notification service

The live bar automatically enables its notification service if the session
D-Bus name is free; it never displaces a running service. Use
`run_live.py --no-notifications` to opt out. **Não perturbe** and true
fullscreen suppress ordinary banners while keeping non-transient entries in
history; critical notices still appear. A maximized window is not treated as
fullscreen. Fullscreen tracking uses Hyprland events and `hyprctl`; if context
is unavailable it is treated as unknown, and event processing can briefly lag.
Transient notifications are not saved. The most recent banner is visible on the
focused monitor.

The center supports Tab, Shift+Tab, Space and Escape. Expand an entry to reach
its native actions; keys 1–9 invoke the corresponding available actions.
When recognized in a live entry, an explicit button copies a verification
code or opens an HTTP/HTTPS link. Codes are copied via `wl-copy --sensitive`,
not command-line arguments; after one minute the helper checks whether the
clipboard is unchanged before clearing it. `wl-paste` and `wl-copy` must be
available. There is a small race between the comparison and clearing.

| Shortcut | Action |
| --- | --- |
| Super+, | Activate the latest notice, archive it if it has no action, or open the center when several actions are available |
| Super+Shift+, | Dismiss visible notices |
| Super+Ctrl+, | Open the keyboard-accessible center |
| Super+Alt+, | Dismiss the latest notice |
| Super+Shift+Alt+, | Open history |
| Super+Ctrl+Alt+, | Toggle Do Not Disturb |

Quiet mode and up to 100 entries each for history and active recovery are
stored for at most 24 hours in
`${XDG_STATE_HOME:-$HOME/.local/state}/myarchlinux/notifications/state.json`.
The directory and file use modes 0700 and 0600, respectively, and updates are
atomic. The center can clear history. Obvious verification-code messages are
redacted before storage, but detection is heuristic: other private notification
content can be retained. Images, native actions and detected codes are not
persisted. Notifications re-emitted on a shell reload retain their live
behaviors; entries recovered after a process restart cannot recover their
original images or application actions. Storage errors are reported in the
center and the current session continues in memory.

The owner-supplied study `Notificações do Omarchy.md` and visual reference
`omarchy_notificacoes_com_origem.png` in Downloads guided this implementation;
no source code or third-party image assets were copied. Existing Material
Symbols retain their [Apache 2.0 license](../../../../experiments/visual/straight-bar/fonts/Apache-2.0-Material-Symbols.txt).
The Qt preview still uses synthetic entries.
