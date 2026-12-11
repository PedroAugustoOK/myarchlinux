# Active development round

- **Round** `clock-focus-color`
- **Status** Completed. Physical review remains open.
- **Comparison base** `b923b771488b08e19b842d2b01fec01bc775a561`
- **Previous round** [Weekday clock](https://github.com/PedroAugustoOK/myarchlinux/blob/b923b77/docs/project/current-task.md).

> Observe na pasta de prints que ao selecionar o relógio ele fica com um retangulo de seleção em volta que não deveria aparecer, poderia ser somente como os outros ícones, ficar colorido.

## Plan

The screenshot shows a rectangle surrounding the clock when its calendar is
open. Remove this rectangle and use the theme accent for both clock texts when
focused or selected, like the other bar controls. Keep keyboard focus and
calendar interactions, test Qt and private compositor behavior, then deploy
the reviewed component with backup and verify the live shell.

## Result and verification

The original screenshot under the owner's Screenshots directory showed the
focus rectangle. The clock now uses the theme accent on both weekday and time
when focused or when the calendar is active. The keyboard focus and calendar
actions remain. Other controls and workspace focus indicators are unchanged.

The offscreen Qt suite passed 54 cases covering mouse and keyboard calendar
activation, focused and selected colors and both clock layouts. The initial
test incorrectly expected the clock to retain focus when the calendar opens;
the calendar takes focus, so the corrected test checks selection color and
separately checks keyboard focus. The private Hyprland integration suite passed,
including 62 shortcuts, gaps, personal overrides and design synchronization.
In the active session, opening the calendar via IPC and inspecting a private
clock capture showed the accent text with no surrounding rectangle. The
calendar closed, scale remained 1, reservation 44 and config errors were empty.
Physical pointer and keyboard review remains pending.

The previous installed shell snapshot is
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-w9sdl5bx/straight-bar`.
Compare and preserve later changes before recovery. Use the
[snapshot exchange procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
with that backup and `names = ('straight-bar',)`, trigger the old TopBar.qml
watcher if necessary, and verify bar and scale.
