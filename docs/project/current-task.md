# Active development round

- **Round** `straight-bar-cohesive-minimal-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `5297862c20e5bfe23fe4571a5a9a4ec6f9fb8c95`
- **Work branch** `main`
- **Delivery** The commit that publishes this entry includes the refined straight-bar surfaces and [before and after captures](../visual/straight-bar/minimal/README.md).
- **Next actor and action** The owner can review the comparisons and identify any surface for another refinement. Codex resumes when the owner gives the next direction.
- **Authorization** The owner asked whether the quieter clipboard treatment can apply across the project designs. This round covers the 11 implemented straight-bar windows and overlays.

> Tem como fazer isso com todas os nossos designs?

## Plan

- Share the square frame and restrained lavender focus or selection
  treatments. Flatten ordinary rows and secondary controls, retaining
  readable states, useful hierarchy and the current panel layout.
- Refine the launcher, wireless panels, volume, monitors, tray, IA,
  notifications and calendar. Align the clipboard and OSD with the same
  visual treatment. Keep the existing sample and runtime flows intact.
- Compare all 11 surfaces against the published baseline and check
  compact layouts, keyboard behavior and the experimental Wayland host.

## Result and review

- The launcher, Wi-Fi, Bluetooth, Volume, Monitors, Notifications, Calendar,
  IA, tray, Clipboard and level OSD share a [square QML frame](../../experiments/visual/straight-bar/PanelFrame.qml).
  Shared rows and selectors use flatter backgrounds and visible keyboard focus.
  Control and layout semantics such as the display map, wireless connection
  status, selected calendar day and usage meters remain readable.
- Reviewed all 11 wide comparisons and the compact launcher, Bluetooth and
  Clipboard captures. The pass covered the current project-owned designs and
  used synthetic data.

## Verification

- `qmllint` passed for the revised QML and Qt preview entry point.
- `python -m unittest` ran all repository modules in batches under the existing
  isolated test harnesses. All 24 Python tests and 391 nested Qt checks passed
  with zero failures. The Island shadow raster check reported its existing
  offscreen skip.
- An isolated Hyprland session nested in headless Labwc opened all 11 surfaces
  through the Quickshell host IPC and verified clipboard and launcher dismissal
  by keyboard, panel switching, OSD timeout and removal of the 26 px bar
  reservation when the host exited.
