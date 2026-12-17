# ThinkPad migration audit

Read-only review of the ThinkPad at `7c7be2c`, after the graphical login
and yay rounds. No package installation, live capture, device operation,
service restart, profile switch or system configuration change. The
[portability inventory](../../tools/check-portability.py#L9) reported no
missing packages in its selected groups. Those groups omit several live
consumers. The findings below apply to this installation.

## Reproduced gaps

| Action | Evidence | Proposed follow-up |
| --- | --- | --- |
| Super+Shift+F | The registered [binding](../../experiments/visual/hyprland/defaults/bindings.lua#L25) calls the files role. The installed [resolver](../../experiments/visual/hyprland/launch_default.py#L42) raised a missing-default error. No inode/directory handler or Nautilus executable was found. | Restore the previous Nautilus role and verify that the binding opens a window. |
| Print and capture menu image action | The installed [wrapper](../../experiments/visual/straight-bar/screenshot.sh#L4) exited 127 in an isolated home. Neither the compositor nor the shell PATH resolved omasnap. | Review the [previous build and license record](../visual/straight-bar/capture.md#dependencies-and-sources) separately. No Omasnap entry appeared in the local sync databases. |
| Quickshell MCP | Codex reported the [project server](../../.codex/config.toml#L2) enabled. Its pinned executable was missing. The configured launch command exited 127. | Restore the [private virtual environment](../project/arch-reinstall.md#restore-the-quickshell-mcp) and verify the tools in a fresh session. The editor's Qt language server is independent. |
| Git author identity | Neither user.name nor user.email was configured. The default git var GIT_AUTHOR_IDENT failed. Recent local commits use invocation-only settings. | Confirm repository-local identity for ordinary commits. The publication hold remains active. HTTPS reads worked. No push test was attempted. |
| Flatpak source | The installed [catalog](../../experiments/visual/straight-bar/flatpak_backend.py#L27) returned its missing-dependency message in a private home. PyGObject was present, Flatpak and its GI namespace were unavailable. | Restore the optional Flatpak route separately. Preserve user scope and review remote setup. |
| Super+Shift+M | The music role and audio/mpeg lookup had no default. | Player selection was already open on the source notebook. Keep it an owner choice. |

## Missing prerequisites and differences

The following commands were absent from both live process search paths.
The matching bindings or menu actions are present. No actual recording,
OCR, media control or color selection was attempted.

- Alt+Print reaches recording controls. [screenrecord.py](../../experiments/visual/straight-bar/screenrecord.py#L174)
  requires gpu-screen-recorder to start the recording.
- [Color and text actions](../../experiments/visual/straight-bar/capture_action.py#L31)
  require hyprpicker and tesseract respectively. The default por and eng
  trained data were also absent. Grim, Slurp and wl-copy were available.
- [Next, play, pause and previous](../../experiments/visual/hyprland/defaults/bindings.lua#L102)
  call playerctl. Volume and microphone control use separate commands.
  The local extra database listed these missing capture and media tools,
  both language packs, Nautilus and Flatpak.

The installed theme catalog parsed all six variants. Oráculo dark and
Veredas dark had neither previews nor a first background. The
[paired theme record](../visual/straight-bar/themes/paired-owner-themes.md)
documents local-only artwork. Do not redistribute those files. Oráculo
dark was applied without an error, including the login palette. Folder
icons reported unavailable. The Colloid base was absent from the checked
icon locations. Helium resolved for HTTP and HTTPS but the optional theme
integration was off and its policy writer absent. Helium handled PNG and
JPEG. No AVIF default or Omaview executable was found. Fastfetch was
absent. A Foot-style interactive Bash probe did not find the project's
prompt function. These differences do not prevent graphical login.

## Verified paths and limits

- All 199 installed visual runtime files matched the Git export byte for
  byte. The three extra execute bits matched the [deployment record](2026-12-16-thinkpad-graphical-login.md).
  System and user managers listed no failed units. The active greetd
  Wayland session showed both layers, 86 bindings, Brazilian keyboard,
  TrackPoint and touchpad. No Hyprland config errors appeared. The live
  preflight passed. Physical keys and gestures remain untested.
- Pacman database checks passed. Detailed checks of yay, greetd, Cage,
  Quickshell and Hyprland reported no altered files. The unprivileged file
  check flagged the AMD microcode image under restricted /boot. A scoped
  privileged `pacman -Qk amd-ucode` found all 17 files. This verifies
  presence only. No filesystem repair is indicated by that first warning.
- Foot and the MyArch Neovim role resolved. The editor tests passed. Both
  Codex helpers matched the checkout and resolved in interactive Bash.
  Only profile names and modes were checked, with no credential reads or
  login validity test.
- The installed package helper returned launchable review plans for
  extra/playerctl and aur/yay without a transaction. The installed yay
  accepted the integration options in print-config mode. These checks
  do not exercise sudo, package builds or transaction execution.
- Wi-Fi was connected and DNS resolved. The resolver differs from the
  [selected baseline](../decisions/0004-system-baseline.md) as previously
  recorded. The controller was powered off while BlueZ was active. Boot
  messages included unsupported multicast RX registration and a Bluetooth
  monitor warning during power down. No pairing or connectivity failure
  was established. PipeWire and WirePlumber were active and wpctl read the
  default sink and source. Brightness and power state were readable.
  Actual playback, microphone, brightness changes, lock and suspend need
  physical checks. The shell log still reported the portal application ID
  warning. Settings, FileChooser, Screenshot and ScreenCast were exposed.

## Test evidence

Ran `python -B -m unittest discover -s tests -v` from a private Git export
with temporary HOME and XDG paths, unavailable private bus addresses,
memory GSettings and MYARCH_TEST_CAGE=/usr/bin/cage. Of 187 unittest cases,
175 passed, 10 skipped and two failed. The skips covered three Minflair
prerequisites, six Fastfetch cases and one Flatpak case. The current bar
Qt suites passed 104 and 26 cases. The two failing wrappers cover the
older Island lab. Each of the six underlying notification checks failed
again in targeted offscreen qmltestrunner runs.

| Suite | Location | Failed behavior |
| --- | --- | --- |
| CompactAccessibility35 | [tst_access.qml](../../tests/compact35/tst_access.qml#L452), lines 452, 989 and 994 | Child focus on resize, long scrolling and expanded removal |
| CompactGeometry | [tst_compact.qml](../../tests/preview/tst_compact.qml#L66) | Clear control access |
| NavigationIconFidelity44 | [tst_navigation_icons.qml](../../tests/preview/tst_navigation_icons.qml#L48) | Remove and expand controls |
| NotificationGeometry | [tst_notification_geometry.qml](../../tests/preview/tst_notification_geometry.qml#L66) | Bounds and text limits |

The [previous audit](2026-12-16-notebook-portability.md) recorded child
focus and bounds failures. The additional failures here have no established
cause. These tests do not exercise the installed notification panel.
