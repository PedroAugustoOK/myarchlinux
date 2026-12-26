# Notifications

[Recent notices and compact expanded card](refinement.png)

The bell opens the notification center. Recent cards and the current banner
identify their source with an application icon, a supplied image, initials for
recognized messaging applications, or a generic fallback. Cards show progress
and critical urgency when supplied. The banner presents recent notices
from the same application or website as a stack. The top notice shows the
number underneath it, and the center keeps the individual entries. Select
a card to read its details and use its application actions.
The source and images are supplied by applications and are not authenticated.

**Super+Ctrl+Alt+Comma** toggles **Não perturbe**, as does the switch in the
notification center. A muted bell beside the clock stays visible while the
mode is on. Hover to read its status.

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

The banner sizes itself to the avatar, title and visible content. The
title and message sit together in the text column. Browser notices give
the website a separate label and show up to four lines of the supplied
message. The center keeps the remaining text. **Urgente**, progress and
the stack count are included in the accessible description when present.

Application banners stay visible for five seconds. Hover pauses the timer and
expands a same-source stack into separate cards. The current card stays at the
top, followed by the other notices from the same app or website, newest first.
Scroll if the cards extend past the available height. Moving between cards
keeps the stack open. Leaving the stack collapses it and resumes the timer.
The most recent waiting notice can appear when the current one closes.

Right-click a card to dismiss that notification. The remaining cards stay
available. Left-click invokes the notification's default action or its sole
action, when present. The first card's **×** dismisses its source stack.
Each other card's **×** dismisses that card. Dismissed non-transient notices
are available in the history. The low-battery notice is informational and
passes pointer input through.

Hyprland animates the banner layer. Content changes inside a visible
banner and additional cards use brief transitions, using **Aparência → Animações**. The panel
uses the selected Sharp or Rounded corner style.

[Grouped, progress and urgent fixture banners](banner-refinement.png)

## Live notification service

The live bar automatically enables its notification service if the session
D-Bus name is free; it never displaces a running service. Use
`run_live.py --no-notifications` to opt out. **Não perturbe** and true
fullscreen suppress ordinary banners while keeping non-transient entries in
history; critical notices still appear. A maximized window is not treated as
fullscreen. Fullscreen tracking uses Hyprland events and `hyprctl`; if context
is unavailable it is treated as unknown, and event processing can briefly lag.
Transient notifications are not saved. The focused monitor shows the most
recent source stack. Its visible timeout is separate from retention in the
notification center.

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
