# Active development round

- **Round** `straight-bar-wireless-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `0b20a6fed7100f55703db172be47c47ae9ee8684`
- **Work branch** `main`
- **Delivery** The reviewed design and verification commit.
- **Next actor and action** The owner reviews the square-corner Wi-Fi and Bluetooth designs in the screenshots or Qt preview. Codex can apply visual feedback before continuing with the other panels.
- **Authorization** The owner requested both designs and readable QML within the current design-only phase.

> Comece a trabalhar. Vamos fazer o design completo desses dois componentes.
> Deixe o código o mais legivel possível, quero poder ler e editar depois.
> Use o mcp do quickshell para melhor compreensão do que está fazendo.
> Você tem permissão total para fazer tudo.

## Plan

- Compare the supplied list, detail and disabled references. Build a shared
  visual frame and independent Wi-Fi and Bluetooth content using fixture data.
- Design the overview, details, radio-off and empty states. Exercise the
  preview controls and keyboard navigation in normal and compact windows.
- Preserve the read-only adapter contract and validate via Qt tests. Consult
  the Quickshell MCP for the panel and Qt APIs, and publish review captures.

## Result and review

- Implemented independent square-corner designs with overview, details,
  radio-off and empty states. Wi-Fi includes an in-memory manual entry form and
  DNS selection. Bluetooth groups devices by connection and pairing status.
- Published six [review captures and an editing guide](../visual/straight-bar/wireless/README.md).
  The shared frame keeps the header visible as the focused control scrolls into
  view. The existing opt-in adapters remain read-only.
- The straight-bar suite passed all five Python tests, including the Qt suite
  with 24 passes. It exercised keyboard navigation at 320 × 220 and the
  NetworkManager and BlueZ fixture paths. `qmllint` passed on all five changed
  panel QML files.
- The full suite passed all 24 Python tests. The nested Qt suites reported
  383 passes and the existing offscreen skip for the Island shadow raster.
- Consulted the Quickshell MCP for layer-window layout and Qt scrolling
  behavior. The captures and keyboard tests
  ran in the Qt preview. An offscreen Quickshell probe could not load a
  `PanelWindow` backend, so it did not validate the Wayland host.
  [PanelWindow](https://quickshell.org/docs/v0.3.2/types/Quickshell/PanelWindow/) ·
  [Flickable](https://doc.qt.io/qt-6.12/qml-qtquick-flickable.html)
