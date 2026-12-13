# Omarchy performance study and the MyArch notebook

The owner supplied **Omarchy — engenharia de desempenho para Arch, Hyprland
e Quickshell.md**, dated 2026-12-13. Its heading is *Por que o Omarchy responde
bem em PCs modestos e como aplicar isso no Arch*. The 645-line input used for
this round has SHA-256
`21e844a510b000703dab6a3d726cd8b584610d6a90f928d46df93f64ef334040`.
Sections 3–4 document the reference host, §5 documents process ownership and
resource controls, §8 covers the shell and §10 defines measurements. This
record describes the study's application to MyArch. Its scope is independent
of the study's reported results on the reference workstation.

The study identifies Omarchy 4.6.1-1 and pins upstream `9cf54d3`. The
reference workstation had roughly 30.5 GiB of RAM, a dedicated AMD GPU and
a 144 Hz display. Behavior at 4 GiB requires separate measurements.
[Pinned Omarchy source](https://github.com/omacom/omarchy/tree/9cf54d3968224fa84cb3e8e8c326b62a0f6f4a6c).

At the pinned revision the session slice defines CPU weight, soft memory
protection and a swap ceiling together. The shell launcher sets a
shell-specific allocator configuration and supervises restarts.
[Session slice source](https://github.com/omacom/omarchy/blob/9cf54d3968224fa84cb3e8e8c326b62a0f6f4a6c/etc/systemd/user/session.slice.d/10-omarchy.conf),
[shell launcher source](https://github.com/omacom/omarchy/blob/9cf54d3968224fa84cb3e8e8c326b62a0f6f4a6c/bin/omarchy-launch-shell).

## Effective state on the MyArch notebook

The inspected baseline was MyArch `11c04c4` with Hyprland 0.57.2,
Quickshell 0.3.2 rebuilt against Qt 6.12.1, systemd 262.2 and TuneD Balanced
on AC. Hyprland had both an `i915` card and render node open. The internal
output was 1920 × 1080 at 60 Hz and scale 1. Active blur, shadow and
animation settings were enabled. The visible MyArch bar occupied 1900 × 34
logical pixels and the wallpaper layer occupied the output. Source confirms
the launcher window and mapped dismissal backdrop span the output when
used. The resident launcher catalog and IPC entry point already follow two
recommendations from the study. [Launcher surface source](../../experiments/visual/straight-bar/LauncherSurface.qml#L7),
[backdrop source](../../experiments/visual/straight-bar/shell.qml#L882).

The running cgroup tree materially differs from Omarchy's. Hyprland belonged
to the graphical login scope owned through greetd. The current Quickshell
belonged to an SSH login scope after the rebuild restart. PipeWire and
WirePlumber belonged to the user manager's `session.slice`. Browser
processes were observed in both an application scope and the graphical
login scope. The regular startup hook launches Quickshell through
`run_live.py` from Hyprland. Application routing can also use Gio activation.
Those source paths and runtime scopes should be checked separately after a
fresh graphical login and for a reused application instance. [Startup hook](../../experiments/visual/hyprland/defaults/autostart.lua#L7),
[shell entry point](../../experiments/visual/straight-bar/run_live.py#L58),
[desktop entry helper](../../experiments/visual/straight-bar/desktop_entries.py).

The MyArch user manager's `session.slice` and `app.slice` both reported
weight 100, zero `MemoryLow`, and unlimited swap. The host uses cgroup v2.
The observed Hyprland and Quickshell login scopes had the same effective
individual values with no corresponding memory reservation. A drop-in for
the user manager's session slice would affect the services there. It would
leave the compositor and this shell in their observed login scopes. This
follows the hierarchy in the [cgroup v2 documentation](https://docs.kernel.org/admin-guide/cgroup-v2.html).

The current 3.7 GiB zram device uses zstd with priority 100.
`vm.swappiness` was 60 and `vm.page-cluster` was 3. The occupancy check
showed roughly 321 MiB of swap used. `systemd-oomd` was inactive. The
reference's early eviction, swap prohibition and zram sizing are separate
hypotheses. This inventory justifies measuring pressure before applying them.

## Passive sample

A 60.018-second passive sample used the study's two-read method with
`/proc/PID/stat`, `smaps_rollup`, PSI cumulative counters and `/proc/vmstat`.
The session was mostly idle with the bar visible. The CPU column gives
average usage as a percentage of one logical CPU.

| Process | PSS before → after (MiB) | CPU | Major faults |
| --- | ---: | ---: | ---: |
| Hyprland | 114.83 → 114.83 | 0.017% | 0 |
| Quickshell | 244.02 → 244.02 | 0.033% | 0 |
| PipeWire | 6.08 → 6.08 | 0.000% | 0 |
| WirePlumber | 11.27 → 11.27 | 0.000% | 0 |

Host memory PSI `full` accounted for 0.0003% of the interval, CPU `some`
0.1691% and I/O `some` 0.0291%. The host recorded 136 swap-ins and zero
swap-outs, and each graphical process recorded zero major faults. The two
PSS values sum to 358.85 MiB and cover the processes' proportional memory
mappings. Leak detection and graphics buffer accounting require separate
measurements.

## Isolated CPU contention experiment

The [private response probe](../../tests/wayland/desktop_response_probe.py)
alternated Wi-Fi and Bluetooth requests through the shell IPC. Per block, two
warmups preceded 30 measured requests. The clock starts before the local IPC
command and stops when the probe reads Hyprland's destination-layer open
event. This includes the local command. First legible pixels, keyboard focus
and presented frames require separate measurement. The panel-only mode
keeps the session and system buses unavailable, so the figures cover the
isolated panel path without live wireless providers.

The initial series recorded all 240 timings, then hit a disconnected private
document portal mount during final cleanup. Those timings serve as a pilot.
The panel-only mode now skips starting a session bus, which prevents private
portal activation and keeps application launches on their existing bus path.

The private Labwc, nested Hyprland and Quickshell shared one transient
`systemd-run --user --scope` job. Four CPU-only workers, each hashing a fixed
64 KiB buffer repeatedly, ran in a sibling scope of weight 100 under the
same temporary slice. Both scopes were pinned to two logical CPUs on distinct
efficiency cores (10 and 11) to create contention without filling the host's
12 logical CPUs. Actual weights were confirmed using `cpu.weight`, and
`taskset` confirmed the affinity of the probe. The workload remained bounded
by a scope stop and a timeout. The power profile was Balanced. Only CPU
weight changed between the loaded variants.

For a comparable repeat, run the probe through
`systemd-run --user --scope --slice=myarch-study.slice -p CPUWeight=100 taskset -c 10,11 timeout -k 3s 25s python tests/wayland/desktop_response_probe.py --labwc-root PATH --panels-only --trials 30`.
Place the workers in a separate scope under the same slice and use the same
CPU affinity. Use a shell scope weight of 500 for the second variant.
Bracket the loaded comparisons with idle blocks, and alternate the loaded
weights in the order `100, 500, 500, 100, 100, 500`. Stop each competing scope
after its block, and use unique unit names to keep all test processes and
private Wayland sockets separate from the live session. `systemctl --user
stop myarch-study.slice` removes the remaining transient experiment. Check
that the test scopes are gone and that only the live compositor remains.

### Results

The final run completed all eight blocks and exited successfully. The
table pools measured requests of each panel and condition. P95 uses linear
interpolation between adjacent ordered observations. Times are in milliseconds.

| Condition | Panel | Requests | Median | P95 | Maximum |
| --- | --- | ---: | ---: | ---: | ---: |
| Idle, weight 100 | Wi-Fi | 30 | 51.6 | 53.6 | 54.2 |
| Idle, weight 100 | Bluetooth | 30 | 49.9 | 53.0 | 53.1 |
| Competing load, weight 100 | Wi-Fi | 45 | 163.7 | 252.2 | 266.0 |
| Competing load, weight 100 | Bluetooth | 45 | 133.5 | 257.6 | 427.9 |
| Competing load, weight 500 | Wi-Fi | 45 | 85.2 | 245.3 | 286.9 |
| Competing load, weight 500 | Bluetooth | 45 | 78.9 | 184.7 | 239.4 |

Under load, weight 500 reduced the median mapping times by about 48% for
Wi-Fi and 41% for Bluetooth. The Wi-Fi P95 fell by about 3%, and its maximum
increased by 20.9 ms. The Bluetooth P95 fell by about 28%, with a regression
in the last individual pair. The pilot had larger pooled P95 reductions for
both panels, and the worst Bluetooth sample there occurred at weight 500.
Together the runs support a typical latency benefit under this load. The
tail varies across runs. Physical responsiveness, competing work throughput
and behavior with real apps in the foreground need their own measurements.

| Loaded pair | Wi-Fi P95, 100 → 500 | Bluetooth P95, 100 → 500 |
| --- | ---: | ---: |
| First, 100 then 500 | 238.5 → 162.0 | 310.5 → 182.2 |
| Second, 500 then 100 | 259.1 → 225.4 | 252.2 → 163.0 |
| Third, 100 then 500 | 170.1 → 167.3 | 144.0 → 201.5 |

After cleanup the test scopes and private mounts were gone, the live
Hyprland instance was the only remaining instance, and the active TuneD
profile reported `balanced`.

## Next candidates

1. Validate single ownership of the shell after a fresh graphical login and
   after a restart. Prototype separate session and app placement in a
   disposable login. Check that the launcher, desktop-entry activation,
   keyboard shortcuts and reused browser windows preserve their intended
   behavior before assigning resource protection.
2. Measure the launcher and occasional panels by stage, with cold and warm
   models and the first character included. Inspect mapped bounds and actual
   buffer use before reducing full-output surfaces. Test focus, outside
   clicks, keyboard input and panel handoffs after each change.
3. If memory pressure makes the UI stall, measure refaults, per-group swap
   and PSI in a disposable fixed-memory VM. Treat zram sizing, swap ceilings,
   soft memory protection, and automatic process eviction as independent
   experiments. The idle sample does not make any of these urgent.
4. Quickshell maps jemalloc. A future shell-only allocator comparison is
   feasible after a repeated open/close retention test and before any
   allocator override is propagated to launched applications. Consider
   decoration experiments when frame capture shows missed intervals under
   a repeatable graphical workload.
