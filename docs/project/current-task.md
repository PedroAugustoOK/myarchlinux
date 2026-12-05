# Active development round

- **Round** `straight-bar-volume-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `23df416409934de6c57c77f7b84cf3326fd15b12`
- **Work branch** `main`
- **Delivery** The revised Volume panel, keyboard verification and visual captures.
- **Next actor and action** The owner can review the Volume captures and try the keyboard flow. Monitors is the proposed next design round.
- **Authorization** The owner approved the Volume design and the proposed usability refinements.

> Pode começar. Já faça com suas melhorias de design.

## Plan

- Apply the square Volume reference to the existing independent panel. Keep
  output and microphone visible in the overview, with device pickers, mute
  controls and clear slider values. Keep the sample application levels
  available in a collapsed section.
- Prioritize keyboard adjustment of the output level, visible focus and
  automatic scrolling to focused controls in compact windows. Verify keyboard
  operation, device selection, mute and unavailable states.
- Preserve the opt-in PipeWire pilot contract. Use sample data for new preview
  actions, consult the Quickshell MCP for the Qt control APIs, and publish
  captures with the test results.

## Result and review

- Implemented a square Volume panel with output and microphone controls,
  accessible mute buttons and square sliders with percentage readouts. The
  overview is 321 px tall at the default 384 px width. Expanding the
  application levels grows it to 441 px.
- Reviewed the [five captures](../visual/straight-bar/volume/README.md),
  including the unavailable state and a 320 × 220 keyboard view. The device
  selector fits the enclosing window and uses the panel palette. The shared
  scrolling viewport keeps focused controls visible beneath the fixed header.
- The default preview stores output and input selections, levels and mute state
  in memory. The opt-in PipeWire pilot retains its previous operations.
  Microphone mute and per-application levels are preview actions.
- `qmllint` passed for the five changed QML components. The straight-bar suite
  passed all five Python tests, including 24 Qt passes for compact and wide
  layouts and the existing audio adapter fixture.
- The full suite passed all 24 Python tests. The nested Qt suites reported
  383 passes and the existing offscreen skip for the Island shadow raster.
- The six published Wi-Fi and Bluetooth images matched fresh captures pixel
  for pixel after extracting the scrolling viewport and updating the shared
  font subset. Validation used the offscreen Qt preview with fixture data.
- Consulted the Quickshell MCP for the Qt
  [Slider](https://doc.qt.io/qt-6.12/qml-qtquick-controls-slider.html),
  [ComboBox](https://doc.qt.io/qt-6.12/qml-qtquick-controls-combobox.html) and
  [Popup](https://doc.qt.io/qt-6.12/qml-qtquick-controls-popup.html) APIs.
