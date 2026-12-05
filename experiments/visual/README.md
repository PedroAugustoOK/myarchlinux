# Minflair and Island visual extraction

The [project-owned straight bar](../../docs/visual/straight-bar/README.md)
is the active design track. The extraction below and the
[Island preview](preview/README.md) are Quickshell learning material.

**Research fixture only, not production shell.** Pinned source: https://github.com/t4lentles5/minflair at `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, extracted 2026-11-15. The source repository's README declares GPLv3; its complete `LICENSE` is included here. No file-specific notices or authors were present in the inspected files; a shallow checkout cannot identify all contributors. Preserve original notices should additional ones be discovered. Do not infer that other resources share this license.

| Faithful reference copy | Original upstream path | SHA-256 |
|---|---|---|
| `original/NotificationCenter.qml` | `config/quickshell/Modules/NotificationCenter/NotificationCenter.qml` | `e70e833554133f4d737e37c26d7f182565ea06bdb35cb0998b7ba5be8a8e312e` |
| `original/NotificationGroupDelegate.qml` | `config/quickshell/Modules/NotificationCenter/Components/NotificationGroupDelegate.qml` | `2436f10777591f7dfd5d93fbdbaffe2b746428061fe9630e8323b56465db448f` |
| `original/NotificationItemDelegate.qml` | `config/quickshell/Modules/NotificationCenter/Components/NotificationItemDelegate.qml` | `2f485494435215070ad4c7932d18d0722d5ed841186e7706d59d64ab9f338ec2` |
| `original/LauncherContent.qml` | `config/quickshell/Modules/Launcher/LauncherContent.qml` | `3c38eeb4b1d0df47da4971b1450c31ff9a5acc99023d14bc30225030d830e722` |
| `original/LauncherItemDelegate.qml` | `config/quickshell/Modules/Launcher/Components/LauncherItemDelegate.qml` | `c1c1e8766a4127c0fce30d46a81f6a0c4babb9c11ae3649c8eccefc63235a02d` |
| `original/ThemedSearchBar.qml` | `config/quickshell/Core/Components/ThemedSearchBar.qml` | `2e81b86d5020d02df8fb0a0bdf4ccb052b0ed501dca39109d4d9fadffdf81432` |
| `original/ClipboardContent.qml` | `config/quickshell/Modules/Clipboard/ClipboardContent.qml` | `c3222cd109c28c371c291222d70c98087d1a194b35f23a8c61b88dbcf0b0d284` |
| `original/ClipboardItemDelegate.qml` | `config/quickshell/Modules/Clipboard/Components/ClipboardItemDelegate.qml` | `e199da7f8844a99c44545f3206101e3b5db93946ecf836525fb885b2e5b75ad6` |
| `original/PowerMenuContent.qml` | `config/quickshell/Modules/PowerMenu/PowerMenuContent.qml` | `cfa78600596e516152230b926823b15fcfa02f28b8102871c12950b8d3fb04b1` |
| `original/ScreenCaptureContent.qml` | `config/quickshell/Modules/ScreenCapture/ScreenCaptureContent.qml` | `0a82647a47f367019b0d954d5e4691fbb3b970d0125fe353bef95f2eb2e42279` |
| `original/ActionMenu.qml` | `config/quickshell/Core/Components/ActionMenu.qml` | `3de8029fdc8efcb847e53ddf37559837d20fff3a25ae26b2e065f903d4fcac0c` |
| `original/SystemUsageContent.qml` | `config/quickshell/Modules/SystemUsage/SystemUsageContent.qml` | `0d80c203cbcbd151d1e30c2f25c0d2f49dc75f85ce98b86ba6198b45f60efe00` |
| `original/SystemUsageCard.qml` | `config/quickshell/Modules/SystemUsage/SystemUsageCard.qml` | `07bdaf45c5a21132e36778c7d682c544286c4d9055d021ed66e0cadeaafe6096` |
| `original/SystemUsageMetric.qml` | `config/quickshell/Modules/SystemUsage/SystemUsageMetric.qml` | `630e953b293697aa94dccb18fd782153e06306ace0a2cca7a2edad8c62035e7d` |
| `original/StorageCard.qml` | `config/quickshell/Modules/SystemUsage/StorageCard.qml` | `3d7072b1a2fe98c418038578ca82f454ec0270a5535cfd4b1ae80f33120045ed` |
| `original/MemoryCard.qml` | `config/quickshell/Modules/SystemUsage/MemoryCard.qml` | `4eab740e84ac9ee2418f2604ec7f129acd00cfcde715a1f028b1e8727896954e` |
| `original/CpuCard.qml` | `config/quickshell/Modules/SystemUsage/CpuCard.qml` | `fbc950ff49ff5a23f48777f7e7f4c868b273753626e4a46fffc4db4571bf29cc` |
| `original/GpuCard.qml` | `config/quickshell/Modules/SystemUsage/GpuCard.qml` | `63091b8c9f536f94a65f8a0934907faa0ccdb67fe747791641ae60a3025c2d4a` |
| `original/TrayMenu.qml` | `config/quickshell/Modules/Bar/Widgets/SystemTray/TrayMenu.qml` | `8776c8730031836504b22c4faaec2ba568ee404de1b3f15de22f51ad5299ffc1` |
| `original/TrayMenuItemDelegate.qml` | `config/quickshell/Modules/Bar/Widgets/SystemTray/TrayMenuItemDelegate.qml` | `dff26c248ba9a1dc3b37acebb41a488d16e5b4453768d3c84134030c7e31dfd2` |
| `original/TypewriterText.qml` | `config/quickshell/Core/Components/TypewriterText.qml` | `d9752544a03cb1793b8bc35f5c44337632fd7e63a09625092c768a85003069fa` |
| `original/DashboardContent.qml` | `config/quickshell/Modules/Dashboard/DashboardContent.qml` | `829eaf3f5479175761283fabd4b0e6c92ab67d798e3f8559676c4fdc2e72a651` |
| `original/ControlCenterContent.qml` | `config/quickshell/Modules/ControlCenter/ControlCenterContent.qml` | `0beab67beb37a27c85b0e34d169f53eaf5224c2413652a6fb5a86a02b72a629a` |
| `original/QuickSettings.qml` | `config/quickshell/Modules/ControlCenter/Widgets/QuickSettings/QuickSettings.qml` | `9c7a508d39089c1a9c0ea0dc3c4b279f91809918c6499c86785e9800346751e8` |
| `original/QuickSettingsTile.qml` | `config/quickshell/Modules/ControlCenter/Widgets/QuickSettings/Components/QuickSettingsTile.qml` | `d19b00307dd2cfd39c8004f720f353f4612e18ebc55b02f844eb0ac8d532546c` |
| `original/MiniMusicWidget.qml` | `config/quickshell/Modules/Music/MiniMusicWidget.qml` | `a90b4db3cf89430cb15d7b07def0fdbf5ec821b32f80187b4ae5daf0aee5c1c4` |
| `original/MusicCavaBars.qml` | `config/quickshell/Modules/Music/Components/MusicCavaBars.qml` | `3b46f8aeb968a492f596f040946fe9388d678d9b514113e904ebd8d3063962f5` |
| `original/IslandCenterPill.qml` | `config/quickshell/Modules/Bar/Styles/Island/IslandCenterPill.qml` | `2b7199c34ef1105d8096aacc5564bddb1e2701607fdf9077d68977e3b80c4173` |
| `original/BaseNotifLayer.qml` | `config/quickshell/Modules/Bar/Components/BaseNotifLayer.qml` | `f48cb6f3a2cc08bcaac04afa07ad7d52e6d677b77db8cbb4db2167d521ebcc5f` |
| `original/NotificationDelegateContent.qml` | `config/quickshell/Modules/Notifications/NotificationDelegateContent.qml` | `313aacd222b147920a6212421eb39eb2eec60a86a82ab545f75d115d0d9daa18` |
| `original/NotificationIcon.qml` | `config/quickshell/Modules/Notifications/Components/NotificationIcon.qml` | `a088c42222261e177a1a72f7fe89691b96ef4bcafa41f5548f72b5676c87cbee` |
| `original/CalendarWidget.qml` | `config/quickshell/Modules/Calendar/CalendarWidget.qml` | `75234a58ac1c5602adc9380e5c00e281a6fd8f233ae61bc6e854e8399fc9b5e2` |
| `original/ConvexShape.qml` | `config/quickshell/Modules/Bar/Styles/Convex/ConvexShape.qml` | `30cf8ce1ea3307b9ee76cdfdf1374387443d4944bbb2365e566899941ebe4e50` |
| `original/IslandBackground.qml` | `config/quickshell/Modules/Bar/Styles/Island/IslandBackground.qml` | `ded348a4cacbb2de8e4fbcd8fb1753e0f482c03117bc09bad9437056fae13cad` |
| `original/IslandRightPill.qml` | `config/quickshell/Modules/Bar/Styles/Island/IslandRightPill.qml` | `53b7b09ca90a711bbda446c9944f3996c07132436509bd7b16c0aa6194e4f789` |
| `original/IslandClock.qml` | `config/quickshell/Modules/Bar/Styles/Island/IslandClock.qml` | `eb8f548286c3666407fd12ea39e110b0e2b88b0837f9e6fc938d348f4bf40149` |
| `original/IslandLeftPill.qml` | `config/quickshell/Modules/Bar/Styles/Island/IslandLeftPill.qml` | `44f1288c49ee297b4f98cb0d06c0623ae2d0eef38a8656859ba486414c3e77a1` |
| `original/AnimatedMinflair.qml` | `config/quickshell/Core/Components/AnimatedMinflair.qml` | `7fae7aaa7a6cba2b656f88f3f281aee3394f90da25720d660cc1feecf495b18a` |
| `original/Workspaces.qml` | `config/quickshell/Modules/Bar/Components/Workspaces.qml` | `0ea6b10a8d57f4f0f9e08da855f28e153daa6d3810718e272ab3743cc5a0eeec` |
| `original/MiniCavaBars.qml` | `config/quickshell/Modules/Bar/Components/MiniCavaBars.qml` | `188972dcc499ef472bb87cda8416be9d4f430f8d2de2cb2b474d34c5e7fb437e` |
| `original/ThemedShadow.qml` | `config/quickshell/Core/Components/ThemedShadow.qml` | `c9d1c3f067eff13b746bd2c270d48d838d426b3c3734aa523dc410deb7210906` |

ThemedShadow is included solely as the original IslandBackground's required visual dependency; it uses Qt's `RectangularShadow` and system policy data. Reference files are byte-for-byte copies and are hash-checked. `adapted/` contains modified derivatives, not upstream reference copies. The [GPL decision](../../docs/decisions/0001-visual-reuse-gplv3.md) and [differential report](../../docs/visual/visual-extraction-experiment.md) describe scope, changes and limitations.

Run from repository root: `python -m unittest discover -s tests -v`. The QML fixture requires the pinned local checkout (or `MINFLAIR_AUDIT_SOURCE`) and `/usr/lib/qt6/bin/qmltestrunner`; it uses isolated temporary HOME/XDG, offscreen/software Qt and inert service stubs. Missing requirements cause a visible skip; a skip means differential behavior is **not validated**. No upstream installer, real socket, service or compositor is used. This fixture is not a production dependency or a complete GUI test harness.

The IslandLeftPill reference was extracted on 2026-11-15 under the same repository GPLv3 notice; no file-specific copyright or author header was present. Its separate derivative is experimental; the original differential fixture uses synthetic logo, workspaces and dashboard. See [pill experiment](../../docs/visual/island-left-pill-experiment.md).

A [partial integrated Island preview](preview/README.md) provides a normal window and reproducible synthetic captures. It does not change the reuse status or resolve the shadow limitations.

Stage 13 preserved IslandClock and introduced a marked derivative plus ClockText helper; recording is intentionally absent from the idle-only preview. See [clock audit](../../docs/visual/island-clock-experiment.md).

Stage 14 preserved IslandRightPill and a marked derivative; synthetic media and tray are laboratory-owned substitutes. See [right pill audit](../../docs/visual/island-right-pill-experiment.md).

Stage 15 adds a partial experimental center based on the original IslandCenterPill contracts, not a full extraction. Source/license and differences are described in [center expansion](../../docs/visual/island-center-expansion.md).

Stage 16 extracted the three additional references above on 2026-11-16; their file headers contain no specific author notices. The logo derivative and source-derived synthetic indicators are described in the [fidelity assessment](../../docs/visual/island-fidelity-refinement.md). External icons and fonts are not included.

Stage 19 preserved DashboardContent.qml and TypewriterText.qml on 2026-11-16; both were inspected for file-specific notices. Their derivatives are separate and the remaining dashboard widgets are partial synthetic implementations. See [dashboard experiment](../../docs/visual/island-dashboard-experiment.md).

The later quote fixture loads `Modules/Dashboard/QuoteWidget.qml` and
`Core/Components/Divider.qml` from the pinned Minflair Git object into
temporary test imports. The files were inspected for individual notices
and carry the upstream GPLv3 provenance described above. The laboratory
quote implements the source-derived typography and layout with inert
text and click behavior.

The contribution-cell fixture also reads
`Modules/Dashboard/GithubContributionsWidget.qml` and
`Core/Components/Card.qml` from that pinned object into temporary
imports under the same provenance. The two inspected files contain no
individual notices. The laboratory retains only source-derived layout
and color roles with a local, deterministic dataset.

The paired featured-repository fixture also reads the pinned
`Modules/Dashboard/GithubWidget.qml`, `Core/Components/InfoRow.qml` and
`Core/Components/ThemedButton.qml` into temporary imports. The individually
inspected files contain no separate notices. The reference runs with
disabled interaction and fictional profile data. The adapted card
retains the source-derived visual layout and local inert content.

The update-status fixture reads the individually inspected
`Modules/Dashboard/UpdatesCard.qml` from that pinned object under the
same provenance. Package-count and state values are inert. The
fixture disables interaction and uses synthetic status marks.

The Music progress fixture reads the pinned
`Modules/Music/Components/MusicProgressBar.qml` into temporary
imports. The file was individually inspected and uses the same
GPLv3 provenance. Reference input is a local fake player, with
disabled interaction and no MPRIS connection.

`NotificationIcon.qml` was inspected individually and preserved
byte-for-byte on 2026-12-01. The file contains no individual license or
author notice. The private fixture substitutes inert SVG geometry and
supplies project-generated image pixels under the upstream GPLv3
provenance above.

Stage 20 preserved CalendarWidget.qml on 2026-11-17; its separate derivative and minimal text input are documented in the [calendar experiment](../../docs/visual/island-calendar-experiment.md). The original file had no file-specific author header; upstream GPLv3 provenance remains applicable.

Stage 21 preserved five Control Center and Music reference files on 2026-11-17. The laboratory panel implementations are partial source-derived QML using synthetic data; see [control and music assessment](../../docs/visual/island-control-music-experiment.md) for adaptation limits and actions.

Stage 22 preserved three additional notification/center references on 2026-11-17, with no file-specific author header observed. The transient presentation is a separate partial derivative; see [transient assessment](../../docs/visual/island-transient-experiment.md). No original daemon or service is used.
