# Notebook responsiveness on AC

The initial session readout showed 4.5 GiB available memory, no swap usage, and
zero recent CPU, memory and I/O pressure in the kernel's pressure counters.
Systemd reported 11.031 seconds for firmware through userspace and 2.730 seconds
from userspace startup to the graphical target. These are
startup and idle observations. They do not measure application responsiveness.

## Power profile comparison

The notebook is an Intel Core i5-1235U using `intel_pstate` with AC connected.
The starting TuneD profile was `powersave`, and `tuned-adm recommend` returned
`balanced`. Using the [private response probe](../../tests/wayland/desktop_response_probe.py),
we ran four blocks in the order `powersave → balanced → balanced → powersave`.
Each block used a fresh nested Hyprland session, temporary home and application
settings, a private session bus and no real system bus. A warmup was followed
by five trials, for ten measured trials per profile. The browser loaded
`about:blank`. Application processes were stopped after window mapping.
Compilation ran separately from this comparison.

| Operation | powersave median (range), ms | balanced median (range), ms |
| --- | ---: | ---: |
| Foot window map | 48.6 (42.9–64.4) | 21.9 (19.4–26.0) |
| Nautilus window map | 560.2 (545.1–581.7) | 186.4 (165.0–202.2) |
| Helium window map | 871.8 (837.5–938.7) | 293.8 (285.9–299.0) |
| Workspace change event | 12.8 (8.9–15.4) | 4.4 (3.2–9.2) |
| Wi-Fi panel layer opens | 122.2 (111.9–133.9) | 44.3 (31.4–53.1) |
| Bluetooth replaces Wi-Fi | 103.4 (95.1–121.1) | 38.5 (34.9–44.3) |

These timings start at a local launch or IPC request and end at the matching
Hyprland socket event. They include the cost of starting the command.
Window mapping precedes a fully loaded page or responsive application, and the
workspace event marks selection rather than the end of the animation.

The comparison restored `powersave` on exit. After review, the MyArch power IPC
saved `balanced` for AC and confirmed TuneD applied it with
`balance_performance` as the CPU energy preference. The existing battery
preference was preserved. The system's existing tuned-ppd configuration maps
Balanced to `balanced-battery` on battery when the user has not chosen another
profile. An actual unplug and battery runtime were outside this trial. The
previous active and saved profile settings are in the private backup
`~/.local/state/myarchlinux/backups/responsiveness-_dd6fv7i/`. Use the power
panel to select **Power Saver** again on AC. To restore the exact old saved
preferences, compare the snapshot against subsequent settings and restore
only the affected profile key.

## Captured frame intervals

On a 1280 × 720 private output, `wf-recorder` recorded four sequences of
workspace changes, Wi-Fi opening and Bluetooth replacement with a Helium
window present. Source frame timestamps from `ffprobe` had 16 ms medians and
17 ms 95th percentiles for both profiles. Of 908 positive consecutive
intervals in `powersave`, two were at least 24 ms. Of 885 under `balanced`,
none reached that threshold. These are capture timestamps from one run per
profile and include the stationary portions. They cannot establish physical
display frame drops or a change in animation smoothness. The panel animation
durations were retained.

## Short package energy probe

A separate A–B–B–A run measured Intel RAPL `package-0` energy and sampled
the package temperature every 200 ms during the complete private workload.
Each block started a new private session and performed a warmup plus one
measured trial. Compilation and the unit suite had finished.

| AC profile | Block duration | Package energy per block | Mean package power | Highest sampled temperature |
| --- | ---: | ---: | ---: | ---: |
| powersave | 7.30 s | 37.8–38.1 J | 5.2 W | 59 °C |
| balanced | 2.81–2.82 s | 44.4–46.4 J | 15.8–16.5 W | 86 °C |

The shorter Balanced blocks still used more package energy in this sample.
These counters include all CPU package activity during each block, and the
temperature samples measure a brief workload. They do not establish idle or
sustained temperature, whole-notebook power or battery life. The probe
restored the saved Balanced profile after the final block.

## Quickshell and Qt

Arch's installed `quickshell 0.3.2-1` reported a Qt 6.12.0 build running on
Qt 6.12.1. The [official package record](https://archlinux.org/packages/extra/x86_64/quickshell/)
still listed the same package, and no compatible replacement build was found
there. The rebuild used Arch's `0.3.2-1` recipe at
`341378af3c7a59abd642842b61a2831f89220ae9`, its checksum-verified upstream
source archive and installed Qt 6.12.1. Three signed Arch build dependencies
(`cli11`, `qt6-shadertools`, `vulkan-headers`) were extracted into an isolated
prefix. Only the local release suffix (`1.1`) and the isolated CMake
ShaderTools paths were added to the recipe. The packaged source and features
remained the same. The compile and staging did not install the build
dependencies or change Qt.

The warning check reproduced the mismatch with the packaged binary. The
rebuilt binary then loaded the real straight bar and mapped Foot, Nautilus
and Helium and handled workspace and panel switches in a private Hyprland
session without the warning. The installed greeter QML loaded offscreen with
the rebuilt binary and no live greetd socket. Physical authentication was
not exercised. The rebuild addresses compatibility. The measured
responsiveness improvement above comes from the separate TuneD comparison.

Only the rebuilt Quickshell package was installed. The first attempt reached
package installation, but the kill command rejected a conflicting option
before stopping the old process. The signed original package was restored.
After correcting the command, the second attempt restarted the bar alone.
Its live log showed `Configuration Loaded` at 15:01:56 with no Qt version
warning. The active theme, desktop settings, notifications service, AC
profile and Wi-Fi to Bluetooth panel handoff were verified.

The repository unittest suite ran 140 tests with four failures, two errors and
three skips. They matched the prior Wi-Fi, compact focus and notification
geometry failures, the absent `magick` executable, and the missing Minflair
audit inputs. The private response and Qt compatibility checks ran separately.

The signed original package and the rebuilt package are in the private
`responsiveness-_dd6fv7i` backup. The rebuilt package SHA-256 is
`4fe24f12722dd0f32251bdd4b191d9bee63962ebe039342ad5f5010153af51eb`.
To restore the previous package, verify the backup and use
`pacman -U quickshell-0.3.2-1-x86_64.pkg.tar.zst`, then start the MyArch bar
again from the current graphical session. Leave normal Arch upgrades enabled.
