# Partial integrated Island preview

This is a **laboratory preview, not IslandBar or a desktop shell**. It opens a normal Qt Quick window: no layer-shell, reserved screen area, Hyprland IPC, real workspaces, notifications, persistent services or Minflair runtime. It uses the existing adapted IslandLeftPill and IslandBackground; their GPLv3 source and notices are in the [laboratory](../README.md). The center uses an original-contract partial expansion and adapted IslandClock, and the right capsule uses an adapted IslandRightPill; the right idle media/control and tray contents, workspace data and panel data are synthetic, not claims about original assets or appearance. No additional third-party assets were copied.

From the repository root, on a machine with Qt6 QML runtime, QtQuick, QtQuick.Layouts and QtQuick.Effects installed:

```sh
experiments/visual/preview/run.sh
```

Click the vector logo to open; its original click area is disabled while the pill is open. Press **Space** to open/close; press Space during closing to reopen. **I** switches Three-Pill / Single, **P** cycles right preference (`auto`, `music`, `control_center`), **W** toggles synthetic workspace indicators, **J** cycles the synthetic active workspace, **A** toggles animations, **S** toggles seconds, **D** toggles date, **H** toggles 12/24-hour format, **C** toggles the center panel, **R** toggles the right panel, **M** cycles control/paused/playing, **T** toggles the synthetic tray, and **Esc** closes the window. Clicking the clock opens the synthetic center calendar panel; no real calendar is opened. Resize the normal window to explore positioning. These controls are laboratory controls, not a proposed shell interface. On the current laptop `/usr/lib/qt6/bin/qml` and Qt 6.12.0 are present; the launcher uses its normal GUI environment. It does not start automatically during tests. [Qt QML runtime documentation](https://doc.qt.io/qt-6/qtquick-qml-runtime.html).

## Composition and limits

Reference source: Minflair `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, `IslandBar.qml:80-89`, `IslandLeftPill.qml:22-37`, `IslandRightPill.qml:44-45` and `IslandCenterPill.qml:32-41`. The idle height 36, radius 18, gap 10 and edge margin 16 come from these source contracts. The partial center is centered and content-width based (`clock.implicitWidth + 20`) when idle; it interpolates to the synthetic target when open. The adapted right pill derives idle width from media and tray: 36 for control or paused, 58 for playing, and 92 for playing with the two-item synthetic tray. Left/right x use the source's rounding and edge clamping; when space is narrow, clamping does not guarantee no overlap. Top margin 8 is represented in the preview host, not a claim about every Minflair configuration. The fixed local time is 2026-11-16 12:34:56; the captured Qt Text.fontInfo.family reported Geist. Other installations may fall back. Other synthetic panels use a controlled 192×122 target and 160×90 content; the dashboard now derives its target from loaded content plus padding. Radius 32 follows the source. Input progress/target and host completion are deliberately small lab contracts; QML Behaviors in the adapted pill retain their existing 500/250 ms and easing defaults. Pill transforms alter rendered position relative to the logical x property.

Palette roles use `#030107`, `#d1d1d1`, `#a77ef5` and `#f57eb6`; the surrounding `#292630` test backdrop is synthetic. Shadows are disabled consistently because the offscreen effects comparison is still pending. This preview does not validate shadow fidelity, actual assets, real fullscreen/multi-output/focus behavior, or timing equivalence to the full Minflair host. No real laptop screenshot is included.

## Reproducible synthetic captures

Run the historical capture command below in a disposable export. It writes into
the export's versioned `references/` path. The
[`capture-stage40.sh`](capture-stage40.sh) runner for Music transport crops accepts
an explicit new output directory.

```sh
experiments/visual/preview/capture.sh
python -m unittest discover -s tests -v
```

The capture script starts Qt Quick Test with a temporary HOME/XDG, nonexistent session D-Bus, no inherited Wayland/display environment, Qt offscreen/software and `QT_SCALE_FACTOR=1`, and stages twenty-four PNGs in a fresh temporary directory before verifying PNG headers and dimensions and copying them to the reference directory. It checks dimensions and that a capsule differs from the backdrop before saving; it does not change the desktop session. Captures are actual QML-rendered synthetic images, not drawings or definitive golden images. Qt 6.12.0, 1× scale, fixed theme and text were used; font resolution and antialiasing may vary by system. Each capture corresponds to the tracked preview code and the above Minflair revision.

| Image | Scene logical dimensions | State and conditions |
|---|---:|---|
| [center expanded](references/center-expanded.png) | 640×200 | center open, synthetic calendar |
| [center half](references/center-half.png) | 640×200 | center progress 0.5 sampled directly |
| [center compact](references/center-compact.png) | 320×200 | center open in narrow host |
| [idle](references/idle.png) | 640×200 | progress 0, no workspaces |
| [half](references/half.png) | 640×200 | progress 0.5 directly sampled, not a timed animation frame |
| [expanded](references/expanded.png) | 640×200 | progress 1, synthetic dashboard |
| [compact](references/compact.png) | 320×200 | progress 0, narrow host |
| [seconds](references/seconds.png) | 640×200 | progress 0, seconds enabled |
| [date](references/date.png) | 640×200 | progress 0, date enabled |
| [12-hour](references/twelve-hour.png) | 640×200 | progress 0, 12-hour format |
| [media paused](references/media-paused.png) | 640×200 | synthetic paused artwork |
| [media playing](references/media-playing.png) | 640×200 | synthetic art and static equalizer bars |
| [tray](references/tray.png) | 640×200 | playing with two synthetic tray dots |
| [right expanded](references/right-expanded.png) | 640×200 | right panel open, synthetic content |
| [workspaces](references/workspaces.png) | 640×200 | progress 0, five synthetic indicators, workspace 1 active |

An additional [workspace 2 active](references/workspace-alternate.png) capture uses the same 640×200 controlled conditions. Prior references are preserved in [stage15](references/stage15/), [stage12](references/stage12/), [stage13](references/stage13/) and [stage14](references/stage14/). At width 320 an expanded side pill can overlap center, and an expanded center with playing-media width can overlap the right pill in the tested geometry; clamping alone does not prevent it. No minimum width has been imposed. The automated preview test covers a real synthetic click, idle and expanded dimensions, position formulas, workspace toggle, width 320/1280 geometry, animation open/close and interrupted close/reopen. The original/adapted differential tests from stage 11 remain separate and use the original source. The center is a partial source-contract implementation, not the complete original IslandCenterPill. A passing preview does not establish visual equivalence for synthetic calendar, media art, visualizer or tray components. The known separate shadow test may report a skip; it is not a pass.

## Graphics API probe

`experiments/visual/preview/graphics-probe.sh` opens one short-lived normal Qt window and captures only its synthetic QML item using `grabToImage()`. It has an eight-second timeout; it does not capture the desktop or connect to Minflair. The 2026-11-16 run reported `GraphicsInfo.OpenGL` with Qt 6.12.0, Wayland and display scale 1; the previous window manager sized the [stage 16 capture](references/stage16-graphics-window.png) to 940×1016; the updated [fixed-scene capture](references/graphics-window.png) is 640×200. It used the same palette and synthetic content; shadows were disabled. OpenGL identifies the Qt graphics API, not the GPU, driver, hardware acceleration, or shadow equivalence. The font requested was Geist; its resolved family was verified for the offscreen captures, not independently in this graphics run. No pixel equality across backends is asserted.

## Stage 17 shadow comparison

`experiments/visual/preview/shadow-probe.sh` opens one transient normal window and requires ImageMagick `magick` and `compare`. It compares original and adapted shadows with synthetic services and identical fixed parameters, confirms visible changes outside the capsule, and saves [enabled](references/shadow-opengl-on.png) and [disabled](references/shadow-opengl-off.png) 400×180 item captures. The tested Qt 6.12 GraphicsInfo API was OpenGL at display scale 1. This is a single case; software and broader policy, transparency, dimensions and Convex shadows remain pending. Details and candidate host contracts are in the [readiness assessment](../../../docs/visual/island-consolidation-readiness.md). The graphics probe now captures a 640×200 logical scene independently of window-manager resizing; the previous graphics image is [preserved](references/stage16-graphics-window.png).

## Single Island

Press **I** to switch modes; the change immediately closes any synthetic panel. Single hides the lateral pills and shows the reused vector star and clock, plus synthetic bars only while playing. Click the star for the synthetic dashboard, the clock for the synthetic calendar, or the playing bars for the synthetic music panel; all expand the center. Space, C and R also request their respective synthetic panels. **P** cycles the Three-Pill right-side preference; **M** still cycles no media, paused and playing. No system operation occurs. Workspaces and tray preferences are retained while hidden.

Single captures: [idle](references/single-idle.png), [paused](references/single-paused.png), [playing](references/single-playing.png), [seconds](references/single-seconds.png), [date](references/single-date.png), [12-hour](references/single-twelve.png), [expanded](references/single-expanded.png), [compact](references/single-compact.png). The pipeline uses Qt 6.12, offscreen/software, 1×, Geist and the established palette; data and panels are synthetic. Earlier images are preserved in [stage17](references/stage17/). See the [source-contract assessment](../../../docs/visual/island-single-mode.md) for routing and limitations.

## Experimental dashboard

Space or clicking the star opens a synthetic two-column dashboard; in Single it opens in the center. The normal preview defaults to 1280×720 so the full dashboard can fit. `experiments/visual/preview/capture-dashboard.sh` produces validated offscreen 1280×720 captures: [Three-Pill](references/dashboard-three.png), [Single](references/dashboard-single.png), [updated and alternative quote](references/dashboard-current-quote.png), and [no profile](references/dashboard-no-profile.png). All data and actions are synthetic. [Source assessment and limitations](../../../docs/visual/island-dashboard-experiment.md) distinguish the adapted original layout from the lab-owned partial widgets. The earlier 640-wide expanded capture clips this larger panel.

## Experimental calendar

Press **C** or click the clock to open the adapted calendar in the central capsule in either mode. Use the arrow buttons or mouse wheel to change months; click the title when viewing a different month to return to the controlled date, 16 November 2026. The locale is an explicit preview input, default `en_US`; no real agenda is consulted. The tested 320×323 content yields a 352×355 expanded capsule after padding. The full captures are produced by `experiments/visual/preview/capture-calendar.sh`: [Three-Pill](references/calendar-three.png), [Single](references/calendar-single.png), [October](references/calendar-october.png), [December](references/calendar-december.png), [January](references/calendar-january.png), [pt_BR](references/calendar-pt-br.png) and [hover](references/calendar-hover.png). They use Qt 6.12 offscreen/software, 1× scale, Geist and synthetic data; the earlier 200-high captures clip expanded content. The [assessment](../../../docs/visual/island-calendar-experiment.md) explains the original/adapted comparison and limitations. Earlier images are preserved in [stage19](references/stage19/).

## Experimental Control Center and Music

Use **R** for the current right-side panel; **P** changes the right preference, **M** changes synthetic media state, and **I** switches Single/Three-Pill. Control Center tiles, sliders, performance selection and Wi-Fi/Bluetooth pages operate only on the preview's local synthetic state. Music artwork, tracks, seek, controls and visualizer are likewise synthetic. Closing a control page and reopening returns to the main page. Use `experiments/visual/preview/capture-panels.sh` to create controlled 1280×720 Qt software captures. [Control Center](references/control-main.png), [Wi-Fi](references/control-wifi.png), [Bluetooth](references/control-bluetooth.png), [Music playing](references/music-playing-panel.png), and [Music Single](references/music-single.png) are examples. Original icons, album artwork, image masks and all real services remain absent; see the [assessment](../../../docs/visual/island-control-music-experiment.md). Earlier references are preserved in [stage20](references/stage20/).

## Synthetic notifications and OSD

**N** shows a synthetic notification, **B** replaces it with the [synthetic artwork example](../../../docs/visual/island-transient-experiment.md#synthetic-artwork-replacement-demo), **K** shows a critical item, **V** cycles synthetic volume indicators and **O** shows a discrete Caps Lock indicator. Hover pauses notification time; click or swipe dismisses it. These are lab-only interactions; no real notifications or system values are used. `experiments/visual/preview/capture-transient.sh` renders controlled synthetic images, including [notification](references/notification-short.png), [long notification](references/notification-long.png), [OSD](references/osd-volume.png) and [discrete OSD](references/osd-caps.png). [Assessment and limits](../../../docs/visual/island-transient-experiment.md) record the partial source-derived implementation, animation sampling and the deferred Control Center direction. Stage 21 images are preserved in [stage21](references/stage21/).

## Notification detail and geometry quality gate

The notification body now sizes itself from the Qt text actually displayed. `capture-transient.sh` also creates unscaled scene-region detail images with an eight-unit margin: [short](references/detail-notification-short.png), [long](references/detail-notification-long.png), [critical](references/detail-notification-critical.png), [replacement](references/detail-notification-replacement.png), [progress OSD](references/detail-osd-volume.png) and [discrete OSD](references/detail-osd-caps.png). Stage 22 full scenes remain in [stage22](references/stage22/). The [quality gate](../../../docs/visual/island-visual-quality-gate.md) records bounds, negative control, fidelity matrix and remaining differences.

Stage 25: `Y` toggles the synthetic notification history center. Its local data and mute state are independent of temporary popup/OSD fixtures; no system notification service is connected. Reproduce full and unscaled detail renders with `experiments/visual/preview/capture-notification-center.sh`; see [assessment](../../../docs/visual/island-notification-center-experiment.md).

Stage 26: press **F2** to toggle the synthetic Launcher. Typing, arrows, Enter and Escape operate inside the preview; activations only record inert intents. Run `experiments/visual/preview/capture-launcher.sh` to reproduce isolated captures. Details and limitations are in the [Launcher experiment](../../../docs/visual/island-launcher-experiment.md).

Stage 27: **F3** opens/closes the synthetic Clipboard, with fictitious text/image entries. Enter emits an inert local intent and Delete removes a fixture; no clipboard history or system clipboard is accessed. Reproduce captures with `experiments/visual/preview/capture-clipboard.sh`. See [Clipboard assessment](../../../docs/visual/island-clipboard-experiment.md).

Stage 28: **F4** toggles the inert Power Menu and **F5** the inert Screenshot menu. Actions only record local intents; synthetic recording changes no system state. Reproduce QML captures with `experiments/visual/preview/capture-action-menus.sh`. See [action menu assessment](../../../docs/visual/island-action-menus-experiment.md).

Stage 29: **F6** toggles synthetic System Usage. CPU, memory, disks and GPUs are fictitious fixtures; selectors do not access hardware. Reproduce isolated captures with `experiments/visual/preview/capture-system-usage.sh`; see the [System Usage assessment](../../../docs/visual/island-system-usage-experiment.md).

Stage 30: **F7** toggles the first fictitious tray menu; with T enabled, clicking either existing synthetic tray circle opens its associated menu. Menus open in the center and use only local data. The original has no established complete keyboard-navigation contract for these menus; use the mouse to navigate. Reproduce isolated captures with `experiments/visual/preview/capture-tray-menu.sh`. See the [tray menu assessment](../../../docs/visual/island-tray-menu-experiment.md).

Stage 31: **F8** opens the synthetic Wallpaper Selector. Search, arrows, Page Up/Down, Home/End, Enter and Escape operate within the preview; selection records an inert local ID only. See the [assessment](../../../docs/visual/island-wallpaper-experiment.md), including the software-renderer mask fallback and compact viewport limitations. Reproduce isolated renders with `experiments/visual/preview/capture-wallpaper.sh`.

Stage 32: the [consolidated visual audit](../../../docs/visual/island-visual-v1-audit.md) records bounded evidence, open defects and remaining gates. Run `experiments/visual/preview/audit32.sh` for the isolated compact geometry/font probe and `python experiments/visual/preview/audit32/reproduce.py` to rerun capture pipelines in a disposable copy. Neither invokes a live compositor or real services. The resulting compact image demonstrates an unresolved issue; it is not a golden reference.

Stage 33: compact Calendar and Wallpaper layouts use the viewport available to the laboratory; Wallpaper retains 240 × 162 cards and displays one through four. Some other center panels use a bounded viewport and horizontal action-menu scrolling. Inactive overlapping pills are hidden while the active surface has priority. Dashboard, Music, System Usage, provisional Control Center and wide transients remain incomplete in compact widths; see [compact geometry](../../../docs/visual/island-compact-geometry.md). Reproduce new isolated screenshots with `experiments/visual/preview/capture-compact.sh`; stage-32 images are historical and should not be overwritten.

Stage 34: Dashboard, Music, System Usage and an external wrapper around the unchanged provisional Control Center have experimental compact presentations. Transient notifications and OSD now limit width to the viewport. See the [compact geometry report](../../../docs/visual/island-compact-geometry.md#stage-34--additional-compact-layouts) for verified cases and remaining accessibility coverage. Run `experiments/visual/preview/capture-stage34.sh` for isolated synthetic captures; no real desktop services are used.

Stage 35: [risk-based compact accessibility validation](../../../docs/visual/island-compact-geometry.md#stage-35--risk-based-compact-accessibility-validation) exercises actual scrolling, clicks, keyboard input, device popups and selected interrupted transitions in an isolated Qt window. Run `python -m unittest discover -s tests -p 'test_compact35.py' -v` for the focused tests and `experiments/visual/preview/capture-stage35.sh` for the three synthetic 320×720 captures. These checks do not establish compositor or layer-shell behavior.

Stage 36: [capture reproducibility diagnosis](../../../docs/visual/island-capture-reproducibility.md) distinguishes PNG bytes from exact decoded RGBA pixels and records remaining between-process differences. Run `python experiments/visual/preview/audit36/repeat.py --runs 5 --output /tmp/island-capture-run` using a new output directory; the diagnostic works in a disposable copy and does not overwrite historical references. Static Wallpaper captures explicitly suppress the blinking cursor while retaining input focus. V32-02 remains partially resolved.

Stage 37: the [render-state investigation](../../../docs/visual/island-capture-reproducibility.md#stage-37--visual-state-snapshots-and-render-synchronization) extends the existing repeat tool with optional visual snapshots, selected priority cases and mapped region crops. An explicit requested-frame probe still showed cross-process pixel differences; V32-02 remains partially resolved. These diagnostics use disposable, synthetic offscreen fixtures and do not change normal preview behavior.

Stage 38: [bounded software-composition results and visual-evidence policy](../../../docs/visual/island-capture-reproducibility.md#stage-38--bounded-software-composition-investigation) classify specific fixtures by demonstrated evidence. Selected Music/Wallpaper samples differed already in the Qt-exposed image before PNG save, and the cause remains unknown. Exact RGBA comparison remains available; visually useful captures with observed differences are not exact goldens.

Stage 39: the [icon-fidelity inventory](../../../docs/visual/island-icon-fidelity.md) documents ten priority elements and asset provenance. Launcher, Clipboard and Wallpaper now share one project-drawn 16×16 search icon instead of a font-dependent glyph; it is a visual substitute, not a copied Minflair SVG. Other icon fidelity remains partial and no real services or icons of installed applications are used.

Stage 41: All Music transport controls use project-drawn Canvas symbols. Reproduce synthetic offscreen crops with `experiments/visual/preview/capture-stage40.sh --output /tmp/island41-new-output`; the destination must not already exist and cannot be within historical references. [The transport assessment](../../../docs/visual/island-icon-fidelity.md#stage-41--shuffle-loop-and-capture-safety) records provenance, interaction tests and category-B capture limits.

Stage 42 refines the synthetic right-idle settings and music symbols without real artwork or services. The [before/after comparison and reproduction conditions](../../../docs/visual/island-icon-fidelity.md#stage-42--idle-controls-and-synthetic-media) use disposable exports because `capture.sh` writes to its own reference directory; do not run that historical script against the working repository when preserving references.

Stage 43 refines synthetic Notification Center icons while retaining visible action labels and native accessible names. See [the evidence and reproduction conditions](../../../docs/visual/island-icon-fidelity.md#stage-43--notification-center-symbols). `capture-notification-center.sh` writes to its own references: use disposable exports to avoid overwriting historical captures.

Stage 44 shares project-drawn close, chevron and check symbols among the existing synthetic panels, retaining their distinct actions. [Evidence and capture instructions](../../../docs/visual/island-icon-fidelity.md#stage-44--navigation-and-menu-marks) use disposable exports; historical capture scripts write into their own reference directories.

Stage 45 consolidates the [icon fidelity disposition](../../../docs/visual/island-icon-fidelity.md#stage-45--consolidated-icon-audit). Consumer-sized navigation marks are tested at 1× and 2× in isolated Qt Quick; source-raster, compositor and assistive-client limitations remain. V23-03 is partially resolved with the active icon-refinement round concluded, subject to user review.
