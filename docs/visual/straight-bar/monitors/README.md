# Monitors panel design

The independent square panel follows the supplied
[Monitor sketches](../README.md#volume-and-monitors). Select a numbered
monitor to see its name and connector, then adjust brightness, resolution,
refresh rate, scale and orientation. The diagram illustrates the sample
monitors with their connector names.

| Preview | Details |
| --- | --- |
| [Overview](overview.png) | Selected monitor and its settings |
| [Pending changes](pending.png) | Pending marker, Apply and Discard actions |
| [Identify](identify.png) | Emphasized numbers in the diagram |
| [Compact window](compact.png) | Fixed header and keyboard focus on Apply |
| [Observed outputs](observed.png) | Read-only output name, focus, mode and scale |
| [Empty state](empty.png) | Message for zero observed outputs |

Run `./experiments/visual/straight-bar/run.sh` from the repository root and
open **Monitores**. Use the left and right arrow keys while a monitor tile is
focused, then `Tab` or `Shift+Tab` to move between controls. Arrow keys change
brightness in steps of one percentage point. For a settings picker, open it
with `Space`, choose with the arrows, and confirm with `Enter`. Use `Esc` to
close the current picker or panel.

Each sample monitor keeps its own draft during the preview session. The amber
marker signals a pending draft. **Aplicar alterações** saves the selected
draft in memory. **Descartar** restores its last applied settings.
**Identificar** highlights the numbers in the preview diagram. The opt-in
Hyprland pilot displays observed outputs and offers supported scale choices
per output. Selecting a scale applies it to the current Hyprland session.
A compositor reload restores the configured scale.
[Pilot guide](../runtime-pilots.md).

## Where to edit

- [MonitorPanel.qml](../../../../experiments/visual/straight-bar/MonitorPanel.qml)
  contains the sample monitors, available modes, draft actions and layouts.
- [PanelPicker.qml](../../../../experiments/visual/straight-bar/PanelPicker.qml)
  defines the square dropdown shared with Volume.
- [PanelScroll.qml](../../../../experiments/visual/straight-bar/PanelScroll.qml)
  keeps the focused control within the scrolling area.
