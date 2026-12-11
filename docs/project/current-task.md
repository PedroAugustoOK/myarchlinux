# Active development round

- **Round** `workspace-bar-improvements`
- **Status** Completed. Physical interaction and application urgency remain open for review.
- **Comparison base** `d0170e45e96b73af57db2ef1d892e4b1cc6f2e4b`
- **Previous round** [Clipboard integration and pending work](https://github.com/PedroAugustoOK/myarchlinux/blob/d0170e4/docs/project/current-task.md).

> implemente as 6 ideias.

The preceding ideas are clearer active, occupied and empty states; an occupied
dot; 1–5 plus occupied or active higher workspaces; urgency; a hover preview
of application windows; and wheel navigation on the workspace group.

## Plan

Use the current theme and Sharp style, live Hyprland workspace/toplevel data,
and a non-interactive hover surface that does not steal focus. Keep titles
plain text and ephemeral. Wheel navigation should switch neighboring visible
workspace numbers. Preserve workspace bindings and the floating bar. Test
fixtures, focus, hover and scale in Qt and an isolated compositor, then deploy
only reviewed shell files with backup and verify the live compositor. Record
clipboard work left open in the previous round and physical acceptance.

## Delivery and verification

Implemented the six requested ideas. The active workspace has a themed filled
background, occupied workspaces have a dot and empty ones are muted. The
existing rule displays 1–5 and occupied or active higher numbers. Hyprland's
workspace urgency selects the theme error color unless that workspace is
active. Wheel scrolling chooses the neighboring displayed workspace without
wrapping. Hovering for 350 ms shows a non-interactive panel with up to six
window titles and an additional-window count. Titles are plain text and are not
stored. The panel appears for empty workspaces too.

The Qt suite passed 56 cases, including state, dot, urgent color, wheel, hover,
click and keyboard tests. A private Hyprland test verified the preview showed
two real synthetic windows and disappeared afterward, plus existing 68
bindings, clipboard behavior and window geometry. A private four-scale probe
checked preview bounds at 1, 1.25, 1.5 and 2. Physical pointer, keyboard and
real application urgency remain open. The live bar reloaded with the new
files, showed the indicators in a private bar-only capture, retained scale 1
and reserved height 44, and had no recent QML errors or Hyprland config
errors. Both clipboard watchers were running. No user window titles were
captured or published.

The previous shell is backed up at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-t6scjbst/straight-bar`.
[Workspace guide](../visual/straight-bar/workspaces.md) covers behavior,
privacy and rollback. The preceding clipboard round's automatic restoration,
Alt+Enter and physical acceptance remain open.

## Follow-up review plan

> Leia o estado do projeto e continue.

The owner authorizes the next bounded task within the approved scope. Review
this completed delivery against comparison base `d0170e45e96b73af57db2ef1d892e4b1cc6f2e4b`,
inspect the workspace implementation and tests, rerun the isolated straight-bar
suite, and record findings and the exact next action. This review does not
authorize live deployment or physical-seat interaction.

## Follow-up review result

Reviewed delivery `d3cb8826e3dd271bb15a488872d555fb80f25d3e` against
the comparison base. No blocking finding was identified in the workspace diff.
The implementation selects urgent colors from Hyprland's workspace model,
uses a non-interactive overlay with plain-text titles, and leaves existing
workspace bindings intact. Static inspection and synthetic results do not
establish real application urgency or physical interaction. The prior private
compositor and live checks above were reported by the delivery; they were not
repeated in this review.

On the Arch notebook, `git diff --check` passed and
`python -m unittest discover -s tests -p 'test_straight_bar_preview.py' -v`
passed all 56 Qt cases (Qt 6.12.1, offscreen software). The full
`python -m unittest discover -s tests -v` ran 84 Python tests with three
failures, two errors and three skips. Capture checks reported missing `magick`;
the Island compact focus and notification geometry tests also failed. These
match the previously recorded categories, not evidence of a workspace regression.
The two test commands briefly overlapped. No installed files were changed.

**Next action:** the owner can physically check workspace hover, wheel and
keyboard interaction and trigger real application urgency. Otherwise Codex
should select another bounded straight-bar task within the approved scope,
without deploying or changing the live session without applicable authorization.
