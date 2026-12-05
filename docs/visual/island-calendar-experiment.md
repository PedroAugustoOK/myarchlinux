# Island calendar experiment — stage 20

Experimental Qt Quick preview; no agenda data, network, operating-system services or production shell. The Minflair reference is `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. `IslandComponents.qml` loads `CalendarModule.CalendarWidget` for `calendar`; the same adapted component is used by the central Loader in Three-Pill and Single. The original `CalendarWidget.qml` is preserved byte-for-byte with SHA-256 `75234a58ac1c5602adc9380e5c00e281a6fd8f233ae61bc6e854e8399fc9b5e2` in the [GPLv3 laboratory inventory](../../experiments/visual/README.md); no file-specific author notice was present. The derivative is clearly marked and separate.

The adaptation preserves `ColumnLayout`, header, `DayOfWeekRow`, `MonthGrid`, delegates, 40×36 cell implicit dimensions, 24×24 navigation controls, source hover and wheel handling, and 320 logical-unit implicit width. A small CalendarText supplies the pertinent Geist/font-size/foreground contract of ThemedText with scale 1. Theme colors are explicit lab inputs; the dark background hover color retains the source's foreground/accent blend. No fonts or graphics were copied. Runtime time, theme and Constants services are replaced by explicit controlled inputs. `today`, initial month, year and reset all use the same supplied date rather than the original mixture of SystemInfoService and `new Date()`; this is an intentional determinism change. Tests supply 2026-11-16 12:34:56 and locales `en_US`/`pt_BR`. Month rollover, today reset, disabled/current-month title, actual click and wheel events and hover for in-month versus adjacent cells are covered. Closing destroys the loaded item; reopening initializes the synthetic month again.

The host takes the calendar's implicit size plus 16 padding on each side. For the tested Qt 6.12 case, the content is 320×323 and expanded capsule is 352×355 logical units, radius 32. Values follow the component rather than a fixed 352 exception; other panels keep their own sizing. At width 320 the capsule extends beyond its viewport; no responsive policy is introduced. Existing panel animations are unchanged. The user previously reported smoothness, but no frame-by-frame animation equivalence or new FPS measurement was made.

## Differential evidence and reproduction

The original file runs unmodified with minimal inert theme, Constants and SystemInfoService stubs. The differential test fixes both components to November 2026, the same system locale (`Qt.locale()` under LANG=C), Geist at scale 1, foreground, accent, background and Qt 6.12 offscreen/software backend. It compares width, height, month/year navigation and every pixel after positive visible-content checks; zero differing pixels were observed for that static condition. This does not establish equality under all locales, hover states, real services, renderers or animation timing. The source's original initial/reset clock behavior deliberately differs from the controlled adaptation. The existing offscreen software shadow comparison remains skipped.

`experiments/visual/preview/capture-calendar.sh` uses a fresh temporary HOME/XDG, nonexistent D-Bus, offscreen/software, scale 1, 1280×720 and fixed synthetic time. It checks visible calendar, current-day highlight, title, geometry and PNG integrity before copying. Geist was reported by the clock fixture. Available captures: [Three-Pill November](../../experiments/visual/preview/references/calendar-three.png), [Single November](../../experiments/visual/preview/references/calendar-single.png), [October](../../experiments/visual/preview/references/calendar-october.png), [December](../../experiments/visual/preview/references/calendar-december.png), [January 2027](../../experiments/visual/preview/references/calendar-january.png), [pt_BR](../../experiments/visual/preview/references/calendar-pt-br.png), and [hover](../../experiments/visual/preview/references/calendar-hover.png). Prior references are preserved in `references/stage19/`. Captures have no real calendar, notifications or private content. [Qt DayOfWeekRow](https://doc.qt.io/qt-6/qml-qtquick-controls-dayofweekrow.html) and [Qt MonthGrid](https://doc.qt.io/qt-6/qml-qtquick-controls-monthgrid.html) supply locale-driven native calendar presentation.

Final verification: `python -m unittest discover -s tests -v` reported 9 Python tests passed; nested differential tests reported 47 passed, zero failed, one skipped (the existing software-shadow precondition), and integrated preview tests reported 18 passed, zero failed and zero skipped. The existing fixture WidgetLoader `enabled` override warning remains. The calendar capture runner reported nine passes including setup and cleanup, and the existing preview capture runner reported 26 passes. The tests exercise actual Qt Quick Test mouse-wheel and hover events in the isolated offscreen environment; they do not assert real desktop input behavior.

## Paired Calendar pointer and hover roles

The [paired Calendar fixture](../../tests/qml/tst_calendar.qml)
uses the existing fixed 2026-11-16 input and the common Qt locale.
Actual next and previous clicks and vertical wheel events navigate
from November through December to January 2027 and back. Both
title labels use the accent away from the current month and the
foreground role on return.

The compared weekday label shares muted color, font family and
size. On pointer entry an ordinary current-month cell uses the
secondary surface. An adjacent-month cell keeps its transparent
fill. The fixed current day keeps its accent fill and bold
background-colored text. These cases compare Qt roles under the
stated pointer events. The source's live-time reset path stays
outside the fixture.

The focused Qt 6.12.1 offscreen/software Calendar check reported
four passes. The complete isolated suite reported 19 Python,
160 differential Qt, 148 integrated Qt and 18 compact Qt passes
with zero failures and the known software-shadow skip.

## Compact Calendar keyboard navigation

In both laboratory host layouts, Tab reaches the Calendar and shows an
accent outline around its existing header. Left and Right reuse the
pointer controls' month transition, and Home returns to the month supplied
by the synthetic clock. Opening or reopening Calendar preserves the
current focus. Reopening restores the current month.

The [compact Qt checks](../../tests/compact35/tst_access.qml) use a 320-unit
window and the fixed November 2026 date. They verify the focus indicator,
December-to-January rollover and return, and Home reset in the English
and Brazilian Portuguese fixtures. Focused examples passed at scale
factors 1, 1.25, 1.5 and 2. The pre-change test failed to reach Calendar
with Tab. The existing [paired snapshot and pointer tests](../../tests/qml/tst_calendar.qml)
reported four passes, including exact agreement for the unfocused
November composition under the declared fixture conditions.
