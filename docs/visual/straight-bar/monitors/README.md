# Monitors panel design

[Output selection and scale draft in light and compact dark](refinement.png)

The revised panel keeps Apply and Discard in the header while an output has
a draft. In the diagram a short line identifies the selected output, the
outline follows keyboard focus, and a dot indicates a pending change. Output
tiles retain connector identity through updates and reordering. Read-only
values remain visible alongside the shared selection picker.

The December 2026 owner reference, `painel_monitores_minimalista_rounded_sharp.png`,
is kept locally in Downloads (SHA-256
`39b4f043779a41ff11ee40eccdea864c4681914a089920c943e87bc55d6ec789`).
The implementation follows its sharp variant with the current theme palette,
numbered output tiles, brightness slider and settings rows. Apply and Discard
appear beside the title only while the selected output has pending changes.
The actions align with the right edge of the display tile and fade in and out;
the header retains its height and no pending-status row is added. Necessary
height changes in the live panel use a short eased transition. The opening
size uses the requested layer width and the selected output's measured rows,
so the popup does not switch through a compact layout at map time. Scale errors
remain visible and brightness changes still apply immediately.
The [earlier synthetic capture](redesign-2026-12.png) predates this header
adjustment. The owner's later screenshot is retained locally (SHA-256
`8d572b7bae0e4d5f2a37236dc035eeb236add0444f66ba21093479bf801d4133`).
The live window uses actual output names and values, which may differ from
the reference.

| Control | Live behavior |
| --- | --- |
| Display tiles | Select an observed output. |
| Brightness | Changes the local backlight immediately for a single internal output; external monitors are not controlled. A read or write error is displayed and the slider returns to the observed value. The control is disabled if more than one internal output is observed because the backend does not map backlight devices to outputs. |
| Resolution, refresh rate, orientation | Show observed values and are read-only. |
| Scale | Choose a supported value and use Apply or Discard in the header. The confirmed scale is restored for that connector at startup and reload. Personal monitor rules keep precedence. [Monitor settings](../../../project/hyprland/monitors.md) |

Brightness uses `brightnessctl` and the active graphical seat's logind access.
The package was installed on the notebook. The slider requests a fresh value on
opening or selecting an eligible output. Queued changes are serialized; a
failed write does not pretend to succeed. The notebook's seat was verified by
writing its current value back without changing the level. A physical change
and visual acceptance of the slider remain to be checked by the owner. See the
[runtime pilot guide](../runtime-pilots.md).

The standalone preview uses sample values and additionally simulates editable
resolution, refresh rate, orientation and Identify. Use the left and right
arrows on a monitor tile, `Tab` and `Shift+Tab` to move between controls, and
arrow keys for brightness. Open an enabled picker with `Space`, choose with
the arrows and confirm with `Enter`; `Esc` closes the picker or panel. On a
short screen, the panel scrolls to keep focused controls accessible.

## Scaling evidence

The shell sizes surfaces in logical output coordinates. A private nested
Hyprland run measured all 13 bar panels and the launcher at 100%, 125%, 150%
and 200%, without changing the notebook's settings. The monitor panel was
384 × 547 logical pixels at the first three scales and fitted its height to
498 on a 960 × 540 logical output at 200%. Its mapped window reported the
correct fractional pixel ratio; multiplying logical dimensions by output scale
would scale them twice. The selected scale was also applied to a second,
rotated virtual output without changing its mode, position or rotation.
The December header refinement also verified that staging and discarding a
scale keep the same virtual layer and dimensions; four-scale geometry was
retested with the updated panel.
Physical multi-output visual acceptance remains pending.

The test is `python tests/wayland/straight_bar_scale_geometry.py --labwc-root
PATH_TO_EXTRACTED_LABWC`, and requires an isolated Labwc tree and DRM render
node. See [Hyprland monitor configuration](https://wiki.hypr.land/0.55.0/configuring/basics/monitors/)
and [Quickshell PanelWindow](https://quickshell.org/docs/v0.3.0/types/Quickshell/PanelWindow/)
for the underlying compositor and window semantics.

## Output retirement

The nested runner reproduced a wallpaper binding reading `name` after
the screen was invalidated on the `3618eeb` comparison checkout. Direct
and companion wallpaper video now share an output-aware suspension state.
The bar selects a delegate only while its screen remains valid.

The checked run removed the original virtual output while its calendar was
open and both outputs played a generated video. The surviving output
retained the bar, live wallpaper and its primary audio setting. The old
calendar and dismiss surface disappeared, and the remaining output opened
all 18 panels and the launcher through four scales. A second output still
accepted an independent scale change while rotated.

Use the scaling command above with `MYARCH_TEST_MULTIMEDIA_ROOT=/` when
Qt Multimedia and FFmpeg are installed, or point it to a compatible private
multimedia tree. The media and Wayland sockets are generated for the test.
Physical dock removal remains open.

## Where to edit

- [MonitorPanel.qml](../../../../experiments/visual/straight-bar/MonitorPanel.qml)
  contains output selection, settings drafts and the layout.
- [Backlight.qml](../../../../experiments/visual/straight-bar/Backlight.qml)
  and [backlight.py](../../../../experiments/visual/straight-bar/backlight.py)
  provide asynchronous brightness reads and writes.
- [PanelPicker.qml](../../../../experiments/visual/straight-bar/PanelPicker.qml)
  defines the shared square dropdown.
- [PanelScroll.qml](../../../../experiments/visual/straight-bar/PanelScroll.qml)
  keeps the focused control within the scrolling area.
