# MyArchLinux Roadmap

This is the concise phase plan and current defect register. See [PROJECT_STATE.md](PROJECT_STATE.md) for the project snapshot and the [active round](docs/project/current-task.md) for the work to resume. The [visual audit](docs/visual/island-visual-v1-audit.md) and linked reports contain evidence. Historical register entries may be superseded by later stage updates. Priorities are impact classifications, not deadlines.

## Development phases

**ThinkPad T14 Gen 5 AMD** now has [persistent graphical login](docs/audits/2026-12-16-thinkpad-graphical-login.md).
The owner confirmed the login screen after reboot. Both portals started
and the installed Quickshell bar passed preflight. The [migration repairs](docs/audits/2026-12-16-thinkpad-migration-repairs.md)
restored desktop roles, capture tools, appearance, Flatpak, the full
LazyVim profile and Quickshell MCP. The Island notification regressions
passed after font restoration. The owner confirmed the requested shortcuts,
that wallpapers now appear, and that brightness works with Fn after toggling
Fn Lock. See the [previous round](docs/project/current-task.md#previous-round--thinkpad-wallpaper-and-brightness-repair)
for the diagnostic evidence. Spotify registration and
playback require the owner. Keep tty1 for recovery.
Continue from published `main`. Older deployments below refer to the Galaxy Book2.

1. **Minflair reverse engineering — learning reference:** use the inspected source and behavior to study Quickshell and QML.
2. **Island Visual v1 — learning laboratory:** the preserved preview has experimental coverage of all eleven named panels. The [visual specification](docs/visual/minflair-visual-specification.md#current-island-visual-v1-evidence) summarizes the measured contracts and open review choices. The quality gate remains open.
3. **Project-owned Quickshell design — updated owner references:** the [December redesign](docs/visual/straight-bar/redesign-2026-12/README.md) maps all nine new reference images to current surfaces, notes fixture-only controls and records remaining differences. The [complete design index](docs/visual/straight-bar/completion/README.md) maps the broader set and shortcuts. Review uses the [standalone Qt preview](README.md#run-the-straight-bar-preview). The [first visual coherence pass](docs/visual/straight-bar/visual-coherence.md) covers the bar, central and session menus, shared controls and representative windows. Owner review and the remaining window styles are open.
4. **Arch Linux environment and integration — initial desktop session configured:** the [layered Hyprland session](docs/project/hyprland-configuration.md) loads 12 versioned system modules, then personal overrides by category. The installed configuration preserves the notebook scale and personal border overrides. Five replaceable application roles are ready for a future picker. The [consolidated shortcuts](docs/project/hyprland-keybindings.md) are installed, but the [active-session audit](docs/audits/2026-12-11-hyprland-bindings-regression.md) found missing focus, workspace, drag and media bindings; a controlled reload and reviewed installation restored the shortcuts, including four new directional window swaps; 85 combinations including notifications, power, session protection, dedicated and keypad circular workspace navigation, Super+O, clipboard, shortcuts and capture menus are registered and physical acceptance remains open; the music choice remains open. The [power and session controls](docs/project/notebook-power.md) are deployed pending physical unlock, sleep and dock review. Manual and locked-idle controls are installed. A [LUKS2 and Btrfs guest](docs/audits/2026-12-29-encrypted-resume.md) resumed successfully. Migration and physical resume remain open. The [clipboard history](docs/visual/straight-bar/clipboard/README.md) and universal shortcuts are deployed, with physical acceptance and automatic restoration still open. The [capture menu](docs/visual/straight-bar/capture.md) adds OCR and color selection, pending physical selection review. The [shortcuts window](docs/visual/straight-bar/shortcuts/README.md) reads the current bindings and refreshes on demand. The straight bar floats with 10-pixel top and side margins. Frame geometry follows Hyprland until a corner style is selected in the [Appearance menu](docs/visual/straight-bar/visual-coherence.md#rounded-control-preview). The Sharp and Rounded selector is installed on the notebook and passed the live menu check. The saved style and reload were exercised in isolation. The [central menu](docs/visual/straight-bar/central-menu.md) and [live resource monitor](docs/visual/straight-bar/resources/README.md) are deployed with unsupported actions and readings identified; physical review remains open. The [volume and brightness OSD](docs/visual/straight-bar/osd/README.md) is deployed and awaits physical shortcut review. [System typography](docs/project/typography.md) is deployed and awaits physical readability and login review. [Neovim](docs/project/neovim.md) is configured as the replaceable editor with live MyArch colors, Python debugging and QML/Python/JSON/YAML language tools; physical review remains open. The [theme review](docs/visual/straight-bar/themes/system-review-2026-12-11.md) records the original failure; [theme improvements](docs/visual/straight-bar/themes/theme-system.md) are deployed with private recovery, palette and adapter verification. The [Helium adapter](docs/visual/straight-bar/themes/browser-integration.md) follows the active frame color and was verified in the live session. Physical theme review remains open. [Nautilus](docs/visual/straight-bar/themes/nautilus.md) is installed with live palette updates and per-theme folder colors; physical owner review remains open. The [monitor redesign and scaling checks](docs/visual/straight-bar/monitors/README.md) are implemented; physical brightness adjustment and multi-output visual acceptance remain open. [Screenshot and recording controls](docs/visual/straight-bar/capture.md) are installed; physical-seat selection and editing remain to be checked. The [notification system](docs/visual/straight-bar/notifications/README.md) is deployed with source-aware cards, history and keyboard shortcuts; real-application acceptance remains open. The [active round](docs/project/current-task.md) records verification and the next acceptance check. Physical Bluetooth discovery and reconnect diagnostics are deferred. The [nested pilot](docs/visual/straight-bar/runtime-pilots.md#run-the-nested-pilot-on-omarchy) remains available for the Omarchy workstation.
5. **Graphical login — centered design deployed:** the [Quickshell greeter](docs/visual/greeter/README.md) on tty3 follows the last applied theme and expands the clock dot before entering Hyprland. Restart and shutdown have confirmation. Verify the new login and power actions from the physical seat.
6. **Performance, usability, reliability and maintenance — ongoing principles and future refinement:** claims require comparable measurements.

## Defect register

[Screen protection](docs/project/notebook-power.md#screen-saver-and-idle-settings)
is deployed. Private Wayland verified settings, a focused idle inhibitor,
clock dismissal after unplug and display wake under swaylock. Physical
authentication, sleep and dock wake remain to be checked.

The [central update action](docs/visual/straight-bar/installer-menu/README.md#update-the-system)
is deployed. Package transactions share a lock and report failures per
stage. The first full notebook upgrade remains with the owner.

The [Codex account switcher repair](docs/project/current-task.md#previous-round--preserve-codex-credentials-across-account-switches)
preserves refreshed credentials and passed disposable profile checks with the
installed CLI. Existing invalid logins require the owner's device authorization.

The [package removal menu](docs/visual/straight-bar/installer-menu/README.md#remove-installed-packages)
is installed for Arch, foreign packages and Flatpaks. The review focuses
Remove, and the terminal applies the approved list without a second
confirmation. Disposable package stores verified dependency handling.

The [window title button default](docs/project/hyprland/windows.md#title-bar-buttons)
is applied on the notebook. GTK and Chromium-family applications were checked
in private Hyprland, and the existing close shortcut remains registered.

The [Fastfetch layout](docs/project/terminal.md#fastfetch) is installed.
The section frames align and use distinct colors for labels. RAM and disk
show used and total sizes. Native Fastfetch checks verified the usage colors
at the thresholds, and private Foot verified the layout in both modes.

The [output-aware window sizing](docs/project/current-task.md#previous-round--fit-system-windows-to-their-output) is deployed.
System surfaces fit the usable output and stay accessible on short and
rotated displays. Private tests covered live work-area changes, the GTK
Open and Save dialogs and a pinned window moved to a smaller monitor.

The [curated application installer refinements](docs/project/current-task.md#previous-round--streamline-curated-app-installation)
are deployed. Curated shortcuts open the fitted terminal. Private tests
verified that a newly registered browser cannot displace a previous
fallback for HTTP or HTTPS and that explicit choices remain effective.

The [straight bar frame and workspace refinements](docs/project/current-task.md#previous-round--refine-the-straight-bar-frame-and-workspace-updates)
are deployed. The notebook's lower outline now matches the other edges at
125%. Private tests reproduced the wrong selection when a second monitor
took focus and verified that the bar now follows its own output. The
selection marker stays present through changes to the numbered workspace list.

The [desktop startup preferences](docs/project/current-task.md#previous-round--restore-desktop-choices-at-startup)
are installed.
The scale reset is covered by a cold private Hyprland launch and live
reload. New shell and radio service processes recovered the saved theme
and radio states in isolation.

The [editor palette adapters](docs/project/current-task.md#previous-round--apply-the-myarch-palette-to-more-editors)
are installed.
The catalog now has native MyArch themes for every listed editor. Private
Wayland verified live updates in the graphical editors, and an isolated
terminal verified Helix startup and reload.

The [GTK file chooser contrast refinement](docs/project/current-task.md#previous-round--improve-file-chooser-contrast)
is installed. Small folder outlines and selection cues follow the active
MyArch palette. Private Wayland verified the contrast in both modes and
after a fresh portal startup.

The [Do Not Disturb indicator](docs/project/current-task.md#previous-round--do-not-disturb-activity-indicator) is installed.
The bell uses the clock's shared activity slots and follows the existing
notification state and shortcut.

The [central menu search](docs/project/current-task.md#previous-round--type-to-search-in-the-central-menu) is installed.
The heading shows the field on first input. Search results keep the menu's
existing action routes and keyboard handoff.

The [default applications menu](docs/project/current-task.md#previous-round--default-applications-menu) is installed.
It shows applied choices for the five roles. Private Wayland verified browser
association switching and keyboard navigation.

The [compact themed btop shortcut](docs/project/current-task.md#previous-round--compact-themed-btop) is installed.
Its window is smaller and stays centered. The six palettes passed a live
refresh in private Wayland.

The [clock spacing round](docs/project/current-task.md) is installed. Shared
slot geometry aligns activity indicators and Resource Monitor around the
clock. Regular and compact layout checks passed at 125%.

The [text editor installation menu](docs/project/current-task.md) is installed.
Six curated editors use the existing package routes. The official and AUR
review, keyboard handoff and installed Neovim state passed isolated checks.

The [browser installation menu](docs/project/current-task.md) is installed.
The five curated browsers use the existing official and AUR installer.
The package identity, review and keyboard handoff passed isolated checks.

The [broader browser palette round](docs/project/current-task.md) is installed.
Helium, Chromium, Chrome and Brave passed a live palette refresh in private
Wayland. Firefox passed after restart with the per-profile stylesheet import.
Additional browser families and packaging formats need their own theme support.

The [browser focus and screenshot location round](docs/project/current-task.md)
is installed. The browser activation request follows the existing window
across workspaces, and new screen captures use the configured XDG Pictures
directory. Both behaviors passed private Wayland verification.

The [notification stack refinement](docs/project/current-task.md#previous-round--expand-notification-stacks-on-hover) is installed.
Hover expands cards from the same source and pauses their timers. Right-click
dismisses one card. Private Wayland verified pointer and scroll behavior.
Review incoming mail at the physical seat.

The [browser color correction](docs/project/current-task.md#previous-round--browser-light-and-dark-theme-colors) is installed.
The frame seed restored light and dark toolbar polarity for the six paired
variants in Helium. The active light policy was verified in the live browser.

The [held media key refinement](docs/project/current-task.md#previous-round--held-volume-and-brightness-keys) is installed.
The four adjustment keys repeat sooner and keep compositor-tracked stop
conditions. Review the new hold feel at the physical keyboard. The owner
confirmed the faster taps from the
[responsive OSD update](docs/project/current-task.md#previous-round--responsive-volume-and-brightness-osd).

The [touchpad, launcher icons and level feedback round](docs/project/current-task.md#previous-round--touchpad-launcher-icons-and-level-feedback)
is installed on the ThinkPad. The native scroll factor offers finer control,
the launcher resolves installed icon files as its catalog updates, and the
volume and brightness OSD shows numeric feedback for 1.1 seconds. Review
physical scrolling on the notebook.

The [menu focus pass](docs/project/current-task.md#previous-round--menu-focus-and-applied-selection) is installed. The applied
value uses a check or state marker and the keyboard cursor uses its own outline.

The [panel refinement pass](docs/project/current-task.md#previous-round--monitor-calendar-and-battery-refinements) fixed the Monitors
opening resize, refined the calendar selection and removed the battery
panel's unused vertical space. All three changes are installed.

The [rounded corner pass](docs/project/current-task.md#previous-round--rounded-corner-consistency) is installed. The
shell and Hyprland agree on the selected corner style. The follow-up fixed
the reported opaque bar corners and square radio switches. All four live
bar corners were checked after the reload.

The [menu motion and animation preference pass](docs/project/current-task.md#previous-round--menu-motion-and-global-animation-preference)
is installed and passed isolated shell and compositor checks. The owner
rejected the accent trail, which was removed, and selected fast, simple motion.
The compositor's layer fades are shorter; tray menus also scale briefly and
wait a bounded time for app options before appearing. The owner reported the
result was much better. The installed right-click toggle was confirmed by the
owner. Physical review of the animation switch remains open.
The unmodified scale probe requires a fixed launcher height at scale 2 even
when the logical output is shorter; both the prior and current revisions fail
that assertion. Review the test contract in a separate bounded round.

The [ThinkPad audit](docs/audits/2026-12-16-thinkpad-migration-audit.md)
identified missing desktop integrations and incomplete inventory coverage.
The [repairs](docs/audits/2026-12-16-thinkpad-migration-repairs.md)
verified Nautilus, Spotifast, Omaview and Omasnap in private Wayland.
Confirm the physical shortcuts, media controls, playback and recording on
the notebook. Both Flatpak export paths reached the bar after login.
Check discovery with a real exported application when one is installed.

The [disposable Arch pilot](docs/audits/2026-12-15-disposable-login-and-luks.md)
verified greetd with a protected default Login collection, LUKS2 cold boots
with independent credentials, and recovery on a virtual copy. The [ThinkPad preflight](docs/audits/2026-12-16-thinkpad-security-readiness.md)
was followed by an approved GNOME Keyring deployment with optional
greetd PAM hooks. The first physical login confirmed automatic unlock
of the default Login collection. A synthetic item across physical
sessions remains a separate check. Signed boot, independent
rescue and restore tests and physical storage migration remain open.

The owner selected IBM Plex Mono for the shell design. The first
[redesign pass](docs/visual/straight-bar/redesign-sequence.md) covers the
launcher, bar and Wi-Fi in the preview and on the notebook. The owner verified
the launcher and household Wi-Fi. The [central and session menus](docs/visual/straight-bar/central-menu.md)
are reference surfaces in the visual laboratory, alongside
[Bluetooth](docs/visual/straight-bar/wireless/README.md#bluetooth-refinement)
and [volume](docs/visual/straight-bar/volume/README.md). The Bluetooth
fixture verifies prompt ownership and focus after consent or code entry.
The volume fixture verifies independent application mute and focus through
playback stream updates.
[Notifications](docs/visual/straight-bar/notifications/README.md) and
[calendar](docs/visual/straight-bar/calendar/README.md) complete the system
controls pass in the visual laboratory. Month navigation keeps the chosen
day through shorter months. The larger-window pass now has
[monitors](docs/visual/straight-bar/monitors/README.md) and
[resources](docs/visual/straight-bar/resources/README.md) references.
The [clipboard](docs/visual/straight-bar/clipboard/README.md) and
[emoji](docs/visual/straight-bar/emoji/README.md) pickers carry the same search
patterns. The standalone clipboard exercises the clear confirmation with
sample data. The [appearance pickers](docs/visual/straight-bar/themes/theme-system.md)
now use those patterns for applied and browsed items. The
[package windows](docs/visual/straight-bar/installer-menu/README.md#installer-refinement)
use a separate transaction review with stable marks. The
[shortcut inventory](docs/visual/straight-bar/shortcuts/README.md) and
[agent panel](docs/visual/straight-bar/agent/README.md) have compact references.
[Capture and recording](docs/visual/straight-bar/capture.md#capture-and-recording-refinement)
have an inert preview and controller state views. The
[power window](docs/visual/straight-bar/power/README.md#power-panel-refinement)
and [level OSD](docs/visual/straight-bar/osd/README.md#level-feedback-refinement)
keep status and errors readable. The
[status tray](docs/visual/straight-bar/status-icons.md#status-tray-refinement)
has keyboard controls, stable item identity and inert examples. The
[status hints](docs/visual/straight-bar/status-icons.md#hover-hints) now
have isolated native pointer and fractional-scale checks. The
[cross-shell review](docs/visual/straight-bar/redesign-review.md) records
the curated fixture tests and the physical acceptance queue. The current
matrix checks 552 surface configurations across sharp and rounded frames. Its reviewed
runtime at `e31883a` is installed and passed live reload and panel checks.
The
[rounded control preview](docs/visual/straight-bar/visual-coherence.md#rounded-control-preview)
now covers the launcher, shared controls and level feedback. The
[selected-row contrast review](docs/visual/straight-bar/contrast-review.md)
records the curated palette findings and the corrected caption roles. The
[workspace strip](docs/visual/straight-bar/workspaces.md) preserves the active
workspace when the bar narrows around activity indicators. The
[transient notification banner](docs/visual/straight-bar/notifications/README.md#transient-banner-refinement)
identifies urgency and progress in the preview, and clearing notification
history has an explicit confirmation. The
[theme authoring workflow](docs/design/themes.md) is available for new design
candidates. Its compact capture now covers the portal, hidden-network form
and eduroam guidance at 320 by 220.

The [Wi-Fi window redesign](docs/visual/straight-bar/wireless/README.md#redesigned-wi-fi-window)
is available for visual review with simulated guest sign-in, hidden-network
entry with security and passphrase checks, and institutional onboarding
guidance for eduroam and other 802.1X networks. The guest action and
its hover contrast are verified at compact height. Physical portal and
institutional profile acceptance remain open.

The [Wi-Fi study](docs/audits/2026-12-14-wifi-study.md) records the notebook
baseline and the event-driven portal observer included in the redesign
rollout. Validate guest sign-in and institutional association on real
networks. Measure LAN throughput and loaded latency before considering
network tuning.

The [wallpaper gallery and playback refinements](docs/project/current-task.md)
are installed. The gallery shows cached video posters and confirms actual
presentation before saving. Private Wayland covered failed media, rapid
requests, theme switching, process restart and independent playback on
two outputs. The existing [output retirement check](docs/visual/straight-bar/monitors/README.md#output-retirement)
covers panel teardown and the surviving bar.

Two-finger tap and the bar's right-click actions are deployed.
The [active round](docs/project/current-task.md) records live Hyprland
configuration checks, isolated radio and playback verification, and
pending physical review.

The [package installer](docs/visual/straight-bar/installer-menu/README.md)
connects official Arch, locally indexed AUR and user Flatpak catalogs to
GUI-reviewed installation in a floating terminal with a colored one-key
exit cue. The owner verified official and AUR installation. Flatpak's
native dependency resolution and installation were tested in a private
user store. The localized catalog failure was fixed and the Portuguese
live search reached the VLC review. Physical review of Flatpak installation,
paging and layout remains open. Removal, upgrades and recovery orchestration
remain future work.

The [folder-color round](docs/project/current-task.md) connects the six theme
accents to Colloid folder-only variants while inheriting all other icons from
Colloid. Physical acceptance remains open.

The [light-theme readability round](docs/project/current-task.md) corrects
bar and Neovim text contrast across the six paired themes. Physical and
broader plugin-surface acceptance remain open.

The [menu review](docs/project/current-task.md) aligns the central and session
menus and adds consistent horizontal keyboard navigation. Physical appearance
and keyboard acceptance remain open.

The [session menu](docs/project/current-task.md) now connects logout, reboot
and poweroff with confirmation and Super+Escape. Physical keyboard and real
power-cycle acceptance remain open.

The capture comparison and export checks that required `magick` pass on the
development notebook. The [installation round](docs/project/current-task.md)
records the official package and capture verification.

The [Omarchy performance study](docs/audits/2026-12-13-omarchy-performance-study.md)
found shorter median panel mapping times under controlled CPU contention
with a heavier graphical group. Tail latency varied. Prototype session and
application ownership in a disposable login, then measure first useful
response under contention.
Memory, renderer and allocator experiments remain separate hypotheses.

The [responsiveness audit](docs/audits/2026-12-13-notebook-responsiveness.md)
measured a shorter time to map applications and panels with the deployed
Balanced AC profile. The local Quickshell rebuild cleared the Qt mismatch.
Physical frame pacing and battery endurance remain separate measurements.

The [desktop motion round](docs/project/current-task.md) covers Hyprland
windows and workspace changes, the bar indicator, and interactive Quickshell
panel handoffs. Physical review guides subsequent work on individual shell
surfaces and feedback.

The owner selected Lula, Oráculo and Veredas as the only visible themes, each with light and dark variants. The [active round](docs/project/current-task.md) tracks this priority.

The [Omarchy-compatible theme round](docs/project/current-task.md) supports the selected directory palettes, previews, looping video, Foot color templates, selected shell roles and Hyprland gradients. Complete compatibility remains open: other application overrides, full template semantics, advanced video transitions, external-lock detection and broader cross-version review. Folder-only variants inherit the Colloid icon theme.

The [Foot settings](docs/project/terminal.md) include a minimal prompt, slightly taller text rows and a disabled system bell. Neutral-white [activity confirmations](docs/visual/straight-bar/status-icons.md#activity-confirmations) indicate stay-awake and MyArch screen recording; the [recording panel](docs/visual/straight-bar/capture.md) offers audio modes and smart area, window-rectangle and display selection. Physical recording and microphone review remains open.

The [clipboard image preview repair](docs/project/current-task.md) is deployed. Physical image, copy, paste and update verification remains open.

The [launcher catalog repair](docs/project/current-task.md) is deployed. Physical terminal and D-Bus application acceptance and real-session end-to-end timing remain open.

The [portable charge control](docs/project/current-task.md) is deployed. Samsung threshold readback passed. Additional adjustable drivers need documented ranges and hardware evidence. Physical profile switching and full-cycle battery acceptance remain open.

Statuses incorporate later updates to the historical audit; resolved means only the documented scope. The quality gate still contains a Stage 32-era V23-02 OPEN statement; the later Stage 35 compact-geometry update supersedes it. Evidence links describe the original observations and any subsequent updates.

| ID | Area and status | Priority | Dependency and next action |
|---|---|---|---|
| [V23-01](docs/visual/island-visual-quality-gate.md) | Notification body overflow: **resolved** | High (historical) | Preserve positive and negative bounds tests. |
| [V23-02](docs/visual/island-compact-geometry.md#stage-35--risk-based-compact-accessibility-validation) | Compact geometry: **resolved within the documented synthetic scope** | P1 historically | Selected offscreen checks passed at scales 1.25, 1.5 and 2. The later Calendar shell overflow at height 360 was [reproduced and corrected](docs/visual/island-compact-geometry.md#calendar-shell-at-height-360). Compositor and physical multi-output coverage remain separate. |
| [V23-03](docs/visual/island-icon-fidelity.md#stage-45--consolidated-icon-audit) | Icon fidelity: **partially resolved; active refinement concluded** | P2 | Acceptance of remaining deviations needs user review; resume only on a concrete priority defect or request. |
| [V23-04](docs/visual/island-control-music-experiment.md#v23-04-synthetic-cover-art) | Music artwork: **resolved for the synthetic cover** | P2 | Keep the private RHI mask controls and the software stand-in. |
| [V23-05](docs/visual/island-dashboard-experiment.md#paired-dashboard-composition) | Dashboard card fidelity: **partially resolved** | P2 | Paired card roles, contribution-grid fades, input and refresh positioning, and wide/vertical composition measured. The [wide raster samples](docs/visual/island-dashboard-experiment.md#wide-dashboard-raster-samples) quantify remaining differences. [Compact keyboard checks](docs/visual/island-dashboard-experiment.md#compact-dashboard-keyboard-controls) cover the grid, Updates button and quote. |
| [V23-06](docs/visual/island-transient-experiment.md#synthetic-artwork-replacement-demo) | Transient notification appearance/motion: **partially resolved** | P2 | Matched text, replacement and hover timing, pointer gestures, plus source and synthetic artwork masks validated. The extra app line, fixed artwork size and B-to-A direction are documented differences. |
| [V23-07](docs/visual/island-center-expansion.md#paired-island-host-handoff) | Motion and shadows: **partially resolved** | P2 | Shadows, pills, OSD capsule, logo, Music bars, track hover and title replacement, Usage ring, history empty and clear-all transitions, Clipboard removal, Dashboard quote replacement and host routing sampled. Wallpaper Loader recovery and compact input focus handoff have bounded evidence. Broader motion and physical runtime evidence remain separate. |
| [V23-08](docs/visual/island-visual-quality-gate.md) | Detail capture framing: **resolved** | Low (historical) | Preserve framing and timer-bar controls. |
| [V32-01](docs/visual/island-wallpaper-experiment.md#private-wayland-validation) | Wallpaper mask/gradient validation: **resolved in private CPU-RHI scope** | P2 | Keep software fallback and retain OpenGL/Vulkan controls. Physical GPU and production integration are outside this result. |
| [V32-02](docs/visual/island-capture-reproducibility.md) | Capture reproducibility: **partially resolved; investigation suspended** | P2 | Use A/B/C evidence policy; do not restart automatically. |
| [V32-03](docs/visual/island-tray-menu-experiment.md#v32-03-keyboard-navigation) | Tray keyboard navigation: **resolved in the synthetic preview** | P2 | Preserve the Qt key-event coverage. Compositor focus remains part of V32-04. |
| [V32-04](docs/visual/island-visual-v1-audit.md) | Runtime host, layer-shell and multi-output: **partially validated in isolation** | P2 | The [straight bar](docs/audits/2026-12-04-straight-bar-wayland-host.md#two-virtual-outputs-and-fullscreen) passed reservation, focus, fullscreen and removal checks with two virtual outputs at scales 1 and 2. The [launcher IPC](docs/audits/2026-12-04-straight-bar-wayland-host.md#launcher-command-across-output-replacement) passed repeat output replacement checks. The [panel IPC](docs/audits/2026-12-04-straight-bar-wayland-host.md#keyboard-entry-for-status-panels) passed keyboard entry and focus recovery checks. Island host integration and physical outputs remain separate. |
| [V32-05](docs/visual/island-system-usage-experiment.md#v32-05-selector-surfaces-and-popup-bounds) | System Usage selectors and icons: **resolved for the synthetic contract** | P2 | Keep popup bounds and lifecycle controls. Source SVG parity and whole-widget raster remain separate evidence. |
| V35-01 | Historical Island compact focus test **passing on the ThinkPad** | P2 | `test_notification_child_focus_on_resize` previously failed on the isolated `55c65fa` baseline. All six notification regressions passed after [restoring fonts](docs/audits/2026-12-16-thinkpad-migration-repairs.md#verification-and-recovery). The specific font dependency remains unisolated. |
| [V32-06](docs/visual/island-visual-v1-audit.md) | Palette and typography: **partially resolved** | P3 | Paired transient and history notification, Dashboard (including the profile and contribution headers), System Usage, tray, Launcher search and results, Clipboard rows, Wallpaper cards and search, Calendar, OSD and Music progress, metadata, badges and [transport states](docs/visual/island-control-music-experiment.md#paired-music-transport-appearance) sampled. The measured Music differences are ready for owner review. |

## Proposed sequence

1. V23-05 — remaining Dashboard visuals and matched comparisons.
2. V23-06 — review the recorded synthetic differences before visual acceptance.
3. V23-07 — remaining component motion and effect evidence.
4. V32-06 — palette and typography.

Codex uses this provisional order, current evidence and the owner's authorized scope to select the next task. The GUI effect scope passed through a separate private Wayland route after the Stage 46 offscreen block. V32-02 is suspended. Broader V32-04 integration requires a separate decision. Island Visual v1 has not passed its [quality gate](docs/visual/island-visual-quality-gate.md#current-island-visual-v1-gate).
