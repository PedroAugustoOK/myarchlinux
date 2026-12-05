# Active development round

- **Round** `straight-bar-wireless-refinement`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `4598070bf939b41ea805de96c7fe11faefc531ca`
- **Work branch** `main`
- **Delivery** The reviewed QML refinement and updated captures.
- **Next actor and action** The owner can review the refined wireless captures. Volume is available as the next bounded design round when the owner asks to continue.
- **Authorization** The owner approved the proposed refinements to both panels. Volume and Monitors remain follow-up designs.

> implemente as melhorias

## Plan

- Simplify the connected Wi-Fi card. Move detailed metrics and DNS selection
  into the connection details, keeping the available network list prominent.
- Give connected Bluetooth devices and their battery status more emphasis.
  Add a retry action directly on the failed device row.
- Strengthen keyboard focus visibility and restore focus to the originating
  row when going back. Keep Forget visually secondary.
- Preserve the read-only adapters. Exercise compact and wide Qt flows, refresh
  the visual captures and run the repository checks before publication.

## Result and review

- The Wi-Fi overview is 360 px tall in the default preview, down from
  510 px at the comparison base. It prioritizes the connected network and
  available networks. Link metrics and DNS are in the connected network's
  details.
- Connected Bluetooth rows emphasize battery percentages. The failed device has
  an inline retry that updates the local sample and restores focus after the
  device moves groups.
- Both designs use a stronger focus outline and restore focus when returning
  to the originating row. Forget uses a secondary text treatment.
- Reviewed four updated [captures](../visual/straight-bar/wireless/README.md)
  at 384 px panel width. In a 1100 × 620 Qt preview, the Wi-Fi details showed
  the DNS selector and both actions without clipping. Both disabled-state
  captures matched the comparison base pixel for pixel.
- `qmllint` passed for the four changed QML components. The straight-bar
  suite passed all five Python tests, including 24 Qt passes. Its 320 × 220
  keyboard flow covers focus restoration, scrolling after returning from
  details, and Bluetooth retry. The NetworkManager and BlueZ fixture
  tests passed.
- The full suite passed all 24 Python tests. The nested Qt suites reported
  383 passes and the existing offscreen skip for the Island shadow raster.
- Consulted the Quickshell MCP for the Qt
  [Item focus API](https://doc.qt.io/qt-6.12/qml-qtquick-item.html#forceActiveFocus-method).
  Validation used the offscreen Qt preview and fixture data.
