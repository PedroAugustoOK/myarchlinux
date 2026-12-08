# Active development round

- **Round** `live-desktop-window-design`
- **Roadmap item** [Straight bar and independent surfaces](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `77c54e2ed7a0af72effa2c9cdaf52ad64a876ea7`
- **Work branch** `main`
- **Next actor and action** The owner can review Themes, Wallpapers and Monitors on the notebook and compare them with the linked captures. Report the next concrete daily-use or design gap.
- **Authorization** The owner requested implementation of the existing designs for the surfaces already in daily use.

> Agora que estamos construindo os sistema de vez, implemente o design das que já estamos usando agora.

## Plan

- Trace the enabled windows to their visual references and shared QML components. Restore the two-column appearance galleries and the monitor diagram where the live surfaces diverged.
- Keep real application, theme, wallpaper and monitor data connected. Preserve existing shortcuts, apply actions and preferences. Keep preview-only surfaces outside this round.
- Run the straight-bar test suite and exercise the changed windows in an isolated MyArch graphical session. Record the visual comparison and runtime results, review the delivery and publish it on main.

The [previous handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/77c54e2/docs/project/current-task.md) contains the Foot, yay and shortcut delivery.

## Result and review

- Theme and wallpaper pickers use one square gallery with an underlined
  search, two columns, and separate focus and applied states. The original
  project-authored artwork is reused from
  [the fixture generator](../../experiments/visual/preview/wallpapers/generate.py).
  The three saved theme IDs remain valid. Ametista, Aurora and Coral fill
  the remaining slots with working palettes. The wallpaper gallery accepts
  featured and local images, keeps folder navigation, validates image
  decoding, shows a saved custom image as the current wallpaper and
  supports restoring the theme color.
  [Live gallery captures](../visual/straight-bar/completion/README.md#appearance-windows).
- The Monitors panel now shares its diagram and settings layout between
  preview and live Hyprland. The live window shows observed mode, refresh
  rate and orientation, and stages scale changes before Apply or Discard.
  Brightness and Identify are demonstrated by the preview. The current
  live monitor backend changes only scale and does so for the session.
  [Live monitor capture](../visual/straight-bar/monitors/live.png) ·
  [Quickshell monitor properties](https://quickshell.org/docs/v0.3.2/types/Quickshell.Hyprland/HyprlandMonitor/).
- The review traced Launcher, Arch menu, Calendar, Clipboard, Wi-Fi,
  Bluetooth, Volume, Notifications, IA, Tray and OSD to the same QML
  components in the preview and live shell. Their state depends on the
  active backend and available data. Launcher still uses the session
  catalog. Clipboard and IA still display fixtures. Installer, Energy,
  Session, Emoji and Resource Monitor remain preview surfaces in this
  checkout. [Live renderer](../../experiments/visual/straight-bar/shell.qml) ·
  [Qt preview](../../experiments/visual/straight-bar/main.qml).

## Verification

- The straight-bar Python suite passed ten entries and 43 Qt cases on
  Qt 6.12.1. It exercised wide and compact galleries, keyboard search and
  selection, local folder thumbnails, a failed decode, monitor wrapping,
  connector selection across reordering, empty state, pending scale,
  Apply and Discard.
- A private headless Labwc parent hosted Hyprland 0.57.2 and Quickshell
  0.3.2 with private XDG directories and D-Bus. The actual Hyprland startup
  opened the bar. The session launcher started an installed application.
  Both galleries rendered six cards. A theme, a bundled wallpaper and a
  local image applied, and a fresh session restored the saved theme and
  local image. All nine existing menu and status panels mapped and closed.
  The monitor UI confirmed a real 125% change on the virtual output, then
  restored its prior scale with mode, position and transform preserved.
  The associated artwork and monitor captures come from that private run.
- Quickshell's notebook log showed a successful automatic reload after
  the final QML edits while the physical session stayed active. Appearance
  and monitor preferences were exercised only in the isolated session.
  Physical Bluetooth discovery remains a deferred investigation.
- The repository-wide run completed 29 tests with three failures, two
  errors and three skips. Every failing case reproduced at the comparison
  base `77c54e2`. Three capture cases require the unavailable `magick`
  executable. The Island preview reproduced the notification focus-on-resize
  failure and the Noto Sans expectation where the test environment selected
  DejaVu Sans. The skips depend on the pinned Minflair source or binary.
