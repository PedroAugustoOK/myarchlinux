# MyArchLinux

MyArchLinux is an incremental project to create a cohesive, minimal, keyboard-focused and maintainable Arch Linux environment that can progressively replace Omarchy for daily use. The current design targets Hyprland with Quickshell and QML.

The current priority is the design of the project-owned Quickshell straight
bar and its separate panels. The [MyArch design references](docs/visual/straight-bar/README.md)
index the owner's previews and the established visual direction. The
[Island laboratory](experiments/visual/preview/README.md) is retained for
learning Quickshell and QML.

For a new notebook, start with the [clean Arch handoff](docs/project/machine-handoff.md)
and run `python -B tools/check-portability.py` from the clone.

## Run the straight-bar preview

From the repository root in a graphical session with Qt 6 Quick and Controls installed, run:

```sh
./experiments/visual/straight-bar/run.sh
```

The preview uses the installed IBM Plex Mono. Pass `--sans` to compare with
IBM Plex Sans. [Light and dark typography comparisons](docs/visual/straight-bar/visual-coherence.md#monospaced-type-preview)
and [redesign sequence](docs/visual/straight-bar/redesign-sequence.md).
Open **Aparência → Cantos** to switch between Sharp and Rounded. Pass
`--rounded` to start the preview with rounded panels and controls.
[Sharp and rounded comparisons](docs/visual/straight-bar/visual-coherence.md#rounded-control-preview)

Press `F2` for the centered launcher, `F3` for clipboard history, `F4` for
energy and battery, `F5` for session actions, `F6` for the emoji picker,
or `F7` for the resource monitor. `F8` opens Official Packages, `F9` AUR,
and `F10` Flatpak. Click the Arch mark or press `F11` for the centered menu.
Press `F12` for the capture and recording preview.
Click the clock to open the calendar. The status buttons open their panels.
`T` switches the clock format.
The desktop and controls use preview data.
[Complete design review and shortcuts](docs/visual/straight-bar/completion/README.md) ·
[Calendar design](docs/visual/straight-bar/calendar/README.md) ·
[Energy and session designs](docs/visual/straight-bar/power/README.md) ·
[Emoji picker design](docs/visual/straight-bar/emoji/README.md) ·
[Resource monitor design](docs/visual/straight-bar/resources/README.md) ·
[Captures and private Wayland results](docs/audits/2026-12-04-straight-bar-wayland-host.md).

The [disposable Wayland launcher experiment](docs/audits/2026-12-04-straight-bar-wayland-host.md#desktop-entry-launcher-in-a-disposable-profile)
documents native desktop-entry discovery and activation in an opt-in test profile.

### Try the experimental bar in Hyprland

From a local Hyprland terminal at the repository root, check and start the
foreground runtime pilot.

```sh
./experiments/visual/straight-bar/run_live.py --check
./experiments/visual/straight-bar/run_live.py
```

See the [live pilot options](docs/visual/straight-bar/runtime-pilots.md#start-the-local-runtime-pilot)
or the [nested pilot for a local Omarchy terminal](docs/visual/straight-bar/runtime-pilots.md#run-the-nested-pilot-on-omarchy).

### Try just the launcher in Hyprland

See the [launcher-only pilot commands](docs/visual/straight-bar/runtime-pilots.md#try-just-the-launcher-in-hyprland)
to try the standalone launcher with the session application catalog.

## Development

The [repository guide](docs/README.md) maps the design files, research archive,
validation commands and project records.
Use the [implementation guide](docs/project/implementation-guide.md) when adding
or reviewing a feature.

To resume development in Codex from a new account or session, open [PROJECT_STATE.md](PROJECT_STATE.md) and the [active round](docs/project/current-task.md) on the published default branch. The [development workflow](docs/project/CHATGPT.md) explains how Codex chooses, executes, reviews and publishes a round. See [AGENTS.md](AGENTS.md) for working instructions, the [roadmap](ROADMAP.md) for priorities, and [decisions](docs/decisions/) for approved scope.

The former chronological root state is preserved byte-for-byte in [stages 01–45](docs/history/stages-01-45.md). Interpret legacy relative links in that archive from the repository root.
