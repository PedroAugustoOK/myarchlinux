> **Stage 14 update:** the original-based right pill and synthetic media/tray are integrated into the [partial preview](../../experiments/visual/preview/README.md); see [differential assessment](island-right-pill-experiment.md). Real children and shadows remain unverified.

> **Stage 12 update:** a [partial integrated Island preview](../../experiments/visual/preview/README.md) and synthetic captures are available. Center/right and contents remain placeholders; no shadow fidelity or complete IslandBar is claimed.

> **Stage 11 update:** a bounded original/adapted IslandLeftPill comparison is documented in the [pill experiment](island-left-pill-experiment.md); synthetic content and missing shadow fidelity limit its conclusions.

> **Prompt 08 update:** selective visual-code reuse is now approved for the bounded experimental scope; see the [GPLv3 decision](../decisions/0001-visual-reuse-gplv3.md) and [extraction report](visual-extraction-experiment.md). The source-derived specification below remains historically accurate; it is not production approval.

# Minflair visual specification for MyArchLinux — review draft

Reference source: Minflair `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`.
This review draft describes the reference and the authorized synthetic
laboratory. SOURCE-CONFIRMED identifies a finding in the pinned code.
VERIFIED ISOLATED identifies an executed QML comparison with the stated
inputs. A raster claim identifies the fixture and renderer. DOCUMENTED
indicates an upstream statement, INFERRED an interpretation, and PENDING
an unresolved question. The diagrams are original schematic reconstructions.

## Current Island Visual v1 evidence

This section summarizes published evidence through laboratory
revision `3aeb0778985a686b313361ada1526b24167305e9` on 2026-12-01.
Individual reports identify each measurement. Most checks use isolated Qt 6.12 software rendering
and synthetic service inputs. The private effect fixtures use CPU-backed
OpenGL and Vulkan. The [roadmap](../../ROADMAP.md) tracks each defect,
and the [project state](../../PROJECT_STATE.md) records the approved
scope.

| Area | Verified under the declared inputs | Evidence |
|---|---|---|
| Island geometry and movement | Paired left, center and right pills agree on selected geometry, directions and intermediate progress. The center fixture compares geometry at eight landmarks in each direction. | [Side pills](island-left-pill-experiment.md#paired-motion-samples), [center pill](island-center-expansion.md#paired-center-pill-motion) |
| Host handoff and compact layout | Seven paired routing and settled-close cases cover center and side targets, Single mode and media preferences. Synthetic compact bounds cover 320 through 1920 logical units where exercised, including software-rendered subsets at 1.25×, 1.5× and 2×. A queued compact handoff assigns Qt typing to the latest input panel. Wallpaper recovers after the sampled Loader close phases. Tray and System Usage have separate Qt keyboard and popup evidence. | [Host](island-center-expansion.md#paired-island-host-handoff), [queued focus](island-center-expansion.md#compact-latest-panel-input-focus), [Loader recovery](island-wallpaper-experiment.md#bounded-wallpaper-loader-lifecycle-diagnostic), [compact](island-compact-geometry.md#stage-35--risk-based-compact-accessibility-validation), [scale 2](island-compact-geometry.md#offscreen-compact-geometry-at-scale-two), [fractional scales](island-compact-geometry.md#offscreen-compact-geometry-at-fractional-scales), [tray](island-tray-menu-experiment.md#v32-03-keyboard-navigation), [selectors](island-system-usage-experiment.md#v32-05-selector-surfaces-and-popup-bounds) |
| Dashboard | Both wide fixtures measure 714 × 367. At 440 units the layouts share card order and spacing. Tested child roles cover profile text and statistics, contribution cells and header, update states and quote typography. Compact wheel routing yields to the containing Dashboard at the horizontal boundary. Quote replacement has paired fade samples. A wide raster grid recorded differences at 3,624 of 16,468 positions. | [Composition](island-dashboard-experiment.md#paired-dashboard-composition), [wide raster](island-dashboard-experiment.md#wide-dashboard-raster-samples), [quote](island-dashboard-experiment.md#v23-05-matched-quote-typography), [profile header](island-dashboard-experiment.md#paired-dashboard-profile-header-roles), [contribution cells](island-dashboard-experiment.md#v23-05-matched-contribution-colors), [contribution header](island-dashboard-experiment.md#paired-contribution-card-header), [wheel routing](island-dashboard-experiment.md#paired-contribution-wheel-routing), [quote motion](island-dashboard-experiment.md#paired-dashboard-quote-replacement-motion) |
| Notification and OSD | Paired title and body text, replacement trajectories, hover timing, horizontal gestures and artwork masks have separate evidence. Progress and discrete OSD tests cover geometry, text and muted roles. | [Text](island-transient-experiment.md#matched-notification-text-evidence), [replacement](island-transient-experiment.md#paired-replacement-trajectories), [hover timing](island-transient-experiment.md#paired-transient-hover-timing), [horizontal drag](island-transient-experiment.md#paired-transient-horizontal-drag), [artwork](island-transient-experiment.md#synthetic-artwork-replacement-demo), [progress OSD](island-transient-experiment.md#paired-progress-osd), [discrete OSD](island-transient-experiment.md#paired-discrete-osd) |
| Notification history | Matching foreground and muted roles cover the title, zero/one/two counts and empty-state labels at 400 and 260 units with inert collaborators. The 260-unit empty fade was sampled in both directions and during reversal. The laboratory supports keyboard header actions and expansion of the sampled group. | [History text](island-notification-center-experiment.md#paired-notification-history-text-roles), [empty fade](island-notification-center-experiment.md#paired-notification-history-empty-fade), [group keyboard toggle](island-notification-center-experiment.md#compact-notification-group-keyboard-toggle) |
| Other motion and typography | Logo intro and counter-rotation, Music bars, Usage ring fill and drain, and notification group motion were sampled. The group comparison covers chevron rotation and geometric reveal of one equal-height synthetic child. Matching profile, update, metric and quote text applies to the tested Geist and synthetic palette inputs. | [Logo](island-fidelity-refinement.md#paired-logo-motion), [Music](island-control-music-experiment.md#paired-music-visualizer-motion), [Usage ring](island-system-usage-experiment.md#paired-system-usage-ring), [metric text](island-system-usage-experiment.md#paired-metric-typography), [group chevron](island-notification-center-experiment.md#paired-group-chevron-rotation), [child clipping](island-notification-center-experiment.md#paired-notification-group-child-clipping) |
| Calendar | Paired pointer and wheel events cover the December–January boundary at a fixed date. Weekday, current-day and hover roles match within the fixture. The laboratory Calendar supports Tab, Left, Right and Home in both compact host routes. | [Calendar pointer roles](island-calendar-experiment.md#paired-calendar-pointer-and-hover-roles), [keyboard navigation](island-calendar-experiment.md#compact-calendar-keyboard-navigation) |
| Launcher results | The paired 44-unit result uses matching 12-unit title/subtitle roles. A third-width subtitle cap keeps the sampled title visible at 260 units. | [Result roles](island-launcher-experiment.md#paired-launcher-result-text-roles) |
| Clipboard text rows | Both 44-unit rows use the tested foreground and selected accent roles, elide the long entry at 260 units and emit the matching synthetic item identifier. | [Clipboard text](island-clipboard-experiment.md#paired-clipboard-text-row-roles) |
| Music metadata | The paired title and artist share typography and blank-media-metadata fallbacks. A long lab title elides at the 256-unit allocation. Typewriter prefixes and an interrupted replacement have paired motion samples. | [Metadata](island-control-music-experiment.md#paired-music-metadata-text-roles), [title motion](island-control-music-experiment.md#paired-music-title-typewriter-motion) |
| Music progress | With a synthetic 240-second duration, the reference and 320-unit laboratory panel agree on settled track height and thumb size at idle, hover and press. The compact midpoint seek emits a local intent. Track hover transitions agree at sampled time landmarks. | [Progress interaction](island-control-music-experiment.md#paired-music-progress-interaction), [track motion](island-control-music-experiment.md#paired-music-track-hover-motion) |
| Music transport | A paired 410-unit panel measures surface size, settled pointer feedback and missing-media state for all five buttons. The side icon boxes match. | [Transport appearance](island-control-music-experiment.md#paired-music-transport-appearance) |
| Masks and shadows | Positive and negative raster controls support the sampled Wallpaper, Music art, notification art, Island shadow and standalone Convex layer effects. | [Wallpaper](island-wallpaper-experiment.md#private-wayland-validation), [Music art](island-control-music-experiment.md#v23-04-synthetic-cover-art), [Island shadow](codex-shadow-diagnostics.md#private-wayland-island-shadow-comparison), [Convex shadow](codex-shadow-diagnostics.md#private-wayland-convex-layer-comparison) |

### Measured differences for owner review

| Choice in the laboratory | Measured consequence |
|---|---|
| Queue the newest panel request during close | Dashboard → Control Center → Calendar skips opening Control Center in the lab. The reference host applies each requested target immediately. [Trace](island-center-expansion.md#paired-island-host-handoff) |
| Keep the extra application line and a consistent entry direction | The line adds 12 units in both widths. In the B-to-A replacement the reference enters from above and the lab enters from below. [App label](island-transient-experiment.md#application-label-layout-evidence), [timing](island-transient-experiment.md#paired-replacement-trajectories) |
| Use a distinct Music badge palette | The badges agree on geometry and type. The lab uses an opaque configured surface and a different dark text color on the shared unconfigured accent surface. [Badge roles](island-control-music-experiment.md#paired-music-player-badge-roles) |
| Keep the lab's simpler Music transport feedback | The four side surfaces are 28 units and stay transparent on hover. In the reference they are 36 or 38 units, show a secondary fill on hover, and enlarge the icons by 15%. With no media the lab side icons stay opaque while the reference dims them to 40%. The lab center button grows 5% with media and stays accent-colored when disabled. In the reference it stays at its original scale on hover and remains enabled to request player launch. [Transport comparison](island-control-music-experiment.md#paired-music-transport-appearance) |
| Keep native Qt pointer seeking in the Music slider | At quarter and three-quarter track positions the pressed handle travel yields earlier and later seeks respectively than the source MouseArea. Tab reaches the native Slider from each measured compact host route. Focused Left and Right send synthetic seek intents. [Compact mapping](island-control-music-experiment.md#compact-music-seek-mapping-and-keyboard), [host keyboard reach](island-control-music-experiment.md#compact-music-host-keyboard-reach) |
| Dismiss on an upward drag within a transient | The lab removes the notification during the sampled inside drag. The reference keeps its hover lock and retains the entry. [Upward drag](island-transient-experiment.md#paired-transient-upward-drag) |
| Preserve arrivals during history clear-all | The lab captures the original IDs and keeps an entry arriving during the animation. Its live count and right slide differ from the paired reference. [Clear-all comparison](island-notification-center-experiment.md#paired-notification-history-clear-all-motion) |
| Use a separate expand and dismiss action in history rows | The lab body expands its text and the close mark dismisses it. The source body starts dismissal. The paired removal probe observed different fade progress and callback timing. [Individual removal](island-notification-center-experiment.md#individual-notification-removal) |
| Use one known artwork box for the replacement demo | The lab uses 42 units. The paired reference cases used 29 for a one-line body and 42 for a two-line body. [Reference mask](island-transient-experiment.md#private-notification-artwork-reference), [demo](island-transient-experiment.md#synthetic-artwork-replacement-demo) |
| Slide Clipboard text rows during removal | The source content x stays near zero in the sampled 260-unit fixture despite its declared displacement. The lab slides right while height, opacity and scale follow comparable curves during the sampled interval. [Removal motion](island-clipboard-experiment.md#paired-clipboard-text-removal-motion) |
| Use opaque idle and hover borders in Wallpaper cards | The paired 240 × 162 cards share their title roles and two-unit selected accent border. The reference uses the theme border while idle and 35% foreground on hover. [Wallpaper cards](island-wallpaper-experiment.md#paired-wallpaper-card-title-and-border-roles) |
| Use brighter search placeholders and wider icon gaps in Launcher and Wallpaper | Each pair shares typography and foreground. With equal allocations the lab text begins seven units further right and uses an opaque search surface. [Launcher search](island-launcher-experiment.md#paired-launcher-search-text-and-focus), [Wallpaper search](island-wallpaper-experiment.md#paired-wallpaper-search-text-and-focus) |
| Use a brighter disabled label in tray rows | The lab uses opaque muted text, and the reference uses 40% foreground. With equal synthetic entries both sides elide at 112 units and suppress disabled clicks. [Tray row comparison](island-tray-menu-experiment.md#paired-tray-row-text-roles) |
| Preserve the contribution-grid position when refreshed data has the same length | The source returns to the latest column. The lab keeps the sampled 28-unit reading position. Both return to the end after growth or resizing. [Refresh position](island-dashboard-experiment.md#paired-contribution-refresh-position) |
| Use the opaque card surface at the outer ends of the contribution-grid fades | Both sides use 24-unit overlays and four-unit visibility thresholds in the sampled widths. The lab edge darkens the accent cell more than the translucent source edge. [Fade comparison](island-dashboard-experiment.md#paired-contribution-grid-edge-fades) |
| Keep a separate quote surface and compact scrolling | At equal vertical allocation the lab is 27 units taller. The quote shell adds 32 units and the other card heights account for the remainder. The last card is reachable in the tested 260-unit viewport. The wide sample confirms that the source quote exposes the backdrop and the lab quote has a visible card fill. In the aligned quote crops, 2,410 of 2,415 raster sample positions differ. [Composition](island-dashboard-experiment.md#paired-dashboard-composition), [surface samples](island-dashboard-experiment.md#paired-dashboard-composition-surfaces), [wide raster](island-dashboard-experiment.md#wide-dashboard-raster-samples) |
| Keep project-drawn marks and software artwork stand-ins | Individual source SVG provenance and the remaining raster differences require review. The stand-ins have their own software evidence and the effect path has private RHI evidence. [Icon disposition](island-icon-fidelity.md#stage-45--consolidated-icon-audit), [Wallpaper fallback](island-wallpaper-experiment.md#rendering-and-limits) |

The laboratory Dashboard supports [compact keyboard access to the contribution grid, Updates button and quote](island-dashboard-experiment.md#compact-dashboard-keyboard-controls).
The laboratory history supports [keyboard access to expanded-group children](island-notification-center-experiment.md#compact-keyboard-access-to-grouped-notifications)
at 320 × 360 in both preview routes, including focus restoration when
the group collapses. [Delete](island-notification-center-experiment.md#keyboard-dismissal-of-a-grouped-notification)
uses the synthetic dismissal action and returns focus to the group
header or Mute after regrouping.
The [short Launcher viewport](island-launcher-experiment.md#keyboard-actions-in-a-short-viewport)
keeps the keyboard-selected action visible at 320 × 220 through
resize and expansion of the result row.
The [short System Usage viewport](island-system-usage-experiment.md#keyboard-selectors-in-short-windows)
reveals the focused storage or GPU selector and fits its popup in
the measured 320 × 360 scene.
The paired [Dashboard busy animations](island-dashboard-experiment.md#paired-dashboard-busy-animations)
agree at the sampled visible angles. If the profile returns while
fetching, the laboratory ring restarts at zero while the reference
continues from its hidden rotation.
The [wide Dashboard review capture](../../experiments/visual/preview/references/dashboard-wide-paired-review.png)
places the settled, inert source and laboratory panels alongside one
another. [Fixture and capture conditions](island-dashboard-experiment.md#wide-dashboard-review-capture).

These differences are recorded for review. The owner retains visual
acceptance and product decisions under the [approved scope](../decisions/0002-project-principles-and-scope.md).
The [current quality gate](island-visual-quality-gate.md#current-island-visual-v1-gate) remains open.
Layer-shell focus, real output ownership and scale, physical graphics,
performance and service integration require separate evidence and
applicable authorization. Capture reproducibility retains its
[existing evidence policy](island-capture-reproducibility.md).

The complete standard run at the review revision reported 19 Python,
163 differential Qt, 148 integrated Qt and 22 compact Qt passes with
zero failures and one known software-shadow skip. The private effect probe reports 17
passes per backend. Reproduction and the reduced environment are
described in the [validation guide](../project/CHATGPT.md#validation-environments).

## Initial source study

On the laptop, `hyprctl -j monitors` reported one active output, mode 1920×1080 and scale 1; this is monitor metadata, not evidence of the active bar style, theme, font, fullscreen state or rendered pixels. Source references below are relative to `config/quickshell/` at the pinned revision. QML dimensions are logical units, not measured physical pixels. Any value depending on content, font metrics, state, output scale or theme is shown as an expression or conditional, not a fixed screenshot measurement.

## Visual principles, derived from source

- INFERRED: a shared language emerges from dark/light palette roles, rounded elements, small bold text and compact status indicators, but Convex builds a connected top-edge contour while Island separates content into expandable capsules. This interpretation needs real visual review.
- SOURCE-CONFIRMED: each design ties container dimensions to content and state; spacing and duration are partly centralized but many component-specific constants remain inline. `Core/Constants.qml:9-33`, `Styles/Convex/ConvexCenter.qml:35-71`, `Styles/Island/IslandCenterPill.qml:32-68`.
- SOURCE-CONFIRMED: idle information yields space to a widget, notification or OSD using progress-dependent fading and geometric interpolation; this movement is also tied to state completion. Not all state transitions or frame pacing are verified dynamically.
- Separate **structural identity**—geometry, spacing, type hierarchy, state and motion—from **chromatic identity**—palette, contrast, alpha and accent. User approval is needed to decide which exact reference properties to reproduce.

## Shared visual tokens

| Token / group | Value or expression | Consumers / condition | Evidence |
|---|---|---|---|
| size3Xs, 2Xs, Xs, Sm, Md, Lg, Xl, 2Xl, 3Xl, 4Xl, 5Xl | 2, 4, 8, 12, 14, 16, 20, 24, 32, 40, 48 logical units | padding, icon/text and shape inputs; not all sizes are margins | SOURCE-CONFIRMED `Core/Constants.qml:10-20` |
| barWidgetHeight | 28 | Convex shared capsules/workspace elements | `Core/Services/SettingsService.qml:41`, `Bar/Components/BarRightSection.qml:40-53` |
| Island height/radius | `32+4=36`; idle radius `36/2=18` | idle pills under default constants | `Core/Constants.qml:24-26`, `Styles/Island/IslandBar.qml:86-90` |
| Duration factor | `1/max(0.1, animationSpeedFactor)` if animations enabled, game mode off and power profile not power-saver; otherwise 0 | affects visual timings and completion | `Core/Constants.qml:27-33` |
| animation durations | round(base × factor): ultra-fast 100, fast 150, normal 250, slow 350, ultra-slow 400, expressive 500 ms | values are not universal fixed durations; enabled flags and 0-duration Qt behavior vary | same evidence |
| default font | `SettingsService.fontFamily` defaults Geist; font scale 1 | `ThemedText` default 12 × scale, rounded, `font.pixelSize`; style-specific text can override | `Core/Services/SettingsService.qml:23-27`, `Core/Constants.qml:9`, `Core/Components/ThemedText.qml:5-10` |
| dark default palette | bg `#030107`, fg `#d1d1d1`, accent `#a77ef5`, complementary `#f57eb6` | fallback palette, not proof of active laptop palette | `Core/Theme.qml:11-19` |
| light default palette | bg `#e8dbff`, fg `#1e1a2e`, accent `#7040e8`, complementary `#e840a1` | fallback light scheme; active selection unobserved | `Core/Theme.qml:20-26` |
| derived roles | dark overlay RGB = `0.3*fg + 0.7*accent`, light = accent; secondary alpha dark/light 0.06/0.10; tertiary 0.02/0.04; accent alpha 0.15/0.30; muted fg alpha 0.4; border fg alpha 0.1/0.2; black shadow alpha 0.75/0.45 | `Theme.bg` uses `_rawBg` and `bgOpacity`, default 1; dark/light detection affects roles | `Core/Theme.qml:28-44` |
| icons | `SvgIcon` loads `assets/<name>.svg` unless absolute/file/image URI, scaled by fontScale, colorized via MultiEffect unless original color requested | shared controls; loaded asset still subject to availability/provenance | `Core/Components/SvgIcon.qml:15-60` |

`Theme.qml:68-74,121-147,200-265` applies a scheme, persists a JSON representation, can generate from wallpaper and runs external application scripts after successful save. Those operational details are not intrinsically part of the visible palette; future presentation needs resolved role colors, opacity and change notifications, not necessarily the original processes. Correct alpha blending depends on underlying scene and compositor; do not compare raw RGBA alone as rendered result.

## Convex — composition and geometry

SOURCE-CONFIRMED visual composition: `shell.qml:136-140` creates ConvexDesktop; `Styles/Convex/ConvexDesktop.qml:100-177` includes screen frame/bezel, ConvexPanels and a dedicated ConvexBar loader. `ConvexBar.qml:15-80` composes a background shape behind a left section, centered ConvexCenter, and right section. Left section contains logo and workspaces (`BarLeftSection.qml:23-42`); center hosts clock/media, notifications, OSD and expandable center content (`ConvexCenter.qml:154-205,210-318`); right contains optional recording indicator, control/notification/tray capsule and power control (`BarRightSection.qml:25-103`). This is a visual-role tree, not a complete runtime QML tree.

```text
SOURCE-DERIVED SCHEMATIC — not a screenshot, not to scale
 top edge ━━━ left / logo · workspaces ━━╮ center content ╭━━ status · power ━━━
                                         ╰─ expandable ──╯
   ╭────────────────── Convex screen frame / bezel ──────────────────╮
   │                   compositor content region                     │
   ╰─────────────────────────────────────────────────────────────────╯
```

The glyphs illustrate regions only and are not an exact contour. Base height is `BarStyleConfig.barHeight("convex") = 40`; horizontal extent is host width with top/left/right anchors. Center X is `round((hostWidth-centerWidth)/2)`. Left/right section width is its row implicit width + 36 side padding; content margins are 8 and row spacing 8 (`ConvexBar.qml:15-20,46-80`; `BarLeftSection.qml:15-29`, `BarRightSection.qml:17-31`). There is no fixed center width: idle width is even-rounded `centerContentWidth + 2*flareWidth + extraPadding` (extraPadding 32), and expanded width/height use child implicit dimensions plus padding, with fallbacks; `ConvexCenter.qml:15-22,35-71`. The shape height is `max(baseHeight, centerHeight)`.

### Convex contour construction

`ConvexShape.qml:11-25,27-70,73-98`: inputs are overall W/H; left section width L; center start X and width C; right width R; top bezel T; flare width F; flare height G; base height B; center height Hc; bottom radius r and center radius rc. Defaults at the reference constants: F=18, G=16, r=16, T=8. `ConvexBar` supplies B=40 and current center radius, and overrides this shape's own shadow to false; the containing ConvexDesktop may apply a separate layer shadow. Do not assume `ConvexShape`'s default baseHeight 44 is the value used by this bar.

The closed filled contour begins at the top-left and moves down to base B. It forms the left section's lower shoulder using two cubic Bézier curves between its base and the upper bridge y=T; runs horizontally to X; enters the center with a cubic flare; descends toward Hc where conditional straight portions fit; traces the lower center using two more cubic corners and returns to y=T at X+C; runs to `W-R`, makes two right shoulder curves, then closes along right/top edges. The control-point fractions include 0.45 and 0.55 of radius/flare; source is the authority for exact control points. Thus there are eight cubic segments in the generated reference path (2 left, 4 center, 2 right). Shape fill defaults to Theme.bg, border width 0 and border color transparent. Shape color has normal-duration animation; final visual shadow depends on host and power/game/shadow settings.

```text
SOURCE-DERIVED CONTOUR SCHEMA — dimensions symbolic, not to scale
            L             X            X+C           W-R         W
 y=0   ●──────────────────────────────────────────────────────────●
 y=T               ───────┐              ┌─────────────
                          ╲              ╱
 y=B   └── left shoulder   ╲            ╱  right shoulder ────────┘
 y=Hc                       ╰──────────╯
```

The diagram shows the named control regions, not the precise Bézier shape or a filled pixel contour. VERIFIED ISOLATED: `tests/qml/tst_convex_shape.qml` invokes the original `getPath` with W=200, H=40, L=50, X=80, C=60, R=50, T=8, F=18, G=16, r=16, Hc=40, B=40, rc=16. It verifies the empty result for zero width, selected path landmarks and eight cubic segments; this does **not** render or verify curves visually. Initial expectation of six segments failed and was corrected to eight after recounting the eight source `C` commands. No source was edited.

`ConvexFrameBezel.qml:10-24,37-55` adds a separate screen frame: default bezel 8, inner radius 40, odd-even fill, cubic circle approximation coefficient 0.552285, fullscreen progress modifies geometry. Fullscreen opacity/progress animates in `ConvexDesktop.qml:22-28,203-217`; exact appearance and monitor placement remain PENDING.

## Island — idle composition and dynamic dimensions

SOURCE-CONFIRMED: `IslandBar.qml:328-363` composes left, center, right pills; single-pill mode hides left and right. Center is horizontally centered; left/right are adjacent with 10-unit intended gap and a minimum 16-unit edge margin through max/min positioning (`IslandBar.qml:80-90`; `IslandLeftPill.qml:32-37`; `IslandCenterPill.qml:63-68`; `IslandRightPill.qml:44-49`). For constrained widths these formulas do not prove collision-free behavior; resolution/scale edge cases remain PENDING.

```text
SOURCE-DERIVED SCHEMATIC — not a screenshot, not to scale
 [ logo / optional workspaces ]  <10>  [ clock / notification / OSD ]  <10>  [ media or controls / optional tray ]
                  one selected pill expands into its associated content
```

| Region | Idle dimensions / content | State / source |
|---|---|---|
| Left | 36×36 without workspace indicators. With them width `2*8 + 20 + 5 + workspacesWidth`; height 36; radius 18. Logo uses 20-unit glyph. | Workspace display follows setting; `IslandLeftPill.qml:14-29,58-92`. |
| Center | height 36, radius 18; width `clock.implicitWidth+20`, or `idleRowWidth+20` in single-pill mode. Clock is bold; optional seconds/date and recording indicator change content width. | Single-pill adds logo and playing visualizer; `IslandCenterPill.qml:32-41,83-112`, `IslandClock.qml:18-113`. |
| Right | height 36; width `16+mediaW` plus optional `5+trayWidth`. `mediaW` = 20 paused/art or controls, 42 playing (20 art +8 gap +14 visualizer). | MPRIS availability/settings choose album art vs controls, optional tray; `IslandRightPill.qml:19-49`. |

All pills render `Theme.bg` in `IslandBackground.qml:8-31`, with shadow dependent on Hyprland shadow, game mode and power profile. Idle hover/target translation is left `(-4,+4)`, center `(0,+4)`, right `(+4,+4)` under component conditions; `IslandLeftPill.qml:130-150`, `IslandCenterPill.qml:332-341`, `IslandRightPill.qml:165-185`. Hover eligibility and actual visible shadow are conditional. `IslandMediaArt.qml:18-75` uses asynchronous cropped album art through a circular 4× mask, falling back to `music` glyph; art may be supplied by an external player and is not a bundled reference asset.

### Expansion, contraction and competing content

For target selection, dashboard → left; music/control center → right or center based on `islandRightMode`/playing media; calendar, system usage, launcher, clipboard, wallpaper, notifications, screenshot, power menu → center; single-pill → center (`IslandBar.qml:92-120`). Left/right use `size = idle + (target-idle)*openProgress` for width, height and radius. Center interpolates from a base that may already be notification/OSD-sized (`IslandCenterPill.qml:15-68`). Target content implicit width/height plus twice the padding (normally 16 each side; zero for screenshot/power menu); absent dimensions fall back to width `even(round(idleContentW)+24)` and height 36; expanded radius is normally 32, but screenshot/power menu 12 (`IslandComponents.qml:25-67`). These are conditional calculations, not universal target sizes.

SOURCE-CONFIRMED sequence: `IslandBar.qml:163-187` resolves target and sets progress 1 for selected pill, 0 for others. Idle content opacity falls as `clamp(1-progress/0.15,0,1)`; expanded content opacity on opening is `clamp((progress-0.2)/0.8,0,1)` and scale progresses from 0.94 toward 1 using threshold 0.15. Closing uses different thresholds 0.4 and 0.3 (`IslandLeftPill.qml:52-55,99-104`; center/right analogous). Content Loader opacity becomes 1 at Ready for center/right, adding a separate fast fade (`IslandCenterPill.qml:244-270`, `IslandRightPill.qml:122-147`). These bindings can run concurrently; the source does not establish a single frame-by-frame timeline when objects load at different times.

On close, target progresses go to 0; component state resets after the three progress values reach zero, or directly if animations disabled (`IslandBar.qml:190-219`). Center notification can change base width/height/radius, while OSD shows only if no active notification and no open panel (`IslandCenterPill.qml:15-21,46-68`). Progress OSD width 260; discrete fallback 175 or text-derived width (`:22-30`). A common notification layer targets width `380 + 2*flareW` and content-derived height with style-specific minimum (`Bar/Components/BaseNotifLayer.qml:18-29`); the caller's `flareW` determines the actual result. No fixed capture-derived sizes are asserted.

## Motion inventory and visual states

| Flow / property | Start → end and timing | Classification / evidence |
|---|---|---|
| Island open/close `openProgress` | 0→1 expressive 500×factor OutQuint; 1→0 normal 250×factor OutCubic; dimension/radius and content opacity follow bindings | BEHAVIOR COUPLED: end checks close. `IslandLeftPill.qml:166-174`, `IslandBar.qml:190-207` |
| Island hover position/idle width | translated values above, normal × factor OutQuint; idle width reacts to content | VISUAL ONLY as inspected; interaction/mask effects need separate validation. `IslandLeftPill.qml:130-161`, right analog |
| Island center changing panel metrics | width/height/radius smooth only when openProgress ≥0.85, slow × factor OutQuint | SOURCE-CONFIRMED; interruption and actual frames PENDING. `IslandCenterPill.qml:347-383` |
| Convex center open/close | progress 0→1 expressive OutQuint; closing normal OutCubic; width/height/radius interpolate | BEHAVIOR COUPLED `ConvexCenter.qml:35-71,88-127,320-331` |
| Notification swap | outgoing opacity→0, scale→0.98, y→−4 over fast; incoming starts after fast/5 delay and reaches opacity/scale/y target over slow, OutCubic/OutQuint | SOURCE-CONFIRMED `BaseNotifLayer.qml:365-427`; animation completion/removal fallback also affects behavior (`:170-187`). |
| Clock / generic control | `ClockButton` hover 1.02 and pressed 0.95; `BarButton` hover 1.05 / pressed 0.95 outside game mode, fast OutBack on scale | SOURCE-CONFIRMED `ClockButton.qml:10-27,163-166`, `BarButton.qml:20-28,54-65`; different controls may use different factors. |
| Workspace indicator | normal dot 8 high / active 24 wide; compact 6 / 18; active accent; occupied/empty fg alpha 0.65/0.22, hover 0.95/0.45; press 0.85, hover inactive 1.2 | SOURCE-CONFIRMED `Workspaces.qml:13-20,133-166`; compact Island overrides some padding/spacing. |
| Fullscreen frame | fullscreen progress 1→0 changes Convex frame visibility and mask, normal-duration InOutCubic | BEHAVIOR COUPLED with geometry/input. `ConvexDesktop.qml:22-28,203-217` |
| Style switch | host has parallel and sequential fades/translations/scales, but explicit Convex branches stop/reset animations; not every switch follows generic animation sequence | UNVERIFIED real visual timing. `BarOverlayWindow.qml:33-83,148-179,213-285` |

Default/hover/pressed states are supported for specific controls above, not for all components. Expanded/collapsed states are described for center/pills. Focus is an input-routing state (`BarOverlayWindow.qml:23-31,86-90`), not a demonstrated focus ring. Loading/Unavailable appearance, actual transition interruption, and no-animation zero-duration rendering remain PENDING. With `enableAnimations=false`, source explicitly finalizes Island close; `durationFactor=0` under other conditions still needs testing. Do not infer visual equivalence from final geometry alone.

## Style comparison

| Aspect | Classification | Evidence / constraint |
|---|---|---|
| Palette, typography scale, icons | SHARED WITH VARIATIONS | Theme/Constants/SvgIcon are shared, but sizes and per-control typography differ. |
| Main silhouette | CONVEX SPECIFIC / ISLAND SPECIFIC | One connected Bezier contour and screen bezel versus separate rounded pills. |
| Widget geometry | SHARED WITH VARIATIONS | Content-derived dimensions in both; Convex adds flare/padding, Island target pills interpolate separately. |
| Notification / OSD priority | SHARED WITH VARIATIONS | Both center areas prioritize notifications and suppress OSD under conditions; distinct geometry and padding. |
| Hover, press, focus | SHARED WITH VARIATIONS | Generic buttons and pills have different scales/translations; actual keyboard focus visuals unverified. |
| Fullscreen, monitor responsivity | UNVERIFIED | Convex source has fullscreen progress; complete Island fullscreen behavior and multi-monitor outcome not verified. |
| Shadows and transparency | SHARED WITH VARIATIONS | Theme roles shared; Convex shape disables its own shadow in bar while host shadow can apply; IslandBackground has conditional ThemedShadow. |
| Motion | SHARED WITH VARIATIONS | Common duration factor/easings, different affected geometry and finish paths. |

## Presentation contracts for a future independent implementation

These are proposed descriptions, not APIs or authorization to implement.

| Visual unit | Inputs | Outputs / interaction | Dependence not intrinsically required for appearance |
|---|---|---|---|
| Convex silhouette | W/H, section widths, center X/width/height, flare, radii, resolved colors and shadow parameters | filled geometry and optional visual transition | particular AppState singleton or Python process; visual result needs geometry, not its source. |
| Island pill | idle/target dimensions, radius, progress, content and resolved colors | rendered capsule, content opacity/scale and bounds; user interaction request | MPRIS/notification implementation can supply selected data; what states are required is a future scope decision. |
| Clock / workspace indicators | formatted text or workspace model, active/hover/press state, fonts/colors | text/glyph arrangement and interaction requests | direct Hyprland singleton is a source of data in Minflair, not a geometric necessity. |
| Notification surface | data, urgency/visibility, available bounds, progress/lock and style | notification content geometry and dismissal request | original notification-server ownership is not inherently required to draw it. |
| Shared theme | resolved palette, font family/scale, animation setting and duration scale | propagated visual roles | original wallpaper generator and shell scripts are one means of producing inputs, not proven required for presentation. |

These replacements are conceptual. They do not establish that removing any upstream service is safe or that all interactive behavior can be preserved with the listed inputs alone.

## Fidelity and validation guide

This list records the initial study's criteria and observations. The
current fixture results are in [the evidence section](#current-island-visual-v1-evidence).

1. Establish a safe reference capture procedure first: clean isolated compositor/session with synthetic widgets, synthetic clock/media/notifications and no private content. Record source commit, actual style, loaded theme and opacity, output resolution, logical dimensions, scale/DPR, font files and versions, animation/power mode and fullscreen state. Confirm metadata and actual rendered font; `fc-match` alone is not proof of Qt's selected face. No such capture was made here.
2. Compare equivalent states: idle, hover, press, focus, expanded, closing, notification, OSD, fullscreen and style changes only where applicable. Record absent, disabled and loading states separately. Never claim real pixels from the schematic.
3. Objective checks: source-derived baseline bar heights, padding, section bounds, geometric contour landmarks, pill spacing/target interpolation, clipping, reserved region and contrast values under identical input. Preserve coordinates in logical units and record raster scale. Check behavior with varied text and scale; no arbitrary fidelity percentage.
4. Temporal checks: record frame series or video in an isolated compositor; compare trigger, geometry/opacity/scale ordering and completion under identical duration factor; test zero duration and interrupted transitions. Verify output/focus regions independently of visual screenshots.
5. Subjective review: compare silhouette, visual weight, typography and motion with the user; acceptance depends on user judgment and legal review. No visual reproduction has yet been evaluated.

## Coverage and readiness

This table records the initial source-study baseline. The current
laboratory results are recorded [above](#current-island-visual-v1-evidence).

| Area | Source coverage | Pixel/runtime validation | Outstanding |
|---|---|---|---|
| Convex contour and basic composition | substantial, eight cubic segments, host and dynamic inputs identified | VERIFIED ISOLATED function landmarks only; no visual capture | all responsive extremes, palette/renderer and overlays |
| Island idle/expand contracts | substantial selected pills, target sizing, interpolation and key easing | PENDING live/isolated visual | interrupted transitions, sizing with real widgets, multi-monitor |
| Theme/tokens and clocks | core token roles/defaults inspected | local font matching only, not Qt-rendered font | actual theme, font fallback, localized text, chromatic contrast |
| Icon assets/provenance | selected controls only; see [asset inventory](visual-assets-and-licenses.md) | PENDING | exact file provenance and redistribution; no asset copied |
| Fullscreen, disabled animations, switch | source-partial | PENDING | frame series, zero duration and actual host lifecycle |

The result is suitable for review and for planning an isolated visual-reference study, **not** a complete pixel-accurate specification or permission to implement. Retain the operational and security gaps recorded in PROJECT_STATE.md. The user must approve fidelity priorities, scope, style switching and visual/resource choices before shell implementation.

## Validation record

On 2026-11-15, `python -m unittest discover -s tests -v` with Python 3.14.10 ran seven tests, all passing, zero skipped. The nested `/usr/lib/qt6/bin/qmltestrunner` used Qt/QtTest 6.12.0 and reported 16 passed, zero failed, zero skipped (including setup/cleanup). Source revision was checked as `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6` and the three exercised QML files were checked clean. Tests copy them into a temporary directory with isolated HOME/XDG paths, offscreen/software Qt, an invalid D-Bus address and inert Quickshell stubs; the Git dry-run fixture uses local temporary repositories. No live session, real configuration, services or source checkout are changed. Qt reported the existing WidgetLoader `enabled` property override warning; it did not fail the test.

The first new geometry assertion incorrectly expected six cubic segments and failed; source inspection identified eight and the corrected assertion passed. This is a correction of the test expectation, not a source fix. The test validates selected returned string landmarks and segment count, not all coordinates, SVG rendering, antialiasing, colors, alpha, screen scale or visual fidelity. Other animation and host observations remain SOURCE-CONFIRMED or PENDING as marked above; there is no screenshot-based verification.
