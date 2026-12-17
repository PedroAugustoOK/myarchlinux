# ThinkPad T14 Gen 5 AMD — clean Arch inventory

Inspected the normal account on December 16 at `b8840d2` plus the local
plan `8841c96`. The owner reported a clean install. The Arch release file,
DMI family, CPU vendor and kernel devices are consistent with that report.
This check did not inspect disk contents or establish installation history.

## Observations before desktop setup

- `loginctl`, the active VT and getty showed a local tty1 session. The agent
  had no controlling terminal. Verify a second console login and recovery
  medium physically before relying on a graphical session. OpenSSH is
  installed, sshd inactive and disabled. No SSH fallback was tested.
- NetworkManager and wpa_supplicant were active. NetworkManager reported
  connected Wi-Fi. Host resolution and GitHub HTTPS reads worked.
  systemd-resolved was inactive and disabled and /etc/resolv.conf a regular
  file. Keep working DNS through setup. Review the
  [selected resolver](../decisions/0004-system-baseline.md) separately.
- `python -B tools/check-portability.py`, `pacman -Q` and `lspci -nnk`
  showed no gaps in the base, AMD microcode or AMD graphics groups.
  Arch linux 7.3.8.arch1-1, AMD firmware and microcode packages 20261124-1
  and Mesa 1:26.3.2-1 were installed. HawkPoint1 had amdgpu bound and
  one render node accessible. Vulkan Radeon was absent and optional.
  This does not verify loaded microcode or accelerated rendering.
- eDP-1 was connected with 1920×1200 first in its mode list. A raw
  backlight, keyboard backlight, ELAN touchpad and TrackPoint were visible.
  The console configuration specifies br-abnt. The [Hyprland default](../../experiments/visual/hyprland/defaults/input.lua)
  uses US. Verify the actual keyboard before choosing a personal layout.
- Qualcomm FastConnect 7800 used ath12k_wifi7_pci. One Bluetooth controller
  was visible and bluetooth.service active. ALSA listed three cards.
  The two HDA functions used snd_hda_intel and the AMD coprocessor used
  snd_pci_ps. PipeWire and Pulse compatibility sockets were active.
  The PipeWire, pipewire-pulse and WirePlumber user services were inactive
  at inspection. Playback, recording and Bluetooth pairing remain untested.
- thinkpad_acpi was present. The single battery exposed start and end
  thresholds reading 0 and 100. No threshold was written. Keep the
  Samsung helper and policy off this machine. TuneD was active, tuned-ppd
  installed but inactive and disabled, and UPower absent. Verify actual
  profile availability separately before changing providers.
- No existing Hyprland or MyArch directory was found at the default user
  config locations or MyArch system share. The inventory found no monitor
  or input override, MyArch power state or greetd config. Python imports of
  GioUnix 2.0 and dbus succeeded.

## Recovery and tests

The full clone matched origin/main at `b8840d2` before local work.
`bash tools/stage-reviewed-session.sh` produced 156 bar, 22 Hyprland,
17 wallpaper and two greeter files plus LICENSE in a private temporary
directory. Counts match the [source audit](2026-12-16-notebook-portability.md).
Only that earlier audit compared bytes and modes with the old installation.
Keep the clone with unpublished work. The temporary comparison tree can be
discarded after review and is never a login target.

From the repository root, these commands ran 30 passing tests and four
skips. Both greeter tests lacked Quickshell and both preview tests lacked
qmltestrunner. The Hyprland tests used fixtures and temporary files.

```sh
PYTHONPATH=tests python -B -m unittest test_portability test_greeter \
  test_notebook_power test_system_metrics test_straight_bar_backlight -v
PYTHONPATH=tests python -B -m unittest test_hyprland_modules \
  test_hyprland_bindings_deploy test_hyprland_default_apps -v
python -B -m unittest discover -s tests -p test_straight_bar_preview.py -v
```

## Original first graphical trial proposal

The [live result](#live-trial) below supersedes this initial package list and manual startup procedure.

Run from a local console with a working recovery login. Review the full
upgrade and package transaction before confirming. The local sync databases
resolved the following targets with `pacman -Sp --needed` to 154 packages
(about 214 MiB of archives), including Hyprland 0.57.2-5, Quickshell 0.3.2-1
and Qt 6.12.1. A refresh may change that result. Review pacman output for
kernel updates and required reboot before testing. Keep the console login.
This is a proposed system change requiring local sudo authentication.

```sh
sudo pacman -Syu --needed hyprland quickshell foot xdg-terminal-exec \
  qt6-declarative qt6-wayland qt6-multimedia qt6-multimedia-ffmpeg \
  ttf-ibm-plex ttf-nerd-fonts-symbols-mono noto-fonts-emoji \
  upower brightnessctl swayidle swaylock
```

1. Repeat the inventory and tests above. Check Quickshell startup for Qt
   build warnings, given the [previous mismatch](2026-12-13-notebook-responsiveness.md).
   Defer capture and clipboard extras, greetd, keyring and boot changes.
2. From another local VT, use the checkout and temporary configuration below
   for a compositor trial. This uses the [startup override](../project/hyprland/autostart.md)
   to keep the bar manual. Use the br line only for a Brazilian layout.
   Leave the default automatic monitor rule. Keep tty1 available.

   ```sh
   (
     set -eu
     trial=$(mktemp -d)
     mkdir "$trial/hypr"
     printf '%s\n' 'MyArch.bar_start:remove()' > "$trial/hypr/autostart.lua"
     printf '%s\n' 'hl.config({ input = { kb_layout = "br" } })' > "$trial/hypr/input.lua"
     XDG_CONFIG_HOME="$trial" start-hyprland -- -c "$PWD/experiments/visual/hyprland/hyprland.lua"
   )
   ```

3. Super+Enter should open Foot. Check `hyprctl configerrors`, monitor
   scale, punctuation, trackpad and TrackPoint. From the repository root
   run `python -B experiments/visual/straight-bar/run_live.py --check`.
   Review the [foreground pilot](../visual/straight-bar/runtime-pilots.md#start-the-local-runtime-pilot)
   before starting the bar. Temporary configuration does not isolate the
   real session bus, clipboard, device controls or saved user state.
4. Stop a foreground bar with Ctrl+C. Exit Hyprland with Super+Shift+Escape
   or switch back to tty1 with Ctrl+Alt+F1 for diagnosis. This ends no
   package transaction and does not undo upgrades. Review pacman's log and
   dependent packages before considering any package rollback. Do not run
   the old deployment scripts or change login services to recover a trial.

## Live trial

The owner subsequently delegated execution from the TTY. Local plan
`1464e43` extended the inventory to the transaction and graphical session.
The requested full upgrade installed the 154 packages listed by the dry
run, without a kernel update or a removal. The official Quickshell
0.3.2-1 reports a build against Qt 6.12.0 and a runtime of 6.12.1.
The version warning persists. Successful startup does not rule out crashes.

The [console launcher](../../tools/try-thinkpad.sh) verifies a private Lua
entry point, loads the checkout's session with its normal bar startup,
overrides only the trial keyboard layout and opens Foot directly. This
replaces the proposed manual bar start to minimize console typing. A
local `~/m` symlink points at the script. With Hyprland stopped, use
`~/m` from a logged-in local console, or run `tools/try-thinkpad.sh`
from the checkout. No graphical login or automatic boot hook was added.
The checkout remains a runtime dependency. Review changes before relaunch.

Hyprland reported no configuration errors, eDP-1 at 1920×1200 and scale
1.5, Brazilian keyboard mappings, touchpad, TrackPoint, 86 bindings and
a mapped Foot window. The wallpaper and straight-bar layers were present.
The terminal resolver selected foot.desktop. These are compositor and
process checks. Verify physical input, audio, scaling and application
activation with the owner. The first launch exposed integration gaps.

- Desktop appearance failed while the interface schema was absent.
  [apply_theme.py](../../experiments/visual/straight-bar/apply_theme.py)
  reads the color scheme even without Colloid. The portal was unavailable
  and the text and PNG watchers could not start wl-paste.
- After plan `b974899`, installed `gsettings-desktop-schemas`,
  `xdg-desktop-portal-hyprland`, `wl-clipboard`, `libnotify`, `grim`,
  `slurp` and `imagemagick` with dependencies (15 packages). dconf was
  already installed. Stopped only this bar, passed `run_live.py --check`
  and started the bar again via Hyprland. Oráculo dark applied with an
  empty error field. Foot configuration validation passed. Colloid was
  unavailable. Adapter output files do not establish that their consumers
  are installed. Both portals were active and the ScreenCast interface
  was listed. Qt now warns that the connection already has an application
  ID. Portal transactions remain untested.
- Two wl-paste processes ran, but both isolated history tests failed.
  [clipboard_history.py](../../experiments/visual/straight-bar/clipboard_history.py)
  calls cliphist for storage. Installing `cliphist` brought the total to
  170 packages. The inventory now tracks this dependency, schemas, dconf
  and the Hyprland portal. Only the optional login group remained missing.
  No private clipboard content was used for testing.

### Recovery after launch

Save work before Super+Shift+Escape. This exits Hyprland and returns
to the console session. Ctrl+Alt+F2 offers a separate console if needed.
The temporary Lua file and logs live under XDG_RUNTIME_DIR. Remove only
the local shortcut after checking its target if the trial is retired.
The normal shell writes user state, including clipboard and notification
history, power state and theme files. The initial Foot configuration
was absent and the desktop color scheme was default. To undo appearance
changes after exiting, preserve newer edits, review the generated Foot
include, MyArch configuration and Nautilus cache, and reset only the
changed color scheme with `gsettings reset org.gnome.desktop.interface color-scheme`
if still appropriate. Keep private state out of Git. No firmware thresholds,
login services or boot policy were changed by the setup commands.
