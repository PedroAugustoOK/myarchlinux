# ThinkPad T14 Gen 5 AMD graphical login

The [console trial](2026-12-16-thinkpad-first-boot.md) ended at `cceaee8`.
After the owner rebooted, the default target was graphical but no display
manager existed. The checkout launcher remained available. This deployment
uses the installed login stack and leaves tty1 available.

## Installed session and login

- A full pacman sync and upgrade installed greetd 0.10.3-2, Cage 0.3.1-1
  and dependencies. The installed greetd unit conflicts with getty on tty1.
  The full local unit in `/etc/systemd/system/greetd.service` replaces tty1
  with tty3 in both After and Conflicts. Its ExecStart is
  `/usr/bin/greetd -c /etc/greetd/myarch.toml`. Compare this override with
  `/usr/lib/systemd/system/greetd.service` on package updates. The packaged
  config and PAM service are unchanged.
- The local TOML adapts the [example](../../experiments/visual/greeter/greetd.toml.example)
  with vt 3, switch true, the local account preset and br/abnt2 in
  XKB_DEFAULT_LAYOUT and XKB_DEFAULT_MODEL. The greeter runs as the
  separate greeter account. No initial session or automatic authentication
  is configured. The [launch handler](../../experiments/visual/greeter/shell.qml#L164)
  requests start-hyprland with the sibling hyprland.lua after authentication.
- The system tree at `/usr/local/share/myarchlinux` uses a Git archive
  of `cceaee8` with the paths, exclusions and three executable script
  adjustments in the [comparison tool](../../tools/stage-reviewed-session.sh).
  The archive uses that single revision, without historical patch application.
  All 199 files including LICENSE matched the staged hashes. The path
  contains root-owned directories and regular files with no group or
  other write bits. Edit the checkout for development. Deploy reviewed
  updates separately. Do not point the greeter at the checkout.
- The dedicated palette directory `/var/lib/myarchlinux/greeter` has
  mode 2750, owner the local user and group greeter. The initial theme.json
  contains only the seven validated palette colors and version with mode
  0640. The greeter read check passed. The per-user theme-integrations.json
  opts in to publishing future palettes. No personal settings were copied
  from the Samsung.
- User configuration includes the Brazilian Hyprland layout, automatic
  output rule, [Foot includes](../project/terminal.md), Fontconfig aliases
  and the [minimal Neovim profile](../project/neovim.md#thinkpad-console-migration).
  The project desktop entry and default-apps.json select Neovim. Foot
  configuration and desktop entry validation passed. The terminal and
  editor shortcuts are Super+Enter and Super+Shift+N. Use Super+Space for
  the launcher. This round did not restore the old application catalog.

## Compatibility and verification

Quickshell 0.3.2-1 reported a Qt 6.12.0 build on a 6.12.1 runtime.
The [earlier build record](2026-12-13-notebook-responsiveness.md#quickshell-and-qt)
identifies the Arch recipe. Using the same revision
`341378af3c7a59abd642842b61a2831f89220ae9`, makepkg verified the upstream
archive checksum and built the LGPL-3.0-only package with only pkgrel
changed to 1.1. Arch cmake, ninja, cli11, qt6-shadertools and vulkan-headers
remain installed for development. The package path list matched the original.
The staged binary passed two private Cage protocol tests before pacman
installed it. The installed binary reports Qt 6.12.1 at build and runtime.
Check `quickshell --version --verbose` after Qt upgrades.

The installed Hyprland config passed `--verify-config`. The first nested
attempt hit an IPC path length limit and Cage's xdg_wm_base version 5
limit for a version 6 request. A short runtime path and temporary Labwc
0.20.3-2 parent resolved this. Labwc and libsfdo were extracted from
signature and checksum verified Arch packages. The parent socket was
wayland-0. In the private nested session the installed tree mapped Foot,
wallpaper and bar, reported no Hyprland config errors, passed the live
preflight and applied Oráculo dark. The private bus deliberately lacked
system devices and a PipeWire connection. Cage as the actual greeter
compositor does not need to host a nested Hyprland.

The Hyprland portal preference lists GTK as a fallback. Installing
xdg-desktop-portal-gtk made both implementations available. The private
portal exposed FileChooser, Settings, ScreenCast and Screenshot. Qt still
warned about an already associated application ID. No portal transaction
or live screen sharing was verified.

The greeter view ran five Qt cases offscreen. The following focused
suite exercises the login protocol in headless Cage and the private
preview, editor, hardware fixtures and deployment tests.

```sh
MYARCH_TEST_CAGE=/usr/bin/cage PYTHONPATH=tests python -B -m unittest \
  test_greeter test_portability test_notebook_power test_system_metrics \
  test_straight_bar_backlight test_hyprland_modules test_hyprland_bindings_deploy \
  test_hyprland_default_apps test_straight_bar_theme test_clipboard_history \
  test_capture_action test_typography test_neovim_theme test_straight_bar_preview -v
```

Systemd unit verification passed. Starting greetd activated tty3 with
Cage and Quickshell under the greeter account. tty1 stayed active and
the service reported zero restarts. Enabling greetd linked display-manager
to the local unit. The graphical target dependency list includes both
greetd and getty@tty1. All portability inventory groups were clear. The
agent did not submit a password to the greeter or reboot the machine.

The final run passed 65 unittest cases without skips, including both
Cage protocol fixtures, the new private Neovim QML test and the two
straight-bar Qt suites (104 and 26 Qt cases). Package file checks
reported no missing files for Quickshell, greetd or Cage.

## Live login result

After activation, logind showed a transition from greeter to an active
Wayland user session on tty3 through greetd. Hyprland reported no config
errors, the Brazilian layout, eDP-1 at 1920×1200 and scale 1.5, plus the
bar and wallpaper layers. The installed live check passed. Quickshell
reported Oráculo dark with the greeter palette applied and no theme error.
The palette retained group greeter and mode 0640. Folder icons were
unavailable. PipeWire and WirePlumber were active. No Qt version warning
was observed in the new shell.

The user portal process predated the desktop and lacked the file and
capture interfaces. The user manager already had the Wayland socket and
Hyprland environment. A single `systemctl --user restart xdg-desktop-portal.service`
activated both backends. The four interfaces above were present on the
real user bus and a Settings ReadOne call for the color scheme returned
dark. A successful settings call does not verify file selection or
screen sharing. No permanent restart hook was added. Verify the first
fresh boot directly into greetd, then check portal availability again.
The original console stayed logged in for this work. End that session
when finished if leaving the machine unattended.

## Post-reboot verification

The owner confirmed that the login screen appeared after reboot.
At `7fa0351`, loginctl showed an active Wayland session through greetd
on tty3. The enabled display manager reported zero restarts. The tty1
getty remained active. Hyprland reported no configuration errors, both
MyArch layers were present and the installed live preflight passed.

The current boot journal showed one portal start and no stop. Both GTK
and Hyprland backends were already active before inspection. FileChooser,
Settings, Screenshot and ScreenCast were present and Settings ReadOne
returned dark. No service restart was needed. PipeWire and WirePlumber
were active. Physical audio, input and screen sharing remain untested.

## Recovery

Return to tty1 with Ctrl+Alt+F1. Check `loginctl list-sessions` and save
work before stopping the display manager. Stopping it can terminate a
graphical session. If only the greeter is running and failing, use
`sudo systemctl disable --now greetd.service` from tty1 and run `~/m`
as the regular user. The original graphical target already allowed console
login in the absence of a display manager. Leave the vendor tty1 service
disabled while using the console fallback.

The original vendor files and the deployed file hashes are in the private
root directory `/var/backups-myarch-login.DiJ3Mn5V`. After disabling the
service, compare and move the local unit and myarch.toml aside if retiring
the deployment, then run `sudo systemctl daemon-reload`. Keep the vendor
files intact. The previous Arch Quickshell package was retained in the
pacman cache at deployment. It has the Qt mismatch described above.
Prefer a compatible build before re-enabling the greeter.

The original Foot file and its replacement are in
`~/.local/state/myarchlinux/backups/thinkpad-login-D6Wc9ten/`. Preserve
subsequent edits before restoring it. The Hyprland input override,
font aliases, two Foot includes, Neovim profile, editor desktop entry,
default-apps.json and theme-integrations.json were new. Move aside only
confirmed deployment files if reverting, after removing their consumers.
Retain later settings and all local commits. No network, disk, firmware,
keyring or bootloader change was made.
