# Active development round

- **Round** `straight-bar-monitors-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `95ca0bc116fddf142546a56a8885cbe64a0e21fe`
- **Work branch** `main`
- **Delivery** The revised Monitors panel, keyboard verification and visual captures.
- **Next actor and action** The owner can review the Monitors screenshots and try the keyboard flow in the preview.
- **Authorization** The owner asked to continue with Monitors in the current design phase.

> Siga para monitores.

## Plan

- Use the square monitor reference for a numbered display selector, a clear
  selected-display summary and grouped display settings.
- Make the pending, applied and reverted states explicit. Keep per-display
  drafts and make identification a visual preview.
- Reuse the keyboard-aware scroll and dark device-picker styling. Verify
  selection, setting changes, actions and focus in wide and compact layouts.
- Preserve the read-only Hyprland status contract. Publish Qt preview captures
  and verification.

## Result and review

- Implemented the square monitor diagram, selected-monitor summary and
  grouped settings. Identification highlights the sample numbers. A separate
  draft per monitor supports apply and discard in the preview, with a marker
  for pending changes.
- Reviewed [six captures](../visual/straight-bar/monitors/README.md) in the Qt
  preview, including the 320 × 220 keyboard flow, observed outputs and the
  empty state. The read-only view keeps the existing Hyprland data contract.
- `qmllint` passed for MonitorPanel, PanelPicker and VolumePanel. All five
  Python straight-bar tests passed, including 24 Qt passes. The monitor tests
  cover focus and scrolling, independent drafts, apply/discard, refresh-rate
  compatibility and the read-only adapter fixture.
- After an interrupted first run, the full suite passed all 24 Python tests.
  The nested Qt suites reported 383 passes and the existing offscreen skip
  for the Island shadow raster.
- All five Volume screenshots matched fresh captures pixel for pixel
  after adopting the shared square dropdown. Consulted the Quickshell MCP
  for [Qt Keys](https://doc.qt.io/qt-6.12/qml-qtquick-keys.html) and the
  [Hyprland monitor model](https://quickshell.org/docs/v0.3.2/types/Quickshell.Hyprland/HyprlandMonitor/).
