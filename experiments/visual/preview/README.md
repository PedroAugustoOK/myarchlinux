# Partial integrated Island preview

This is a **laboratory preview, not IslandBar or a desktop shell**. It opens a normal Qt Quick window: no layer-shell, reserved screen area, Hyprland IPC, real workspaces, notifications, persistent services or Minflair runtime. It uses the existing adapted IslandLeftPill and IslandBackground; their GPLv3 source and notices are in the [laboratory](../README.md). The center uses an adapted IslandClock; the right capsule, purple logo marker, workspace indicators and dashboard text are synthetic placeholders, not claims about original assets or appearance. No additional third-party assets were copied.

From the repository root, on a machine with Qt6 QML runtime, QtQuick, QtQuick.Layouts and QtQuick.Effects installed:

```sh
experiments/visual/preview/run.sh
```

Click the purple marker to open; its original click area is disabled while the pill is open. Press **Space** to open/close; press Space during closing to reopen. **W** toggles synthetic workspace indicators, **A** toggles animations, **S** toggles seconds, **D** toggles date, **H** toggles 12/24-hour format, and **Esc** closes the window. Clicking the clock emits a laboratory calendar request only; no calendar is opened. Resize the normal window to explore positioning. These controls are laboratory controls, not a proposed shell interface. On the current laptop `/usr/lib/qt6/bin/qml` and Qt 6.12.0 are present; the launcher uses its normal GUI environment. It does not start automatically during tests. [Qt QML runtime documentation](https://doc.qt.io/qt-6/qtquick-qml-runtime.html).

## Composition and limits

Reference source: Minflair `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, `IslandBar.qml:80-89`, `IslandLeftPill.qml:22-37`, `IslandRightPill.qml:44-45` and `IslandCenterPill.qml:32-41`. The idle height 36, radius 18, gap 10 and edge margin 16 come from these source contracts. The partial center is centered and content-width based (`clock.implicitWidth + 20`); the right placeholder is 36 wide. Left/right x use the source's rounding and edge clamping; when space is narrow, clamping does not guarantee no overlap. Top margin 8 is represented in the preview host, not a claim about every Minflair configuration. The fixed local time is 2026-11-16 12:34:56; the captured Qt Text.fontInfo.family reported Geist. Other installations may fall back. Expanded target 192×122 with radius 32 and panel 160×90 are controlled synthetic inputs, not universal upstream widget sizes. Input progress/target and host completion are deliberately small lab contracts; QML Behaviors in the adapted pill retain their existing 500/250 ms and easing defaults. Pill transforms alter rendered position relative to the logical x property.

Palette roles use `#030107`, `#d1d1d1`, `#a77ef5` and `#f57eb6`; the surrounding `#292630` test backdrop is synthetic. Shadows are disabled consistently because the offscreen effects comparison is still pending. This preview does not validate shadow fidelity, actual assets, real fullscreen/multi-output/focus behavior, or timing equivalence to the full Minflair host. No real laptop screenshot is included.

## Reproducible synthetic captures

```sh
experiments/visual/preview/capture.sh
python -m unittest discover -s tests -v
```

The capture script starts Qt Quick Test with a temporary HOME/XDG, nonexistent session D-Bus, no inherited Wayland/display environment, Qt offscreen/software and `QT_SCALE_FACTOR=1`, and stages eight PNGs in a fresh temporary directory before verifying PNG headers and dimensions and copying them to the reference directory. It checks dimensions and that a capsule differs from the backdrop before saving; it does not change the desktop session. Captures are actual QML-rendered synthetic images, not drawings or definitive golden images. Qt 6.12.0, 1× scale, fixed theme and text were used; font resolution and antialiasing may vary by system. Each capture corresponds to the tracked preview code and the above Minflair revision.

| Image | Scene logical dimensions | State and conditions |
|---|---:|---|
| [idle](references/idle.png) | 640×200 | progress 0, no workspaces |
| [half](references/half.png) | 640×200 | progress 0.5 directly sampled, not a timed animation frame |
| [expanded](references/expanded.png) | 640×200 | progress 1, synthetic dashboard |
| [compact](references/compact.png) | 320×200 | progress 0, narrow host |
| [seconds](references/seconds.png) | 640×200 | progress 0, seconds enabled |
| [date](references/date.png) | 640×200 | progress 0, date enabled |
| [12-hour](references/twelve-hour.png) | 640×200 | progress 0, 12-hour format |
| [workspaces](references/workspaces.png) | 640×200 | progress 0, three synthetic indicators |

Prior stage-12 references are preserved in [stage12](references/stage12/). At width 320 an expanded left pill overlaps the center in the tested geometry; clamping alone does not prevent it. No minimum width has been imposed. The automated preview test covers a real synthetic click, idle and expanded dimensions, position formulas, workspace toggle, width 320/1280 geometry, animation open/close and interrupted close/reopen. The original/adapted differential tests from stage 11 remain separate and use the original source. A passing preview does not establish visual equivalence for synthetic center/right components. The known separate shadow test may report a skip; it is not a pass.
