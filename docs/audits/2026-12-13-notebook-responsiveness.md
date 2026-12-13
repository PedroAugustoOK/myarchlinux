# Notebook responsiveness on AC

The initial session readout showed 4.5 GiB available memory, no swap usage, and
zero recent CPU, memory and I/O pressure in the kernel's pressure counters.
Systemd reported 11.031 seconds for firmware through userspace and 2.730 seconds
from the kernel handoff to the graphical target's userspace chain. These are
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
durations were retained. Temperature, package energy and battery life were
not measured in comparable paired workloads.
