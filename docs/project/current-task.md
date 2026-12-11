# Active development round

- **Round** `weekday-clock`
- **Status** Completed. Physical appearance remains open for review.
- **Comparison base** `72d65a3c423c0902b4f1226bae17c243da41dfde`
- **Previous round** [Taller floating bar](https://github.com/PedroAugustoOK/myarchlinux/blob/72d65a3/docs/project/current-task.md).

> Agora vamos alterar a forma como o relógio aparece na bar.
> vamos deixar como "Dia da semana" 5:18 PM (ou o formato de 24 horas)

## Plan

Show the full Portuguese weekday and time in the existing centered clock.
Keep 24-hour mode as the current default and retain the calendar toggle for
12-hour time, using an unpadded hour. Test the date changes, 12/24-hour
boundaries, alignment and interaction in Qt and private Wayland. Deploy the
reviewed bar component with recovery, then verify the running session.

## Result and verification

The centered bar clock now shows the full weekday in Brazilian Portuguese
followed by the time. The existing 24-hour default and calendar switch to
12-hour format remain. The 12-hour hour is not zero-padded. On narrow bars,
the weekday is abbreviated to prevent collisions; accessibility retains the
full weekday. The calendar still provides the full date.

The 54-case Qt suite passed, including weekday changes, midnight and noon,
both clock formats, calendar activation, centered layout and compact width.
The initial full-weekday implementation overlapped the status group on a
320-pixel bar, so the compact layout uses the locale abbreviation. The private
Wayland geometry test passed at scales 1, 1.25, 1.5 and 2. On the actual
session, a private capture of the clock region confirmed the weekday and time,
calendar IPC opened and closed, and the bar remained 34 pixels high with
44 reserved, scale 1 and no Hyprland configuration errors. Physical appearance
remains for owner review.

The prior installed shell snapshot is
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-h8edy1h7/straight-bar`.
Compare and preserve later changes before recovery. Use the
[snapshot exchange procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
with that backup and `names = ('straight-bar',)`, trigger the old TopBar.qml
watcher if necessary, and verify bar and scale.
