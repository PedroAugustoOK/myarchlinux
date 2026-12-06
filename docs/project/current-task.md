# Active development round

- **Round** `straight-bar-level-osd-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `24fb9ca6d95bb8a24e0fa30eb11b673cbbf6691b`
- **Work branch** `main`
- **Delivery** The volume and brightness OSD preview, screenshots and verification.
- **Next actor and action** The owner can review the OSD captures and try the mock shortcuts.
- **Authorization** The owner asked to continue the independent surface designs and deferred further IA refinement.

> Depois refinamos mais, podemos seguir.

## Plan

- Use the sharp reference to design a transient lower-center volume and
  brightness indicator. Show the level or mute state and dismiss automatically.
- Exercise the design from the Qt preview with local keyboard controls
  and from the experimental Quickshell host with sample IPC commands.
  Verify resizing, repeated adjustments and keyboard focus behavior.
- Publish the captures and document the preview controls.

## Result and review

- Added a single square OSD for volume, mute and brightness at the lower
  center. It replaces the previous reading and restarts dismissal after each
  adjustment. The preview shortcuts and host IPC use sample values.
- Reviewed [four captures](../visual/straight-bar/osd/README.md), including
  the 320 × 220 layout. The shared icon subset adds `light_mode` and
  preserves the 26 existing glyph outlines.
- `qmllint` passed for the standalone QML. The five straight-bar Python
  tests passed, including 30 Qt cases. The OSD cases cover keyboard focus,
  mute, brightness, value bounds, placement and timer restart.
- All 24 Python tests passed across three batches. The nested Qt suites
  reported 389 passes and the existing offscreen skip for the Island shadow.
- A private nested Hyprland probe verified the OSD at (480, 642) with a
  320 × 46 size on a 1280 × 720 output. The IA panel kept keyboard focus and
  handled Escape while the OSD was visible. The timer restarted on the next
  IPC reading. Consulted the Quickshell MCP for the
  [input mask API](https://quickshell.org/docs/v0.3.2/types/Quickshell/QsWindow/#mask).
