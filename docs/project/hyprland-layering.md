# Hyprland configuration layering: research and proposal

**Historical research and proposal.** The first layered configuration was
subsequently implemented; see the [current configuration guide](hyprland-configuration.md).
The observations below were collected against MyArch commit `e1c517b`,
Hyprland 0.57.2-4, and Omarchy commit
[`70a1063c4f0184e467b6dc121ae8bf58cebb4a40`](https://github.com/omacom/omarchy/tree/70a1063c4f0184e467b6dc121ae8bf58cebb4a40).
No MyArch, user, greetd or live compositor configuration was changed.

## Current behavior

- The MyArch greeter [starts Hyprland with an explicit configuration](../../experiments/visual/greeter/shell.qml#L89):
  the installed copy of [the standalone MyArch file](../../experiments/visual/hyprland/hyprland.lua).
  That file starts the bar and defines the current MyArch keybindings; most
  compositor values come from Hyprland's built-in defaults.
- The notebook also has `~/.config/hypr/hyprland.lua`, a separate Hyprland
  example configuration. The running MyArch session was observed starting with
  `-c` pointing to the installed MyArch file, so the existence of the other
  file does not make it part of this session. Preserve it as user-owned data.
- [Theme application](../../experiments/visual/straight-bar/apply_theme.py)
  uses `hyprctl eval` to set the active and inactive borders. The
  [monitor panel](../../experiments/visual/straight-bar/shell.qml) applies
  scale at runtime; its current choice lasts until compositor reload. These
  runtime operations must be considered alongside any file precedence.

## Omarchy and Hyprland findings

Omarchy's [user entry point](https://github.com/omacom/omarchy/blob/70a1063c4f0184e467b6dc121ae8bf58cebb4a40/config/hypr/hyprland.lua)
loads its own defaults and then user files for monitors, input, bindings,
appearance and autostart. Its [default module](https://github.com/omacom/omarchy/blob/70a1063c4f0184e467b6dc121ae8bf58cebb4a40/default/hypr/omarchy.lua)
also loads theme-specific configuration. The [bootstrap](https://github.com/omacom/omarchy/blob/70a1063c4f0184e467b6dc121ae8bf58cebb4a40/default/hypr/bootstrap.lua)
sets module paths and clears relevant cached modules. Its
[optional-module helper](https://github.com/omacom/omarchy/blob/70a1063c4f0184e467b6dc121ae8bf58cebb4a40/default/hypr/require_optional.lua)
checks whether a module exists before loading it; errors inside existing files
are not silently discarded. Omarchy's [monitor policy](https://github.com/omacom/omarchy/blob/70a1063c4f0184e467b6dc121ae8bf58cebb4a40/config/hypr/monitors.lua)
includes separately persisted panel choices, which MyArch does not have today.

Hyprland 0.57 uses Lua and supports multiple configuration modules. The
[0.57 configuration documentation](https://wiki.hypr.land/0.57.0/configuring/core/config-options/)
states that later `hl.config` calls override earlier values. That rule does not
make a later keybinding replace an earlier one: multiple bindings can run for
one key. The [bindings documentation](https://wiki.hypr.land/0.57.0/configuring/core/binds/)
describes `hl.unbind`, including its case-sensitive key names. The
[configuration overview](https://wiki.hypr.land/configuring/core/) explains
module loading, automatic reload and error handling. Missing required modules
and errors have different behavior; tests must cover both.

## Proposed first increment

Keep the current greetd entry point and its installed path for the first
increment. Split the existing file without changing its established behavior:

```text
experiments/visual/hyprland/       # versioned and installed with MyArch
├── hyprland.lua                 # current entry point; loads layers
├── defaults.lua                 # MyArch defaults and integration
└── user.example.lua             # documented example, never installed over user data

$XDG_CONFIG_HOME/hypr/myarch.lua  # optional, owned and edited by the user
                                 # defaults to ~/.config/hypr/myarch.lua
```

The first load order would be Hyprland's built-in values, MyArch defaults,
then the optional user file. If the file does not exist, MyArch defaults should
still load. If it exists but has an error, expose the error rather than treating
it as a missing file. Reserve `Super+Ctrl` for system configuration, retain the
existing Foot, launcher, Nautilus, capture and navigation bindings, and start
Quickshell once per Hyprland session. A user can explicitly unbind an existing
shortcut before registering a replacement. Do not impose new keyboard, monitor,
focus or visual choices merely by splitting files.

An optional generated theme layer could later sit between MyArch defaults and
user overrides. This is not implemented or required for the initial split.
The current theme helper applies borders at runtime after the file loads, so it
can override a user's border choice until reload. Before claiming unconditional
user precedence, define and test how live theme changes interact with explicit
user overrides; re-executing a whole user file blindly could duplicate bindings
or startup hooks. Likewise, retain the current session-only monitor behavior in
the first increment. Persisting panel changes needs its own ownership and
precedence policy; Omarchy's separate state file is a reference, not existing
MyArch behavior.

The user file can later be split into input, monitors, bindings, appearance
and autostart if the configuration grows. Keep generated state in a distinct
project-owned location, and keep individual display IDs and personal settings
out of Git. The existing `~/.config/hypr/hyprland.lua` should not be overwritten
or automatically imported. Moving the installed entry point out of the current
experimental directory and changing the greeter are separate migrations.

## Isolated verification

The [Wayland probe](../../tests/wayland/hyprland_layers_probe.py) ran against
Hyprland 0.57.2 in a disposable nested compositor with temporary HOME and XDG
directories and inaccessible D-Bus addresses. It used a separately extracted,
signature-checked Labwc and the render node, without accessing the user's
Wayland socket or configuration. The tested synthetic files showed:

- A user `hl.config` value loaded after default and theme values won on reload.
- Registering the same key twice produced two bindings; unbinding first and
  adding a replacement produced one.
- Editing the loaded user module triggered automatic reload and the new value
  appeared. A missing optional user module left default and theme values usable.
- A later `hyprctl eval` temporarily overrode the user value; reload restored the
  file-defined value. `hyprctl configerrors` was empty at the final checkpoint.

Command: `python tests/wayland/hyprland_layers_probe.py --labwc-root
PATH_TO_EXTRACTED_LABWC`. It needs a compatible isolated Labwc tree and DRM
render node. This probe is not a physical-seat acceptance test; it does not
verify every rule, startup action, display or failure mode.

## Proposed implementation and acceptance

1. Inventory the existing installed entry point, user file, startup path,
   bindings and runtime theme/monitor consumers; retain private backups.
2. Create a reviewable loader and default file in the repository, plus a
   non-invasive user example. Preserve existing shortcuts and defaults.
3. Test clean startup with no user file, user overrides, a deliberately invalid
   file, `hl.unbind` replacement, reload and startup behavior in isolation.
4. Test the real theme and monitor integrations against the chosen precedence,
   including reload and output removal; document any intentionally session-only
   settings and limitations.
5. Prepare an atomic, reversible deployment and confirm the current greetd
   path remains usable. Preserve the original user file and document a TTY/SSH
   rollback. Check `hyprctl configerrors`, bindings and live session behavior
   before considering the migration accepted.

No specific values for input, animations, rules or monitor scaling have been
selected by this research. The plan and directory names remain proposals.
