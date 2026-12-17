# ThinkPad migration repairs

Follow-up to the [read-only audit](2026-12-16-thinkpad-migration-audit.md)
at `b3e7da0`. The local plans are `c08beb0` and `d0c5926`. The installed
visual runtime remains unchanged. This round repaired the host, documented
its local choices and expanded the [handoff inventory](../../tools/check-portability.py)
in `bb7c49b`. No change to boot, greetd, running services, DNS or the
project shell design. The owner kept remote publication on hold.

## Desktop and application roles

The [bindings](../../experiments/visual/hyprland/defaults/bindings.lua#L23)
call the [role resolver](../../experiments/visual/hyprland/launch_default.py#L42).
Reproduced a successful D-Bus activation of Nautilus 51.2 without a mapped
window after 12 seconds in private Hyprland. An explicit new-window request
mapped one. The precise reason for the activation discrepancy is unknown.

- Kept `org.gnome.Nautilus.desktop` for directories. Set the local `files`
  override in `~/.config/myarchlinux/default-apps.json` to
  `myarch-nautilus.desktop`. This hidden user application entry runs
  `/usr/bin/nautilus --new-window %U`. Two sequential role calls mapped
  two distinct windows. No global desktop file edit.
- Set `music` to `spotifast.desktop`. The owner chose Spotifast from the
  AUR. Used the [binary recipe](https://aur.archlinux.org/packages/spotifast-bin)
  at `b43b8f8111ce7d8fb0a07cb4cf68e98a2d7ff0c1`, version 0.18.0-1
  (MIT). Reviewed the recipe and message-only install hook. The x86_64
  release passed its recipe SHA-256 check. A private launch mapped the
  Spotifast window. Spotify URI handling resolved to Spotifast. Local
  audio defaults were left alone. The installed README's “Start listening”
  section describes owner registration, browser consent and separate
  playback authorization. No account was used.
- Restored playerctl. Retained the terminal launcher, Helium browser and
  MyArch Neovim editor roles. Confirmed the installed resolver's five
  selections. Both Codex helpers still match the checkout. Yay's saved
  combined upgrade and diff menu options were effective.
- Enabled signed Flathub in the user's Flatpak installation. The initial
  catalog returned 3,574 entries. The installed helper resolved a review
  plan for VLC without installing it. The running graphical environment
  had no XDG_DATA_DIRS. Added a personal `~/.config/hypr/envs.lua` to
  include user and system Flatpak export directories ahead of the normal
  data directories, preserving existing entries. A private login found
  a synthetic exported application through the installed catalog.
  The running bar inherits the new paths on the next graphical login.

## Capture and images

Reviewed the [Omarchy recipes](https://github.com/omacom/omarchy-pkgs/tree/17ae683e93d98c4bdf34085b517625fcc7f0ff13)
and verified both source archives against their recorded SHA-256 values.
Used unprivileged local builds and inspected package contents before
pacman installation. No upstream installer or additional pacman repository.

- Omasnap 1.27.0-3 retained MIT, OFL and Lucide ISC notices. Both its
  tests and lint passed. In isolated Hyprland over headless Labwc, the
  installed screenshot wrapper saved a 1280 × 720 PNG and advertised
  image/png on the private clipboard. A virtual pointer selected a hex
  value with Hyprpicker. Tesseract recognized “Configuração Arch Linux”
  from a text fixture with por+eng. No user screen or clipboard involved.
- GPU Screen Recorder initially reported a Vulkan instance failure.
  The Vulkan loader was present without a Radeon ICD. Installing
  vulkan-radeon matching Mesa 26.3.2 cleared the error. The information
  query listed AMD, Wayland and Vulkan encoding. No live recording.
- Omaview 0.1.2-1 (MIT) used CMake and Ninja directly, omitted the
  upstream install hook and limited desktop MIME declarations to 18
  image types. All 21 user choices, including the ICO, PGM and compressed
  SVG variants, resolved through GIO. A test PNG opened in a mapped
  Omaview window. PDF and HTTPS still resolved to Helium.
- All three viewer suites passed with LANG=en_US.UTF-8. With pt_BR.UTF-8
  the exposure assertion expected f/2.8 and received f/2,8. An earlier
  C.UTF-8 run failed subtitle ordering and one UI timing check. The
  ordering check and UI suite passed on the Portuguese run. Kept the
  system locale and upstream tests unchanged. Video behavior remains
  outside the image role verification.

## Appearance and development

- Restored the two [local-only artwork sets](../visual/straight-bar/themes/paired-owner-themes.md)
  at their recorded revisions, with preview, three backgrounds and source
  notices each. All six theme entries have a preview and first background.
  Assembled the user-local [Colloid](https://github.com/vinceliuice/Colloid-icon-theme/tree/ceac6608ecd0e40025cbc2ebbd32bf0e0f4ebc6a)
  base with its GPLv3 notice and icon cache. Added the project's Nautilus
  Python extension, Foot Bash prompt, Fastfetch configuration and wrapper.
  The prompt function loaded in interactive Foot-style Bash and a piped
  Fastfetch run succeeded.
- Enabled the [managed browser color](../visual/straight-bar/themes/browser-integration.md#myarch-integration).
  The root-owned writer and mode 0440 sudoers grant constrain passwordless
  use to that writer and one lowercase six-digit RGB value for the desktop
  user. The policy applies machine-wide to Chromium profiles honoring it
  and takes precedence over manual color selection. Sudoers validation
  passed. Reapplying Oráculo dark reported all nine adapters applied.
  Actual browser rendering remains a visual check.
- Restored the [full editor](../project/neovim.md), correcting plugin
  revision drift after bootstrap and relocating 30 query symlinks away
  from staging. Verified 42 installed revisions against the lockfile,
  28 parsers, Neo-tree, Python DAP registration, the MyArch palette and
  initialized qmlls, Pyright and Ruff clients in the final profile.
- Restored [Quickshell MCP](../project/arch-reinstall.md#restore-the-quickshell-mcp)
  2.17.0 in its private environment. Dependency checks passed. A fresh
  project-profile Codex probe connected with exactly nine allowed tools,
  retrieved PanelWindow documentation and validated synthetic QML.
  Static diagnostics on adapted samples still need human interpretation.
  Set repository-local author identity and confirmed ordinary commits.

## Verification and recovery

The expanded inventory reported zero missing names in 15 groups.
The private unittest run passed 185 of 188 cases with three skips for
external Minflair fixtures. After installing Noto and DejaVu, the six
previously failing Island checks passed without QML edits. The four Qt
suite totals were 35, 153, 104 and 26 passes. The private run used a Git
export, isolated HOME and XDG directories, unavailable host bus addresses,
memory GSettings and Cage. Private graphical launches used a separate
D-Bus session and Wayland sockets. No failed system or user units,
Hyprland config errors or pacman database errors were observed. The
installed live preflight passed. Quickshell owned notifications.

Before changes, saved private originals under
`~/.local/state/myarchlinux/backups/restore-*/`. Match the directory with
`packages.before`, `packages.added`, `nvim-minimal` and `local-packages`.
The latter holds the three reviewed local recipes and package archives.
The 143 added package names include build tools and dependencies. File
presence checks passed for this set. Review consumers before considering
any package removal. Keep the graphical login and tty1 fallback available.

1. Preserve subsequent edits. Compare the saved Bash and MyArch files
   against the current user files and restore only affected settings.
   Undo new MIME associations and the hidden Nautilus entry selectively.
   Remove only this round's Flatpak export override if no longer needed.
2. With Neovim closed, move the full profile and data aside before
   restoring the saved minimal profile and original data. Archive any
   new plugin state separately. Review user artwork, icons and the saved
   icon selection before changing theme assets.
3. Follow [managed color removal](../visual/straight-bar/themes/browser-integration.md#disable-managed-color)
   before retiring the matching sudoers drop-in and writer. Validate
   sudoers again. Preserve any unrelated policies or grants.
4. Review installed Flatpak apps before changing the user remote. Keep
   Git credentials, Codex accounts and local commits intact.

Physical acceptance still covers actual shortcuts, TrackPoint, touchpad,
audio, microphone, capture and recording, brightness, lock and suspend.
The existing DNS difference, Bluetooth power-down messages and portal
warning remain observations without a reproduced functional failure.
