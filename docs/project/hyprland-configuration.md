# MyArch Hyprland configuration

## Where to edit

| Location | Owner and purpose |
| --- | --- |
| [experiments/visual/hyprland/hyprland.lua](../../experiments/visual/hyprland/hyprland.lua) | Git tracks the load order and the [system modules](../../experiments/visual/hyprland/defaults/). |
| `/usr/local/share/myarchlinux/experiments/visual/hyprland/` | Root-owned installed copy. The [greeter](../../experiments/visual/greeter/shell.qml#L126) passes this directory's `hyprland.lua` with `-c`. Editing the checkout does not edit the installation. |
| `~/.config/hypr/` | Optional personal Lua files. Only create the categories you want to change. |
| `~/.config/myarchlinux/default-apps.json` | Per-user application selections, independent of Hyprland reloads. |

The paths under `~/.config` follow `$XDG_CONFIG_HOME` when set. No defaults,
links to defaults or generated palette files are required in the personal
Hyprland directory. To start MyArch manually from an unused console, keep
the explicit config argument used by the greeter.

```sh
start-hyprland -- -c /usr/local/share/myarchlinux/experiments/visual/hyprland/hyprland.lua
```

A plain Hyprland launch without that argument uses the upstream personal
`hyprland.lua` path and may generate another example. MyArch deliberately
ignores that file. Back up a pre-existing configuration before switching.
Review any personal files matching the following names before first login.
Lua files are executable code.

## Load order and individual guides

The entry point loads **all system modules** in the order below, then **only
existing personal modules** in the same order, then `~/.config/hypr/myarch.lua`
for existing or cross-category customizations. The system also loads the
[window pop event handler](hyprland/window-pop.md) independently of personal
categories. The loader uses explicit `require` calls. A missing optional file is fine. Other read failures and Lua
errors should be investigated with `hyprctl configerrors`.

| Personal filename | Scope and guide |
| --- | --- |
| `envs.lua` | [Cursor and environment variables](hyprland/envs.md) |
| `monitors.lua` | [Output rules, placement and scale](hyprland/monitors.md) |
| `input.lua` | [Keyboard, mouse and touchpad](hyprland/input.md) |
| `workspaces.lua` | [Workspace gestures and per-workspace rules](hyprland/workspaces.md) |
| `looknfeel.lua` | [Layout, gaps, resizing and tearing](hyprland/looknfeel.md) |
| `design.lua` | [Borders, corners, shadows, opacity and blur](hyprland/design.md) |
| `animations.lua` | [Curves, spring and transitions](hyprland/animations.md) |
| `layers.lua` | [Layer surfaces and background](hyprland/layers.md) |
| `windows.lua` | [Window rules and how to disable them](hyprland/windows.md) |
| `theme.lua` | [Saved theme and personal border colors](hyprland/theme.md) |
| `bindings.lua` | [Replacing shortcuts](hyprland/bindings.md) and [complete list](hyprland-keybindings.md) |
| `autostart.lua` | [Login hooks and the MyArch bar](hyprland/autostart.md) |

For example, add this single line to `~/.config/hypr/looknfeel.lua` to change
only the inner gaps.

```lua
hl.config({ general = { gaps_in = 8 } })
```

Run `hyprctl reload` when adding or removing a file. Editing an already
loaded module normally triggers automatic reload. Check `hyprctl configerrors`
and `hyprctl getoption general:gaps_in`. Remove the line and reload to inherit
the system value again.

## Why this order works

Hyprland 0.57.2 was used for verification. The official [configuration
overview](https://wiki.hypr.land/configuring/core/) describes the explicit
entry point, Lua modules, reload and error handling. Later
[hl.config calls](https://wiki.hypr.land/configuring/core/config-options/)
replace only supplied options. [Bindings](https://wiki.hypr.land/configuring/core/binds/#unbind)
can accumulate, so unbind the original exact combination first.
[Event subscriptions](https://wiki.hypr.land/configuring/core/advanced-configuration/events/)
and rules can also accumulate. MyArch exposes handles for existing window
rules and the bar startup subscription. Monitor selection uses a
[specific rule before the fallback](https://wiki.hypr.land/configuring/core/monitors/).
The [Omarchy investigation](hyprland-layering.md#omarchy-and-hyprland-findings)
records the reference and the earlier proof of concept.

## Replaceable applications

The [application guide](hyprland/applications.md) describes the five roles,
automatic XDG/GIO resolution, desktop entry IDs and the data contract for
the future central menu. The role launcher reads the user's JSON on each
invocation. No application choice is stored in the system Lua files.

## Deployment and recovery

The [migration helper](../../tools/deploy-hyprland-modules.py) targets only
the reviewed pre-migration installation. It checks both snapshots, normalizes
system permissions and exchanges the theme adapter and the Hyprland directory
one at a time on the same filesystem. It refuses a changed installation.
The old binding-only installer and its two-path recovery instructions belong
to [the earlier layout](https://github.com/PedroAugustoOK/myarchlinux/blob/f01da0f/docs/project/hyprland-configuration.md).
Do not run them against the current tree.

Keep a TTY or SSH connection available and capture the current scale before
changing watched files. To undo this migration on this notebook, compare
the installed files against the delivered version and preserve any subsequent
changes first. From the repository root, inspect both targets and confirm
the backup is still the pre-migration version. The following exchanges swap
the contents of the backup with the installed versions. Run them once.

```sh
base=/usr/local/share/myarchlinux/experiments/visual
backup=/var/backups/myarch-hyprland/modules-8dwvtlxa
sudo mv --exchange --no-copy -T "$backup/hyprland" "$base/hyprland" &&
sudo mv --exchange --no-copy -T "$backup/straight-bar/apply_theme.py" "$base/straight-bar/apply_theme.py"
```

If interrupted, check which exchange completed before proceeding. In the
target session, run `hyprctl reload`, then check `hyprctl configerrors`,
`hyprctl binds`, `hyprctl layers` and `hyprctl monitors`. The earlier loader
reads only `myarch.lua` from the personal directory. It ignores the new
monitor rule and may restore automatic scaling. Use the monitor panel to
restore scale if necessary.

The unused stock example was archived under
`~/.local/state/myarchlinux/hyprland-backups/user-modules-9fe9k_kx/`.
This directory also contains a copy of the new personal monitor rule.
To restore the old standalone example, copy its `hyprland.lua` back only
if the destination is absent. Keep any later edits to `monitors.lua`.
The original personal `myarch.lua` and application choices were preserved.

## Verification

Run `python -m unittest tests.test_hyprland_modules tests.test_hyprland_default_apps tests.test_straight_bar_theme`
for the category map, deployment, application contract and theme adapter.
The [private Wayland test](../../tests/wayland/myarch_hyprland_config.py)
uses `--labwc-root PATH_TO_EXTRACTED_LABWC` with a render node, isolated
HOME/XDG directories, private sockets and a stub for startup. It exercises
the real compositor, Quickshell, both configuration trees, personal precedence,
theme updates, shortcut refresh and error recovery. It requires Git history
for the comparison. Physical keyboard and login checks remain separate.
