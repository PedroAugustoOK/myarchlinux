# Notebook portability review, December 16

Inspected `6df71c4`, the running installation's readable files and selected
device classes on the Galaxy Book2. Implementation at `ca6c68e` plus the
staging mode correction in the delivery. The owner selected a fresh Arch
install and Git recovery. See the [handoff procedure](../project/machine-handoff.md).
No login changes, driver loads, hardware writes, desktop reloads, package
operations beyond queries or access to personal credentials.

## Findings and disposition

| Area | Evidence and consequence |
| --- | --- |
| CPU, GPU and boot | The source system exposed Intel CPU, i915, a raw Intel display backlight, Intel microcode and Intel media packages. Its mkinitcpio configuration used automatic detection. Access to the boot directory was restricted. Neither boot artifacts nor firmware state were validated. Choose CPU and GPU support independently on the target. |
| Display | [Default rule](../../experiments/visual/hyprland/defaults/monitors.lua#L4) matches any output with preferred mode, automatic position and scale. The [loader](../../experiments/visual/hyprland/hyprland.lua#L26) then reads personal files. The installed user's monitor override fixes `eDP-1` at scale 1. Leave it behind even if the new connector has the same name. Demo displays in MonitorPanel and tests are fixtures. The live scale menu offers a finite set of scales. |
| Keyboard and login | [System input](../../experiments/visual/hyprland/defaults/input.lua) starts with US. The notebook has a Brazilian override. The installed greeter on tty3 specifies one account and BR/ABNT2. The [trial example](../../experiments/visual/greeter/greetd.toml.example) no longer preselects either. It uses the existing manual account path in [shell.qml](../../experiments/visual/greeter/shell.qml#L58). Its service user, runtime location and trial VT remain installation choices. |
| Charging | The only Galaxy-specific hardware write found in the reviewed runtime is the end threshold. Both the [adapter](../../experiments/visual/straight-bar/power.py#L42) and the [privileged helper](../../tools/myarch-charge#L10) check the Samsung extension. The installed helper and policy matched Git. Preserve the guard since removing it would grant the active session new firmware writes. Use UPower's advertised switch elsewhere. Multiple batteries use the aggregate without charge controls. |
| Power state | A single boolean previously authorized one-time restoration across controller changes. The adapter now checks controller and slot and confirms the UPower readback on the same control. Unsupported saved profiles leave the current provider alone. A slot is not a hardware identity. Do not import power state. The inspected state had no pending one-time override or saved slider setting. See [upgrade precautions](../project/notebook-power.md#moving-between-machines). |
| Brightness and sensors | [Backlight](../../experiments/visual/straight-bar/backlight.py#L24) ranks readable raw, platform and firmware interfaces. It picks the first usable candidate, which needs review on multi-GPU machines. [Metrics](../../experiments/visual/straight-bar/system_metrics.py#L85) recognize k10temp and amdgpu, enumerate DRM cards and tolerate missing readings. Busy percentage and temperature can refer to different GPUs. |
| Connectivity and audio | [Wi-Fi](../../experiments/visual/straight-bar/NetworkManagerWifi.qml#L10) chooses a connected managed device or the first managed Wi-Fi adapter. [Bluetooth](../../experiments/visual/straight-bar/BluezBluetooth.qml#L8) uses the default adapter. [Audio](../../experiments/visual/straight-bar/PipeWireAudio.qml#L9) follows PipeWire defaults. Firmware, permissions and service availability need target validation. |
| Development tools | The nested pilot and seven private Wayland probes previously assumed `renderD128`. [Selection](../../experiments/visual/straight-bar/render_node.py) now requires an accessible DRM render character device and an explicit choice when ambiguous. This selection applies to the probes only. The live desktop uses Hyprland. |
| Deployment | Tools such as [deploy-hyprland-modules.py](../../tools/deploy-hyprland-modules.py) verify an existing installation against historical hashes. System policy paths under `/usr`, service configuration under `/etc`, writable XDG settings and the installed runtime under `/usr/local` have different owners. A clone restores the source. Installing those layers is separate work. |

The [Linux ThinkPad driver](https://github.com/torvalds/linux/blob/master/drivers/platform/x86/lenovo/thinkpad_acpi.c)
functions `tpacpi_battery_store` and `tpacpi_battery_add` describe separate
start and stop support and reject a stop below the start. This upstream
source observation cannot confirm support on the new notebook. A Samsung
range applied to arbitrary threshold files could violate that constraint.
No direct ThinkPad write backend was enabled.

## Recovery verification

The [comparison script](../../tools/stage-reviewed-session.sh) uses `e31883a`
and applies the non-preview control changes from `7db4779` and `db80e85`.
A full GitHub clone at `ca6c68e` reconstructed 197 matching files by byte
comparison against the source installation. These include 156 straight-bar
files, 22 Hyprland files, 17 wallpaper files and two greeter files. Three
Python scripts had different executable flags. The corrected script
reproduced the owner execute bits and contents of all 197 files in a
separate staging run. The stage also carries the visual license.

The comparison excludes the standalone preview entry points and tests,
superseded theme copies, Python caches, file ownership, ACLs, user data,
external helpers, services and system policies. The private stage is suitable
for comparing the reviewed interface against new development. It is not
a system backup. No installed files were used as inputs to reconstruction.

## Verification boundaries

The inventory ran on the Samsung with no gaps in its selected package
groups. The tests used temporary trees and mocks for AMD CPU and GPU,
unbound graphics, alternate connector and render indices, Tctl and GPU
readings, paired threshold attributes, absent hardware, profile changes
and controller changes. Both preset and manual login passed on a private
greetd socket. The pilot and all seven probes accepted `--help`. Graphics
contexts and physical inputs on the new laptop remain untested. See the
[active round](../project/current-task.md) for the suite result.

No changes are needed to undo this audit on the installed machine. Keep
the prior runtime until the target is verified. Before adopting a revised
adapter, keep its predecessor and the matching private state together for
rollback. Recheck the actual charge limit when switching versions.
