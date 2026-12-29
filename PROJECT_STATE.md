# Project State — Current Handoff

The [active round](docs/project/current-task.md) on `main` records
the exact checkpoint and next action. The [repository guide](docs/README.md)
maps the design, tests and evidence.

## Current phase

The [hibernation controls](docs/project/notebook-power.md#hibernation) are
installed. Private Wayland verified the locked-idle timer with simulated
sleep. The ThinkPad still has zram only. The owner selected LUKS2.
[Encrypted resume](docs/audits/2026-12-29-encrypted-resume.md) passed
in a disposable Btrfs VM. The [rescue ISO](docs/audits/2026-12-29-encrypted-resume.md#rescue-iso)
is verified in Downloads. Independent backup, restore and rescue boot on
the physical machine are pending.

[Screen protection](docs/project/notebook-power.md#screen-saver-and-idle-settings)
is installed. Energy exposes persistent idle deadlines and a saver
preview. Private Wayland verified the themed lock, monitor hotplug and
locked wake. Physical unlock and sleep checks remain open.

The central menu [update action](docs/visual/straight-bar/installer-menu/README.md#update-the-system)
is installed. It opens the package terminal directly for Arch, AUR,
Flatpak, global mise tools and the six owner palettes. Private Wayland
verified the handoff and palette retry. The notebook upgrade is user-initiated.

The [package removal review](docs/visual/straight-bar/installer-menu/README.md#remove-installed-packages)
focuses Remove and supplies the operation's confirmation. The terminal
applies the reviewed list after normal authentication. Private checks
verified the focus and a noninteractive native pacman transaction.

The [Codex account switcher repair](docs/project/current-task.md#previous-round--preserve-codex-credentials-across-account-switches) is installed.
Switching preserves newer credentials for the verified account, and
`cx-add --renew N` supports device login for an existing numbered profile.
Disposable profiles passed with the installed CLI. Live renewal awaits the
owner's browser sign-in.

The [package removal routes](docs/visual/straight-bar/installer-menu/README.md#remove-installed-packages)
are installed. The central menu opens the existing installer interface for
installed Arch, AUR and Flatpak removal. Private tests verified the review,
dependency checks, data retention and terminal handoff.

The [window title buttons](docs/project/hyprland/windows.md#title-bar-buttons)
are hidden through the desktop preference on the notebook. Private Hyprland
verified live Nautilus, reopened Chromium and Helium, and the GTK Save
dialog. The session default is versioned and preserves explicit user choices.

The [Fastfetch layout](docs/project/terminal.md#fastfetch) is installed.
The titled frames use a theme color per section and share a divider. RAM
and root disk show used and total sizes with usage colors on the used
amounts. Private Foot verified light, dark and narrow layouts.

System windows now fit their [output's usable area](docs/project/current-task.md#previous-round--fit-system-windows-to-their-output).
This includes the bar panels, launcher, notices, file chooser, btop and
windows pinned with Super+O. A private test covered twenty panels on a
rotated display and resized an existing panel when external reservations
changed.

The [curated application installer refinements](docs/project/current-task.md#previous-round--streamline-curated-app-installation)
are installed. Browser and editor shortcuts open the installation terminal
directly. The terminal scales to the current output, and package registration
preserves existing MIME handlers for the supported application roles.

The [straight bar frame and workspace refinements](docs/project/current-task.md#previous-round--refine-the-straight-bar-frame-and-workspace-updates)
are installed. The four edges measure three solid pixels on the notebook at
125%. The workspace strip follows its own monitor and retains its selection
marker while workspace membership changes. Private Wayland checked all
five tested scales and both corner styles.

The [wallpaper gallery and playback refinements](docs/project/current-task.md#previous-round--refine-wallpaper-browsing-and-playback)
are installed. Video tiles show cached poster frames and the gallery saves
the selection after presentation. Private Wayland verified that failed or
cancelled choices preserve the previous wallpaper, playback pauses per
output and the saved media survives a new shell process.

The [desktop startup preferences](docs/project/current-task.md#previous-round--restore-desktop-choices-at-startup)
are installed.
The monitor panel remembers confirmed scales per connector, and MyArch
restores the saved Bluetooth power at login. Appearance and NetworkManager
restore the theme and Wi-Fi state through their existing settings. The
notebook retained 125% on its internal panel after reload.

The [editor palette adapters](docs/project/current-task.md#previous-round--apply-the-myarch-palette-to-more-editors)
are installed.
VS Code, Code - OSS, VSCodium and Zed refreshed open windows in private
Wayland. Helix loaded the current palette at launch and on its native reload.
The notebook's active palette has been published for all supported editors.

The [GTK file chooser contrast refinement](docs/project/current-task.md#previous-round--improve-file-chooser-contrast)
is installed. Small folder outlines follow the theme foreground, and accent
marks identify the current breadcrumb and selected sidebar location.
Private Wayland verified light, dark and a fresh portal process using the
saved palette. The [earlier round](docs/project/current-task.md#previous-round--center-and-theme-the-gtk-file-chooser)
verified centered sizing and Helium's actual save.

The [Do Not Disturb indicator](docs/project/current-task.md#previous-round--do-not-disturb-activity-indicator) is installed.
The muted bell sits beside the clock while the notification service is
quiet. Private Wayland verified the existing shortcut and the rendered icon.

The [central menu search](docs/project/current-task.md#previous-round--type-to-search-in-the-central-menu) is installed.
Typing replaces the heading with a search field and finds entries across
submenus. Private Wayland verified keyboard focus, cancellation and
handoff to the clipboard panel.

The [compact themed btop shortcut](docs/project/current-task.md#previous-round--compact-themed-btop) is installed.
**Super+Shift+T** opens a centered 880 × 500 logical px window on the
ThinkPad. All six MyArch theme variants refreshed in the same btop process
in private Wayland.

The [default applications menu](docs/project/current-task.md#previous-round--default-applications-menu) is installed.
It selects the browser, editor, file manager, music player and terminal
from installed desktop entries. Private Wayland confirmed that changing the
browser updates HTTP, HTTPS and HTML and preserves unrelated preferences.

The [clock spacing round](docs/project/current-task.md) is installed. The
cup, recording dot and Resource Monitor share slot geometry and gaps around
the clock. Private and live Wayland measured 28 and 29 physical pixels
between the visible symbols and clock text in the regular layout at 125%.

The [text editor installation menu](docs/visual/straight-bar/installer-menu/README.md#text-editors)
offers six editors from Arch Extra or AUR.

The [browser installation menu](docs/visual/straight-bar/installer-menu/README.md#browsers)
offers five browsers from Arch Extra or AUR.

The [broader browser palette round](docs/project/current-task.md) is installed.
Helium, Chromium, Chrome and Brave refreshed the Veredas light and dark
colors in private Wayland. Firefox matched both palettes through the
generated profile stylesheet after restart. The notebook's theme IPC saved
the current policy and stylesheet.

The [browser focus and screenshot location round](docs/project/current-task.md)
is installed. Private Wayland confirmed that an external link focuses the
existing Helium window across workspaces. Omasnap follows the XDG Pictures
directory, which is `Imagens` on the ThinkPad. The installed launcher saved
a PNG under a localized Pictures path in isolation.

The [notification stack refinement](docs/project/current-task.md#previous-round--expand-notification-stacks-on-hover) is installed.
Same-source banners expand into individual cards while hovered and collapse
on exit. Right-click archives the selected non-transient card. Private
Wayland verified individual dismissal, hover timing and overflow scrolling
with the installed files. Real incoming browser mail awaits physical review.

The [browser color correction](docs/project/current-task.md#previous-round--browser-light-and-dark-theme-colors) is installed.
Helium derives its toolbar from the active MyArch frame color. The
three paired themes passed offline light and dark checks, and the
running Veredas Light browser received the corrected policy.

The [held media key refinement](docs/project/current-task.md#previous-round--held-volume-and-brightness-keys) is installed.
Volume and display brightness start repeating after 240 ms. Private
Wayland confirmed release, disconnect, reversal and native fallback.
The owner confirmed faster taps from the prior update. Physical review
of the new hold timing remains open.

The [responsive OSD update](docs/project/current-task.md#previous-round--responsive-volume-and-brightness-osd) is installed.
It lowers media key dispatch latency, keeps the backlight helper ready
and smooths repeated level changes with immediate numeric feedback.
The private Wayland sample measured about 65 ms from shortcut command to
the mapped OSD for both controls.

The [touchpad, launcher icons and level feedback round](docs/project/current-task.md#previous-round--touchpad-launcher-icons-and-level-feedback)
is installed on the ThinkPad. The touchpad uses a `0.75` scroll factor,
17 installed launcher entries resolve to usable icons, and the volume and
brightness OSD opens at full opacity with a shorter numeric timeout.
Private Wayland and Qt checks passed. Physical scroll feel remains open.

The [feature implementation guide](docs/project/implementation-guide.md)
and [repository skill](.agents/skills/implement-myarch-feature/SKILL.md)
are ready for the next contributor round. They cover interaction states,
Sharp and Rounded, motion, hardware capabilities and validation.

The [menu focus round](docs/project/current-task.md#previous-round--menu-focus-and-applied-selection) is installed.
Applied values, keyboard focus and pointer hover have separate cues in
the shell pickers and revised menus. The Volume path passed with a real
Wayland surface and disposable audio data.

The [panel refinement round](docs/project/current-task.md#previous-round--monitor-calendar-and-battery-refinements) is installed.
Monitors keeps a stable opening size in live sampling. The calendar
selection follows the chosen geometry and the battery panel fits its
visible content. Private Qt and Wayland scale checks passed.

The [rounded corner round](docs/project/current-task.md#previous-round--rounded-corner-consistency) refined bar,
dropdown and gallery geometry and synchronized the saved Sharp or Rounded
style with Hyprland's global application-window radius. The update is
installed. The owner selected Rounded and reported visible corner artifacts
and square switches. The follow-up is live with transparent bar corners,
rounded radio switches and aligned bar and power controls. Qt, private
Wayland and live corner pixel checks passed.

The [menu motion round](docs/project/current-task.md#previous-round--menu-motion-and-global-animation-preference) is installed and
reloaded, with a shared persistent animation switch for Quickshell and
Hyprland. A short tray-menu scale transition and bounded wait for app-provided
options are installed after live measurements exposed repeated menu resizing;
the owner called the result much better. Repeated right-click now toggles the
same app menu, which the owner confirmed at the physical seat. The shared compositor layer fade was
also shortened and affects other layer surfaces. The
owner rejected an experimental accent trail, which has been removed, and
selected fast, simple movement. The physical switch check remains open. The earlier tray
names and themed-menu round uses readable application names and a theme-aware
application menu; physical review of the real app remains open. The earlier tray
motion pass is installed; the owner confirmed its original hover and buttons.
The unmodified scale probe's launcher height assertion fails at scale 2 on
both the prior and current revisions; the bounded diagnostic reached rotation.

The owner confirmed the previously requested shortcuts work, that wallpapers
now appear, and that brightness works with Fn after toggling Fn Lock. The
[previous round](docs/project/current-task.md#previous-round--thinkpad-wallpaper-and-brightness-repair) records the source and installed
asset comparison and brightness command checks; no software repair is claimed.

**ThinkPad T14 Gen 5 AMD** now has [persistent graphical login](docs/audits/2026-12-16-thinkpad-graphical-login.md).
The owner confirmed the login screen after reboot. Both portals started
and the installed Quickshell bar passed preflight. The [migration repairs](docs/audits/2026-12-16-thinkpad-migration-repairs.md)
restored desktop roles, capture tools, appearance, Flatpak, the full
LazyVim profile and Quickshell MCP. The Island notification regressions
passed after font restoration. Continue physical device checks. Spotify registration and
playback require the owner. Keep tty1 for recovery.
Continue from published `main`. Older deployments below refer to the Galaxy Book2.

- **ThinkPad migration review.** The [audit](docs/audits/2026-12-16-thinkpad-migration-audit.md)
  exposed gaps in the package inventory. All 15 groups now report complete
  on this host. Private Wayland tests opened Nautilus, Spotifast and
  Omaview and captured a synthetic display. After reboot the running bar
  inherited both user and system Flatpak export paths.

- **ThinkPad package management.** [yay](docs/project/arch-reinstall.md#install-and-configure-yay)
  13.1.0-1 is installed. Both combined upgrades and the diff menu were
  verified in the saved and effective configuration. AUR lookup passed.

- **ThinkPad security readiness.** Both [supplied labs](docs/audits/2026-12-16-thinkpad-security-readiness.md)
  matched all nine reference cases. GNOME Keyring is installed with a
  dedicated greetd PAM service. The [first reboot](docs/audits/2026-12-16-thinkpad-security-readiness.md#first-physical-login)
  confirmed automatic unlock of the default Login collection.
  Btrfs storage migration needs independent rescue and restore evidence.

- **Disposable security integration.** The [Arch VM pilot](docs/audits/2026-12-15-disposable-login-and-luks.md)
  verified greetd password login with a protected default Login collection,
  cold boots from a LUKS2 root, and header and file recovery on a virtual
  copy. Notebook deployment remains separate.

- **Keyring and disk encryption study.** The [audit](docs/audits/2026-12-15-keyring-and-encryption-study.md)
  compares the supplied Omarchy studies with the notebook and reproduces
  both synthetic labs.

- **Reviewed shell on the Galaxy Book2.** The `e31883a` rollout is the
  installed baseline, with a selective corner-style update in 11 QML
  files. The [active round](docs/project/current-task.md) records the live
  checks and rollback snapshot. The owner previously verified household
  Wi-Fi and the launcher.

- **Current laboratory.** The [cross-shell review](docs/visual/straight-bar/redesign-review.md#december-handoff-review)
  covers 22 panels and the launcher in all six curated variants, two sizes
  and sharp and rounded geometry. It records the separate physical
  acceptance queue. The preview continues to use IBM Plex Mono.

- **Wireless and device controls.** The [Wi-Fi reference](docs/visual/straight-bar/wireless/README.md#redesigned-wi-fi-window)
  covers compact guest sign-in, hidden-network security and institutional
  guidance. The [Bluetooth fixture](docs/visual/straight-bar/wireless/README.md#bluetooth-refinement)
  preserves pairing focus by device, and the
  [volume fixture](docs/visual/straight-bar/volume/README.md) covers independent
  app mute and stream refresh. The [calendar example](docs/visual/straight-bar/calendar/README.md)
  shows repeated month navigation through a shorter month.

- **Bar and transient surfaces.** The [workspace strip](docs/visual/straight-bar/workspaces.md)
  retains its active or focused workspace through reflow. The
  [status tray and hints](docs/visual/straight-bar/status-icons.md) cover item
  identity and fractional-scale pointer handoff. The
  [notification reference](docs/visual/straight-bar/notifications/README.md#transient-banner-refinement)
  covers readable banners and explicit history clearing. The
  [output retirement probe](docs/visual/straight-bar/monitors/README.md#output-retirement)
  verifies preserved wallpaper playback and panel teardown in private Wayland.

- **Design and theme authoring.** The [design guide](docs/design/README.md)
  covers shared controls and component references. The
  [theme-authoring workflow](docs/design/themes.md#preview-and-review)
  includes compact wireless captures and primary action contrast. The
  [palette comparison](docs/visual/straight-bar/contrast-review.md)
  records selected caption contrast, and the
  [paired preview](docs/visual/straight-bar/visual-coherence.md#rounded-control-preview)
  shows the rounded control treatment.

- **Corner style selector.** **Aparência → Cantos** switches the
  notebook shell and preview between Sharp and Rounded. The native session retains the preference
  across reloads. [Menu and geometry reference](docs/visual/straight-bar/visual-coherence.md#rounded-control-preview)

### Earlier project milestones

- **Power and level feedback design.** The [power panel](docs/visual/straight-bar/power/README.md#power-panel-refinement)
  keeps the battery summary visible as controls scroll. F4 uses the same
  layout with synthetic data. The [level OSD](docs/visual/straight-bar/osd/README.md#level-feedback-refinement)
  wraps status text and separates hardware errors from regular readings.

- **Capture and recording design.** The [capture preview](docs/visual/straight-bar/capture.md#capture-and-recording-refinement)
  includes inert image, text, color and recording actions. The recording panel
  presents the controller's selection and active recording states.

- **Shortcuts and agent design.** The [shortcut inventory](docs/visual/straight-bar/shortcuts/README.md)
  keeps long bindings and submap names readable and preserves selection across
  refreshes. The [agent preview](docs/visual/straight-bar/agent/README.md)
  makes the disconnected statuses visible and keeps sample actions in Qt.

- **Package installer design.** The [installer preview](docs/visual/straight-bar/installer-menu/README.md#installer-refinement)
  keeps source, search and marked rows readable, gives review the full
  window, and restores the query and marks when the user returns to browsing.

- **Appearance pickers.** The [theme and wallpaper preview](docs/visual/straight-bar/themes/theme-system.md)
  distinguishes applied and browsed items, keeps the candidate through
  collection updates and shows file preparation feedback.

- **Clipboard and emoji design.** The [clipboard](docs/visual/straight-bar/clipboard/README.md)
  and [emoji](docs/visual/straight-bar/emoji/README.md) previews use framed
  search and distinct selection states. The clipboard preview preserves
  selection through refresh and demonstrates the clear confirmation with
  the standalone sample history.

- **Monitors and resources design.** The [monitors](docs/visual/straight-bar/monitors/README.md)
  and [resource monitor](docs/visual/straight-bar/resources/README.md)
  previews refine output drafts, process selection and narrow layouts. The
  [output retirement probe](docs/visual/straight-bar/monitors/README.md#output-retirement)
  verifies survivor geometry and wallpaper playback after private output removal.

- **Notifications and calendar design.** Notifications retain focus while new
  cards arrive, and the calendar distinguishes today, selected day and sample
  event. See the [notification](docs/visual/straight-bar/notifications/README.md)
  and [calendar](docs/visual/straight-bar/calendar/README.md) previews.

- **Bluetooth and volume design.** The visual laboratory now has consistent
  [Bluetooth](docs/visual/straight-bar/wireless/README.md#bluetooth-refinement)
  and [volume](docs/visual/straight-bar/volume/README.md) controls. The
  keyboard path includes pairing, device removal and app audio. Physical
  device review remains open.

- **Central and session menu redesign.** The [menu guide](docs/visual/straight-bar/central-menu.md)
  shows shared focus and selection patterns, available actions and explicit
  confirmation in the visual laboratory.

- **First shell redesign deployed.** The notebook now uses the current bar,
  launcher and Wi-Fi designs with IBM Plex Mono. The owner verified the
  launcher and household Wi-Fi. The
  [active round](docs/project/current-task.md) records recovery and the
  remaining physical network checks.

- **Design handbook and theme authoring.** The new [design guide](docs/design/README.md)
  gathers shell rules, review steps and the repository skill for theme agents.
  The [bar and Wi-Fi pass](docs/visual/straight-bar/bar-and-wifi/README.md)
  applies the launcher’s state hierarchy across the first redesign pass.

- **Launcher redesign.** The first reference surface establishes shared rules
  for type, alignment, search, selection and feedback. Its preview and private
  application activation results are in the
  [launcher guide](docs/visual/straight-bar/launcher/README.md).

- **Monospaced redesign baseline.** The standalone preview uses IBM Plex Mono
  by default, with `--sans` for comparison. The compact Wi-Fi labels from the
  font study now fit. The [redesign sequence](docs/visual/straight-bar/redesign-sequence.md)
  starts with the bar, launcher and Wi-Fi.

- **Wi-Fi window redesign.** The preview and installed shell have a fixed radio header,
  compact network list and fixed footer for hidden and institutional Wi-Fi.
  Guest sign-in, password recovery, saved profile actions and per-family
  details are available in context. See the
  [wireless preview](docs/visual/straight-bar/wireless/README.md#redesigned-wi-fi-window).

- **Wi-Fi connectivity pilot.** The notebook's Wi-Fi inventory and gateway
  measurements are recorded. A repository pilot reads per-family connectivity
  and offers a portal action. Real captive-portal acceptance remains open.
  See the [Wi-Fi study](docs/audits/2026-12-14-wifi-study.md).

- **Light-theme window shadows.** Hyprland window shadows are disabled for
  light palettes and enabled for dark palettes. The setting follows theme
  switches and is restored on compositor configuration reload. See the
  [active round](docs/project/current-task.md) for verification and recovery.

- **Straight-bar visual coherence.** The first design pass aligns system
  icons, menu order, typography and spacing across the bar and frequently used
  surfaces. The [visual review](docs/visual/straight-bar/visual-coherence.md)
  records light and dark previews and isolated verification. The design is
  ready for owner review in the preview.

- **Browser themes.** Helium follows the active MyArch frame color through a
  managed policy. The earlier accent-based pilot established live refresh
  in the same browser session. The
  [integration guide](docs/visual/straight-bar/themes/browser-integration.md)
  records Omarchy's method, the visual pilot and recovery.

- **Image viewer.** Omaview 0.1.2 is installed and is the default for the
  verified image types, including HEIC, AVIF and JPEG XL. Its opening window
  centers on the active monitor and adapts to its logical dimensions. Live
  and private multi-output geometry checks passed. The
  [active round](docs/project/current-task.md) records evidence and recovery.

- **Centered login screen.** The greeter on tty3 uses the owner reference,
  IBM Plex Sans and the last applied palette. The clock dot expands after
  authentication. Restart and shutdown require confirmation. Private Wayland
  and protocol checks passed. See the [greeter guide](docs/visual/greeter/README.md)
  and [active round](docs/project/current-task.md) for physical checks and recovery.

- **Wallpaper gallery and transitions.** The live picker preloads cached
  previews for the active theme, and the desktop blends in the next
  wallpaper once its media is ready. A three-image Qt measurement took
  31 ms with cached previews and 405 ms with source files. Private
  Wayland verified selection, persistence and crossfading. See the
  [active round](docs/project/current-task.md) for evidence and recovery.

- **Touchpad and status actions.** Two-finger tap sends right-click by
  default. The bar's secondary clicks toggle Wi-Fi and Bluetooth or mute
  and restore the available playback outputs. Hyprland settings and the
  Quickshell reload were verified live. Pointer routing, radio controls
  and multi-output mute were verified in an isolated session. See the
  [active round](docs/project/current-task.md) for verification and recovery.

- **Package installer.** The owner verified official fastfetch and AUR
  Spotify installation. Flatpak uses signed Flathub in the user account,
  with locally searchable app metadata, runtime and permission details,
  and a native transaction review without sudo. A catalog locale fix
  restored name and ID search in the live Portuguese session. Keyboard
  navigation and the floating terminal apply to all three routes. The cyan close cue
  appears when the terminal is ready for a key. See the
  [installer guide](docs/visual/straight-bar/installer-menu/README.md) and
  [active round](docs/project/current-task.md) for verification and recovery.

- **Terminal command colors.** New interactive Foot shells share the theme
  palette across the prompt, file listings, search matches, diffs and
  network information, with automatic color for terminal output.
  See the [terminal guide](docs/project/terminal.md).

- **Workspace underlines.** Occupied workspaces have two-pixel joined lines and the
  selected workspace has a thicker moving line, including when empty. The
  colored background remains. Focused Qt and live bar checks passed after the
  thickness adjustment; the earlier private Hyprland check used the previous
  thickness. Physical interaction review remains open. See the
  [active round](docs/project/current-task.md).

- **Theme-colored folders.** Colloid folder artwork follows each palette's
  accent through folder-only inherited icon variants; other icons remain from
  the original Colloid. Six variants passed private Nautilus and GTK lookup
  checks, and Veredas light is active. Physical review remains open. See the
  [active round](docs/project/current-task.md) for recovery and provenance.

- **Light-theme readability.** Bar text, selected workspace and activity
  indicators adapt to their background; Neovim selects the correct light or
  dark mode and adjusts syntax and diagnostic contrast. All six paired themes
  passed focused checks; the live Veredas light bar and installed editor were
  verified. Physical acceptance remains open. See the
  [active round](docs/project/current-task.md) for evidence and recovery.

- **Menu coherence and navigation.** The central and session menus share row
  typography, selection and icon treatment. Right advances, Left returns, and
  logout, restart and poweroff still require confirmation. Fixture and private Wayland
  checks passed; physical visual and keyboard review remain open. See the
  [active round](docs/project/current-task.md) for evidence and recovery.

- **System session menu.** Super+Escape opens the live session menu. Logout,
  restart and poweroff ask for confirmation; the central System menu reaches
  the same confirmations. Isolated checks and live menu IPC passed; physical
  input and real power-cycle acceptance remain open. See the
  [active round](docs/project/current-task.md) for evidence and recovery.

- **Brazilian keyboard.** The notebook's personal Hyprland input override uses
  the default Brazilian ABNT2 layout. Hyprland reports it on all five keyboard
  devices without configuration errors; physical key and shortcut review is
  pending. See the [active round](docs/project/current-task.md) for recovery.

- **ImageMagick capture verification.** The official ImageMagick package
  is installed on the development notebook. All 11 capture tests passed.
  The [active round](docs/project/current-task.md) records verification and
  package recovery.

- **Omarchy performance study.** The [MyArch audit](docs/audits/2026-12-13-omarchy-performance-study.md)
  maps the effective process groups and records the passive sample and private
  CPU contention comparison. The next step is verifying graphical session
  and app placement in a disposable login.

- **Notebook responsiveness.** TuneD Balanced is saved for AC after the
  [private comparison](docs/audits/2026-12-13-notebook-responsiveness.md).
  Quickshell 0.3.2 was rebuilt against Qt 6.12.1 and verified live. The
  [active round](docs/project/current-task.md) records recovery and the
  power and temperature tradeoffs of the AC profile.

- **Direct panel switching.** Clicking another panel button on the bar replaces
  the open panel in one click. Outside dismissal remains available. The
  [active round](docs/project/current-task.md) records verification and rollback.

- **Minimal desktop motion.** Application window, workspace, bar indicator and
  Quickshell panel animations are deployed. The [active round](docs/project/current-task.md)
  records runtime verification, recovery and pending physical motion review.

- **Picker vertical arrows.** The deployed correction makes Up and Down step
  through a single row and move between rows in larger galleries. See the
  [active round](docs/project/current-task.md) for verification, recovery and
  pending physical acceptance.

- **Picker sizing and navigation.** The deployed refinement increases both
  appearance pickers, removes unused gallery space and repairs arrow navigation.
  The [active round](docs/project/current-task.md) records tests, recovery and
  pending physical review.

- **Theme and wallpaper picker refinement.** The deployed change corrects a stale
  gradient compatibility warning, enlarges the theme picker and makes wallpaper
  selection a minimal direct-activation gallery. See the [active round](docs/project/current-task.md)
  for verification, recovery and pending physical review.

- **Paired owner themes.** Lula, Oráculo and Veredas are deployed as light/dark pairs; the [active round](docs/project/current-task.md) records tests, recovery and pending physical review.

- **Omarchy theme compatibility.** The [active round](docs/project/current-task.md) deploys directory-based palette, preview and still-wallpaper discovery alongside JSON themes. The 24 official palettes at the pinned revision parse; looping video with primary-output audio and fullscreen pause, existing theme migration, Foot color overrides, selected shell roles and Hyprland gradients are deployed. Folder-only variants inherit Colloid; other application overrides and advanced transitions remain open; physical review is pending.

- **Theme wallpaper collections.** The [theme guide](docs/visual/straight-bar/themes/theme-system.md#per-theme-wallpaper-collections) describes per-theme packaged and user image folders, deployed without adding images; saved wallpaper selections are preserved. Isolated checks passed and physical review remains open.

- **Window dismissal.** The [active round](docs/project/current-task.md) deploys outside-click and Escape dismissal across interactive bar surfaces, with light backdrops for the launcher, capture and recording, main menu, themes, wallpapers, shortcuts and clipboard. Isolated input and geometry checks passed; physical and multi-output input review remains open.

- **Wi-Fi bar icon.** The [rounded Wi-Fi icon family](docs/visual/straight-bar/status-icons.md#wifi-icon-refresh) is deployed across signal and availability states; fixture and synthetic visual checks passed, with physical review pending.

- **Notification system.** The [source-aware notification center](docs/visual/straight-bar/notifications/README.md) is deployed with persistent quiet mode and history, fullscreen policy, explicit code and link actions, and six shortcuts. Private D-Bus and compositor checks passed; owner review with real applications remains open.

- **Smart screen recording.** The [active round](docs/project/current-task.md) records audio choices and area, window-rectangle or display selection. Physical recording, pointer and microphone review remains open.

- **Clipboard responsiveness.** The [clipboard preview round](https://github.com/PedroAugustoOK/myarchlinux/blob/69e7641/docs/project/current-task.md) records immediate image preview requests and a bounded open-panel cache, deployed and awaiting physical review.

- **Launcher responsiveness.** The [catalog round](https://github.com/PedroAugustoOK/myarchlinux/blob/080a1c1/docs/project/current-task.md) records the deployed resident catalog, expanded application coverage, metadata search and verification.

- **Portable charge control.** The [active round](docs/project/current-task.md) records the deployed Samsung slider, UPower switch and desktop fallback. A temporary 91% setting was verified and the original 100% restored.

- **Power menu review.** The [menu repair](https://github.com/PedroAugustoOK/myarchlinux/blob/6b5eb31/docs/project/current-task.md) records keyboard navigation, bounded extra actions and charge-limit reporting.

- **Resource and power surfaces.** The resource monitor icon sits just right of
  the clock with its panel below. The battery is the rightmost status icon and
  its panel follows the owner's square reference with its extra actions in a secondary menu. The [design round](https://github.com/PedroAugustoOK/myarchlinux/blob/93df3b7/docs/project/current-task.md)
  records deployment, checks and recovery. Physical review remains open.

- **Stay awake indicator.** A coffee icon appears to the left of the clock
  while the explicit stay-awake setting is active. The [active round](docs/project/current-task.md) records its fixed color and the recording indicator. Physical appearance review remains open.

- **Notebook power and session protection.** The [energy panel and idle controls](docs/project/notebook-power.md)
  are deployed with TuneD, UPower, swayidle and swaylock. Physical unlock,
  sleep and dock acceptance remain open. Disk hibernation requires the
  [separate resume setup](docs/project/notebook-power.md#preparing-a-machine). See the [power round](https://github.com/PedroAugustoOK/myarchlinux/blob/edfcc5e/docs/project/current-task.md).

- **Clipboard window size.** The deployed clipboard window is 768 × 500
  logical pixels when space permits, with a taller history list. It remains
  centered and bounded by the output; [verification and recovery](https://github.com/PedroAugustoOK/myarchlinux/blob/6eb5c3e/docs/project/current-task.md)
  are recorded for the active round. Physical review remains open.

- **Circular workspace shortcuts.** Super+Page Up and Super+Page Down cycle
  through workspaces 1–10 with wraparound. The [workspace round](https://github.com/PedroAugustoOK/myarchlinux/blob/68ecd93/docs/project/current-task.md)
  records isolated compositor and live registration checks. Dedicated keys and
  keypad 9/3 are registered, including either Num Lock state; physical input
  remains to be tested.

- **File manager and pop shortcut.** Super+Shift+F requests a new window when
  the chosen file manager provides a matching desktop action; two additional
  Nautilus windows were verified in an isolated session. Super+O runs the
  [pop/pin behavior](docs/project/hyprland/window-pop.md). The live binding and
  event handler are installed; physical input and cross-monitor acceptance remain
  open.

- **Hint text fitting.** [Bar hover hints](docs/visual/straight-bar/status-icons.md#hover-hints) round dimensions upward and wrap long text; the notification center hover hint was removed. Fixture checks passed; physical review remains pending.

- **Minimal bar hover.** Wi-Fi and volume hints show the network name and output percentage when available; workspace and notification-center hover previews were removed. Fixture verification passed and physical review remains open.

- **Bar hover hints.** The [themed status hints](docs/visual/straight-bar/status-icons.md#hover-hints) are deployed with placement below the bar. Fixture tests passed; actual pointer and edge placement remain for physical review.

- **Clock and launcher feedback.** The [clock and launcher round](https://github.com/PedroAugustoOK/myarchlinux/blob/56569b1/docs/project/current-task.md) records the deployed feedback corrections. Fixture tests passed; physical review remains pending.

- **Bar status icons.** [Wi-Fi, Bluetooth, audio, notifications and tray states](docs/visual/straight-bar/status-icons.md) use existing adapters and are deployed. IA and Monitors remain unchanged. Fixture checks passed; physical and real-transition acceptance remain open.

- **Wi-Fi detail states.** The [compact password and retry flow](docs/visual/straight-bar/wireless/README.md#wi-fi-detail-and-password-states) is deployed with a verified previous-file backup. Fixture tests passed; real network and physical review remain pending.

- **Bar window proportions.** The [bar proportions round](https://github.com/PedroAugustoOK/myarchlinux/blob/03c745a/docs/project/current-task.md) records density adjustments, a verified live reload and the previous shell snapshot. Owner physical acceptance remains pending.

- **Compact wireless panels.** The owner authorized deployment of the [compact proposal](docs/visual/straight-bar/wireless/README.md#compact-implementation-and-recovery). The original installed files were backed up, the compact files match the installed shell and the owner reported that the appearance looked good. Comprehensive interaction and multi-output checks remain open.

- **Clean Arch setup.** GitHub publication works. The
  [initial configuration round](https://github.com/PedroAugustoOK/myarchlinux/blob/2d574f6/docs/project/current-task.md) records the
  live DNS transition, audio checks and isolated foreground bar test.
  The notebook completed two
  [physical Hyprland runs](https://github.com/PedroAugustoOK/myarchlinux/blob/2d574f6/docs/project/current-task.md#physical-acceptance-results).
  The seat keyboard test, foreground bar, launcher and return to the
  console passed. The standalone session is running on `tty2` with
  `tty1` available for recovery. After reboot, the session and MyArch
  bar were started again manually. The installed Helcanium browser opened
  a test link as a native Wayland window.
- **First usable desktop configuration.** The live session has the
  application launcher, theme and wallpaper selectors, and initial
  Hyprland shortcuts. Foot is the terminal, and appearance configuration
  uses Super+Ctrl shortcuts. The AppLauncher reads desktop-entry icons and
  uses Colloid with fallback for missing artwork and a vertical ten-row
  viewport based on the owner's new reference. Theme and wallpaper use the
  reference galleries with live Apply actions and persist across session restart.
  Quickshell surfaces have theme-colored borders. The
  [Omarchy theme investigation](docs/visual/straight-bar/themes/omarchy-investigation.md)
  records cross-application theme work. The [system theme review](docs/visual/straight-bar/themes/system-review-2026-12-11.md)
  documents the former partial-application failure. The [theme system guide](docs/visual/straight-bar/themes/theme-system.md)
  covers deployed recovery, validated user themes and adapter behavior.
  Theme selection updates
  Hyprland borders and saves wallpapers per theme. Super+Enter resolves the
  selected default terminal, currently Foot, whose configuration includes the
  generated colors; running Foot PTYs also receive color updates. Nautilus is
  the directory handler with Colloid icons and Super+Shift+F; the former
  example also provided Super+E. Its project-owned extension updates the palette
  in open windows; folder-only variants inherit the base Colloid icon theme.
  The active Nautilus process needs reopening to load the revised CSS
  priority. [Nautilus guide](docs/visual/straight-bar/themes/nautilus.md).
  The GTK portal reports the dark appearance preference.
  [Runtime guide](docs/visual/straight-bar/runtime-pilots.md#start-the-local-runtime-pilot).
  Physical mouse discovery and the reported link transition are deferred.
- **Hyprland configuration.** The [guide and category index](docs/project/hyprland-configuration.md)
  map the installed entry point, 12 versioned system modules, optional personal
  files and final `myarch.lua`. The unused generated example was archived.
  A personal monitor rule keeps the notebook at 100% on reload. Tiled windows use a measured 10 logical pixel gap between borders, screen edges and the reserved bar. Live theme
  changes respect personal border colors. The [61 shortcuts](docs/project/hyprland-keybindings.md)
  were preserved through migration. The new shortcuts-window binding brings the count to 68 before the new Super+O binding; 79 are now registered without duplicate key combinations or configuration errors.
  The [earlier regression](docs/audits/2026-12-11-hyprland-bindings-regression.md)
  and recovery are recorded separately. Five application roles are read at
  launch. The future picker, music selection and physical checks remain open.
- **Sharp window frames.** Hyprland defaults to square corners and a two-pixel
  border. On configuration reload, the straight bar and common panel frames
  follow the effective Hyprland border width and radius. Colors, shadows and
  opacity remain separately managed. Rounded remains future design work.
  [Design and precedence](docs/project/hyprland/design.md).
- **Workspace indicators.** The [bar guide](docs/visual/straight-bar/workspaces.md)
  covers active, occupied and urgent states and wheel navigation. Workspace
  hover previews were removed at the owner's request. The delivery review found no blocking issue and reran the
  isolated Qt suite. Live bar deployment and isolated geometry were previously
  verified. Real urgency and physical interaction remain open.
- **Floating straight bar.** The live bar has 10 logical pixel top and side
  margins, measures 34 pixels high and reserves 44 pixels, leaving a 10 pixel gap to tiled windows. The clock displays the Portuguese weekday and time in 12- or 24-hour format, using the theme accent for focus and calendar selection.
  Scale and output replacement were checked privately; physical review remains
  open. The bar margin is currently a fixed value, independent of personal
  changes to Hyprland gaps.
- **Central menu and resource monitor.** Super+Alt+Space opens the
  [central menu](docs/visual/straight-bar/central-menu.md); unimplemented actions
  are marked unavailable. The [resource monitor](docs/visual/straight-bar/resources/README.md)
  is available from the bar and samples supported metrics only while open.
  Physical keyboard and visual acceptance remain open. The repository laboratory
  also corrects process selection after empty searches and reopening; this
  refinement has not been deployed.
- **Clipboard.** The [clipboard guide](docs/visual/straight-bar/clipboard/README.md)
  covers universal shortcuts, the live private text/PNG history, deletion,
  sensitive hints and limitations. The panel and 79 bindings are deployed.
  Physical workflow acceptance and automatic clipboard restoration are open.
- **Capture menu.** Super+Ctrl+C opens the centered capture menu with
  screenshot, recording, OCR and color selection. The
  [capture guide](docs/visual/straight-bar/capture.md) covers dependencies,
  privacy, tests and recovery. A stuck text selection was recovered, and OCR now
  uses one selector with closed stdin and a timeout. The live text and color selectors appeared and cancelled consecutively; physical selection and paste remain open.
- **Keyboard shortcuts window.** The [centered shortcuts window](docs/visual/straight-bar/shortcuts/README.md)
  opens from the central menu, reads the current Hyprland bindings and refreshes
  only while open. It displays descriptions without exposing or executing bind
  commands. Super+Ctrl+K opens it; physical
  keyboard and visual acceptance remain open.
- **Level feedback.** The [volume and brightness OSD](docs/visual/straight-bar/osd/README.md)
  uses the same square slider as the Volume and Monitors panels; shortcuts report
  unchanged boundary values. The live Arch mark is a glyph. Physical keyboard
  and visual acceptance remain open.
- **Typography.** IBM Plex Sans and Mono, Material Symbols Rounded, Nerd
  symbols and Noto Color Emoji are configured; Colloid remains the application
  icon theme. Foot retains its previous default size. [Typography and recovery](docs/project/typography.md).
  The owner still needs to review readability and the greeter on the notebook.
- **Neovim IDE.** [LazyVim and Neo-tree](docs/project/neovim.md) are installed
  with Lua and Python tools, JSON/YAML and QML language servers, Python
  debugging and task execution. Super+Shift+N selects it in the default
  terminal. Its semantic palette follows MyArch theme changes in the running editor;
  physical appearance and interaction remain to be checked.
- **Screenshot and recording.** Print opens Omasnap; Alt+Print opens the
  recording options or stops the current recording. The live notebook's
  Intel GPU successfully encoded a test video with system audio. Region
  selection and screenshot editing still need physical-seat acceptance.
  [Usage, dependencies and evidence](docs/visual/straight-bar/capture.md).
  A subsequent Hyprland configuration permission error was cleared by
  reloading the verified-readable installed file; the guide records a safer
  deployment procedure.
- **Notebook language.** The system and user manager default to Brazilian
  Portuguese. The obsolete Breton locale and message catalogs were removed
  from active use. [Locale setup and recovery](docs/project/arch-reinstall.md#configure-the-notebook-language).
- **AUR helper.** yay 13.1.0 is installed from its source recipe and the
  user profile enables the combined upgrade and diff menus.
  [Setup and verification](docs/project/arch-reinstall.md#install-and-configure-yay).
- **Accepted system baseline.** The [system decision](docs/decisions/0004-system-baseline.md)
  selects Arch `linux` with CachyOS EAC as a separate boot entry, NetworkManager
  with `wpa_supplicant` and `systemd-resolved`, BlueZ, and PipeWire with
  WirePlumber over ALSA.

- **Notebook baseline.** NetworkManager now uses systemd-resolved.
  System and resolved DNS lookups, Wi-Fi connectivity and the SSH
  handshake passed after the [DNS transition](docs/project/notebook-dns.md)
  and a controlled Wi-Fi reconnect. A fresh authenticated SSH login from
  the workstation remains pending. The EAC boot entry has a separate
  hardware and recovery check.
- **Codex account profiles.** Profiles 1 and 2 are saved privately and were
  verified as distinct. The installed `cx-add` helper can register profile 3
  through an isolated device login when the owner is ready. The switcher uses
  credential snapshots; later refreshes are not saved back automatically.
  [Setup and recovery](docs/project/arch-reinstall.md#restore-the-codex-account-switcher).
- **Quickshell MCP.** Restored the pinned server cache on the fresh Arch
  install. A fresh Codex thread in the real checkout exposed the nine
  allowed tools and completed two real calls.
  [Restore and verify](docs/project/arch-reinstall.md#restore-the-quickshell-mcp).
- **Audio integration.** The pre-reinstall notebook routed audio through
  PipeWire and WirePlumber over ALSA. The experimental Volume panel controls default
  devices, microphone and output mute, and active playback streams.
  [Run the live adapter](docs/visual/straight-bar/runtime-pilots.md#live-audio-controls).
  [Verification](docs/audits/2026-12-04-straight-bar-wayland-host.md#notebook-audio-integration).
- **Network and Bluetooth integration.** The experimental NetworkManager
  and BlueZ panels control Wi-Fi and Bluetooth from separate surfaces.
  The Wi-Fi panel reads real connection details. The Bluetooth panel can
  handle BlueZ pairing prompts directly.
  [Run the live adapters](docs/visual/straight-bar/runtime-pilots.md#live-network-and-bluetooth-controls).
- **Local runtime pilot.** A foreground launcher starts the experimental
  bar with the session application catalog and live service adapters.
  Notifications start when the D-Bus name is free and support banners, DND and persistent history.
  The brightness IPC shows the read or applied backlight level in the OSD.
  [Start the local pilot](docs/visual/straight-bar/runtime-pilots.md#start-the-local-runtime-pilot).
- **Straight-bar design.** The [26 px top bar](experiments/visual/straight-bar/preview-26px.png),
  centered launcher and independent panels are the current Quickshell design
  track. The [December redesign](docs/visual/straight-bar/redesign-2026-12/README.md)
  was refined against the owner's nine new references, including live panels and
  separately identified fixture-only designs. Use the [MyArch visual references](docs/visual/straight-bar/README.md)
  and the [Qt preview](README.md#run-the-straight-bar-preview).
- **Design set ready for review.** The [complete design index](docs/visual/straight-bar/completion/README.md)
  covers all 19 active preview surfaces. Official Packages, AUR and Flatpak
  have individual windows and routes through the centered Arch menu.
  The live desktop provides theme and wallpaper pickers as separate windows.
- **Arch menu and launcher pilot.** The experimental host opens the centered
  menu from the Arch mark or `panel toggle archMenu`. **Aplicativos** hands
  keyboard input to the launcher. The [runtime pilot guide](docs/visual/straight-bar/runtime-pilots.md#try-the-experimental-bar-in-hyprland)
  documents the disposable catalog.
- **Reversible desktop pilot.** The [nested runner](docs/visual/straight-bar/runtime-pilots.md#run-the-nested-pilot-on-omarchy)
  was verified with a private Wayland parent and in the notebook's local
  graphical session. The Omarchy workstation still needs its local preflight.
- **Surface design review.** The [11 straight-bar comparisons](docs/visual/straight-bar/minimal/README.md)
  show a shared square frame, flatter content and lavender focus and selection,
  with compact examples for the launcher, Bluetooth and clipboard.
- **Energy and session designs.** Press F4 for the charging and desktop
  [Energy and Battery examples](docs/visual/straight-bar/power/README.md).
  F5 opens the independent keyboard-driven Session menu, with simulated
  confirmation for sign-out, restart and shutdown.
- **Emoji picker design.** Press F6 for the
  [centered emoji picker](docs/visual/straight-bar/emoji/README.md). The
  search, categories and recent choices run on a local sample catalog,
  with simulated copy and a keyboard-focused grid.
- **System Resource Monitor design.** Press F7 for the
  [sample metrics and read-only process table](docs/visual/straight-bar/resources/README.md).
  Compact windows split the metrics and searchable, sortable process table
  into separate views.
- **Clipboard design review.** Press F3 to open the centered
  [Clipboard preview](docs/visual/straight-bar/clipboard/README.md). It uses
  a single dark surface, a divider and lavender accents for search focus
  and selection.
- **OSD design.** The lower-center [Volume and Brightness indicator](docs/visual/straight-bar/osd/README.md)
  shows sample levels and mute, then dismisses automatically.
- **IA design.** The independent [IA panel](docs/visual/straight-bar/agent/README.md)
  shows agent and subscription status, sample usage windows and two header
  icons for the simulated Codex launch and `AGENTS.md` edit.
- **Notifications design.** The standalone preview's [bell between IA and Wi-Fi](docs/visual/straight-bar/notifications/README.md)
  opens sample notices, expandable actions and archive history.
- **Calendar and Clock design.** Select the center clock to open the
  [compact month view](docs/visual/straight-bar/calendar/README.md). The
  clock stays in the bar, with Today and the 12/24-hour toggle below the grid.
- **Monitors design.** The independent [Monitors panel](docs/visual/straight-bar/monitors/README.md)
  follows the new sharp reference. The live panel controls internal brightness,
  applies session-only scale with header actions shown for pending changes,
  and shows current resolution, refresh rate and orientation as read-only
  values. Header actions align with the display tile and fade without changing
  panel height. All bar panels and the
  launcher were checked in isolation at four output scales; physical slider
  and multi-output visual acceptance remain pending.
- **Volume design.** The independent [Volume panel](docs/visual/straight-bar/volume/README.md)
  places output and microphone first, opens with focus on the output slider
  and groups sample application controls under a collapsible row.
- **Wireless designs.** The [Wi-Fi and Bluetooth captures](docs/visual/straight-bar/wireless/README.md)
  show the shorter Wi-Fi overview, inline Bluetooth retry and keyboard-focused
  details.
- **Island learning material.** The Minflair reference remains pinned to
  `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`. The [Island preview](experiments/visual/preview/README.md),
  [visual findings](docs/visual/island-visual-v1-audit.md) and the
  [review gate](docs/visual/island-visual-quality-gate.md) remain available.
  The compact Wallpaper renderer comparison stays deferred.
- **Runtime pilots.** The [pilot run guide](docs/visual/straight-bar/runtime-pilots.md)
  and the [Wayland audit](docs/audits/2026-12-04-straight-bar-wayland-host.md)
  cover the launcher, workspaces, overlays and opt-in service adapters.
  Deployment and the Omarchy workstation remain outside the design round.
  [Scope decision](docs/decisions/0003-straight-bar-design-scope.md).

## Validation and history

The complete 52-test run had three failures, two errors and three skips in
historical Island/capture checks: missing ImageMagick and Noto Sans affected
capture and preview, while the compact-focus failure was reproduced on the
`55c65fa` baseline. The comparator passed with privately extracted
ImageMagick; see the [active round](docs/project/current-task.md#theme-deployment-and-review).

Run the [straight-bar suite](docs/project/CHATGPT.md#validation-environments)
with `python -m unittest discover -s tests -p 'test_straight_bar_preview.py' -v`.
The complete suite runs with `python -m unittest discover -s tests -v`.
The [organization audit](docs/audits/repository-organization.md) records
the latest repository-wide review and its verification.

The [previous detailed handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/e1d2bcd42dc60a9391b3835f758511128b898eca/PROJECT_STATE.md)
preserves the full Island defect and capture summary, runtime pilot history
and machine tooling notes. Earlier milestones are in the
[chronological archive](docs/history/stages-01-45.md).
