# System Resource Monitor

[Overview and compact process search](refinement.png)

The process view uses the shared search field and keeps the selected PID
marked when sorting or refreshing. Search folds accents in process names and
still accepts a PID. Narrow displays use separate overview and process views,
including tall, narrow windows. CPU, GPU, RAM, disk and network data retain
their existing definitions and sampling behavior.

The square monitor follows the owner's December resource reference and the
active MyArch theme. Open it from the microchip icon to the right of the clock.
The panel appears below the icon, constrained to the screen, or through **Configuração → Monitor de recursos** in the
[central menu](../central-menu.md). The standalone fixture preview also opens
with F7. Search by process name or PID, use Up and Down to select rows, and
activate a column heading to sort or reverse its order. Escape closes it. In a
compact window, Ctrl+Tab switches between the overview and process list.

## Live data and limits

The runtime starts the unprivileged [system metrics sampler](../../../../experiments/visual/straight-bar/system_metrics.py)
only while the panel is visible and stops it when the panel closes. It does
not persist the sampled data. It updates approximately every two seconds:

- CPU usage is derived from successive aggregate `/proc/stat` readings; CPU
  temperature uses supported CPU hwmon sensors when available.
- RAM is total minus available memory from `/proc/meminfo`. Disk space is for
  the root filesystem as reported by `statvfs`.
- Network rates are successive totals for all non-loopback interfaces from
  `/proc/net/dev`. Virtual interfaces can be included, so traffic can be counted
  more than once. Rates are not a speed test.
- Process names, PIDs, resident RAM and CPU time deltas come from accessible
  `/proc` entries. CPU percentage is relative to one logical CPU, so a
  multithreaded process can exceed 100%. The table displays at most 500
  processes sorted by CPU and RAM before interactive filtering; when truncated,
  the panel reports the displayed and total accessible counts. Search applies
  to that displayed set.
- GPU usage requires a readable DRM `gpu_busy_percent`; GPU temperature
  requires a recognized hwmon sensor. Unsupported or inaccessible metrics show
  `—`. The current notebook's Intel GPU does not expose that usage interface,
  so no fabricated GPU percentage is displayed. CPU and network rates also
  show `—` until there are two samples.

The standalone Qt preview deliberately retains fixture values and identifies
them as examples. The original monitor design remains in the owner's Downloads
folder with SHA-256
`56d6de0f450d0671cea4a2dfb43aff050357155669eb151a3ebadb51a234cec7`.

## Detailed monitor with btop

**Super+Shift+T** opens the Arch `btop` package in a compact centered Foot
window. Hyprland caps its opening size at 880 × 500 logical pixels and scales
it down on smaller outputs. Press **Q** to close it. Its graphs and interactive process tree
help investigate CPU cores, memory, disks, network and processes over time.
GPU readings depend on the drivers and hardware available to btop. The bar
panel continues to use its own on-demand kernel sampler for quick inspection.

The shortcut opens a dedicated btop profile with the `MyArch` theme.
MyArch generates its background, foreground, borders, highlights and graphs
from the active desktop palette. A desktop theme switch refreshes an open
shortcut instance through btop's native configuration reload, which rereads
the saved btop options. The shortcut profile is saved under
`$XDG_CONFIG_HOME/myarchlinux/btop/btop.conf`. Choose `MyArch` again in btop's
theme menu to resume following the desktop after a manual btop theme change.
Running `btop` directly still uses its regular profile.
[Arch package](https://archlinux.org/packages/extra/x86_64/btop/) ·
[btop manual](https://man.archlinux.org/man/btop.1.en) ·
[Upstream reload behavior](https://github.com/aristocratos/btop/blob/v1.4.8/src/btop.cpp#L1049-L1059)

## Verification

`tests/test_system_metrics.py` exercises CPU, network and process deltas,
PID reuse, malformed process files, memory, temperatures and GPU availability
against disposable `/proc` and `/sys` fixtures. The straight-bar preview tests
cover live snapshots, search, sort, selection and compact layouts. The private
nested Wayland check uses a synthetic sampler to verify lifecycle and four
output scales without reading host process data. One observed real notebook
sample took 6.9 ms; this single measurement is not a performance guarantee.
The live session was checked for sampler start and stop, its system metrics,
and successful Quickshell/Hyprland reload. Physical keyboard and visual
acceptance remain open. [Recovery](../central-menu.md).

## Selection lifecycle review

In the repository laboratory, selection follows a visible PID across synthetic
updates and sorting. Filtering out that PID selects the first remaining row;
an empty result clears the selection, and reopening resets to the first row.
The regression uses keyboard input and synthetic process entries. This change
has not been deployed to the installed runtime or validated at the physical
seat; the existing runtime and its recovery procedure remain unchanged.
