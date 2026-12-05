# MyArchLinux

MyArchLinux is an incremental project to create a cohesive, minimal, keyboard-focused and maintainable Arch Linux environment that can progressively replace Omarchy for daily use. Hyprland is the chosen compositor; Quickshell and QML remain under technical evaluation. Minflair is the primary visual reference, Omarchy a future usability and functional reference, and Frameshell a future complementary functional reference. Their implementations are not adopted by default.

The present priority is visual reverse engineering and a reviewable specification. An isolated [experimental visual laboratory](experiments/visual/preview/README.md) already exists with synthetic data and inert actions; it is not a production shell. A project-owned shell and later Arch environment integration require separate authorization.

The [paired Dashboard capture](docs/visual/island-dashboard-experiment.md#wide-dashboard-review-capture)
shows the settled Minflair and experimental layouts at matching sizes.

## Run the straight-bar preview

From the repository root in a graphical session with Qt 6 Quick and Controls installed, run:

```sh
./experiments/visual/straight-bar/run.sh
```

Press `F2` for the centered launcher, `T` to switch the clock format, or use the
bar's status buttons to open their panels. The desktop and controls use
preview data. [Captures and private Wayland results](docs/audits/2026-12-04-straight-bar-wayland-host.md).

The [disposable Wayland launcher experiment](docs/audits/2026-12-04-straight-bar-wayland-host.md#desktop-entry-launcher-in-a-disposable-profile)
documents native desktop-entry discovery and activation in an opt-in test profile.

### Try the experimental bar in Hyprland

Run from the repository root in a Hyprland session with Quickshell. The bar
reserves 26 logical units at the top of the first output that Quickshell reports.
It uses the local clock and Hyprland workspaces. Clicking a workspace switches
to it. The launcher and status panels start with synthetic data by default.

```sh
bar="$PWD/experiments/visual/straight-bar/shell.qml"
quickshell -n -d -p "$bar"
```

With the bar running, toggle the launcher or a status panel from the same
terminal. Press Escape or repeat the command to close the overlay.

```sh
quickshell ipc -p "$bar" call launcher toggle
quickshell ipc -p "$bar" call panel toggle wifi
```

The panel names are `wifi`, `bluetooth`, `volume`, `monitor`, `ai` and
`systemTray`. To stop the bar and release its reservation, run
`quickshell kill -p "$bar"`.

Set an adapter variable on the launch command to try the corresponding
service, for example `MYARCH_WIFI=networkmanager quickshell -n -d -p "$bar"`.
Stop the instance before relaunching with different settings.

| Variable | What the adapter does |
|---|---|
| `MYARCH_WIFI=networkmanager` | Reads Wi-Fi status and nearby access points from [NetworkManager](docs/audits/2026-12-04-straight-bar-wayland-host.md#read-only-networkmanager-wi-fi-pilot). |
| `MYARCH_BLUETOOTH=bluez` | Reads adapter and device state from [BlueZ](docs/audits/2026-12-04-straight-bar-wayland-host.md#read-only-bluez-bluetooth-pilot). |
| `MYARCH_MONITORS=hyprland` | Reads output modes, scales and focus from [Hyprland](docs/audits/2026-12-04-straight-bar-wayland-host.md#read-only-hyprland-monitors-pilot). |
| `MYARCH_AUDIO=pipewire` | Reads and changes default devices, levels and output mute through [PipeWire](docs/audits/2026-12-04-straight-bar-wayland-host.md#private-pipewire-volume-pilot), tested on a private server. |
| `MYARCH_TRAY=status-notifier` | Lists session tray items and can invoke their [primary and menu actions](docs/audits/2026-12-04-straight-bar-wayland-host.md#native-statusnotifier-menus), tested on a private D-Bus. |
| `MYARCH_LAUNCHER_TEST_PROFILE=/absolute/path` | Launches apps from an [explicit disposable catalog](docs/audits/2026-12-04-straight-bar-wayland-host.md#desktop-entry-launcher-in-a-disposable-profile). |

### Try just the launcher in Hyprland

From the repository root in a Hyprland session with Quickshell and Python
PyGObject with GioUnix, use the launcher-only configuration:

```sh
launcher="$PWD/experiments/visual/straight-bar/launcher.qml"
quickshell -n -d -p "$launcher"
quickshell ipc -p "$launcher" call launcher toggle
```

Type to search graphical apps from your session's XDG catalog. Use the arrow
keys and Enter to open an app, or Escape to close the launcher. To stop this
instance, run `quickshell kill -p "$launcher"`.
[Notebook validation and current catalog scope](docs/audits/2026-12-04-straight-bar-wayland-host.md#launcher-only-pilot-on-the-notebook).

## Development

To resume development in Codex from a new account or session, open [PROJECT_STATE.md](PROJECT_STATE.md) and the [active round](docs/project/current-task.md) on the published default branch. The [development workflow](docs/project/CHATGPT.md) explains how Codex chooses, executes, reviews and publishes a round. See [AGENTS.md](AGENTS.md) for working instructions, the [roadmap](ROADMAP.md) for priorities, and [decisions](docs/decisions/) for approved scope.

The former chronological root state is preserved byte-for-byte in [stages 01–45](docs/history/stages-01-45.md). Interpret legacy relative links in that archive from the repository root.
