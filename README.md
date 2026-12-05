# MyArchLinux

MyArchLinux is an incremental project to create a cohesive, minimal, keyboard-focused and maintainable Arch Linux environment that can progressively replace Omarchy for daily use. Hyprland is the chosen compositor; Quickshell and QML remain under technical evaluation. Minflair is the primary visual reference, Omarchy a future usability and functional reference, and Frameshell a future complementary functional reference. Their implementations are not adopted by default.

The present priority is visual reverse engineering and a reviewable specification. An isolated [experimental visual laboratory](experiments/visual/preview/README.md) already exists with synthetic data and inert actions; it is not a production shell. A project-owned shell and later Arch environment integration require separate authorization.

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
