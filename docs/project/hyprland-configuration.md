# MyArch Hyprland configuration

The installed MyArch session keeps the existing greetd entry point and loads
[its layered Lua configuration](../../experiments/visual/hyprland/hyprland.lua):

1. Eight [versioned default modules](../../experiments/visual/hyprland/defaults/)
   derived from the owner's `MyArchHypr.zip` and the Hyprland example.
2. [MyArch theme, bindings and startup](../../experiments/visual/hyprland/myarch/).
3. `$XDG_CONFIG_HOME/hypr/myarch.lua`, defaulting to `~/.config/hypr/myarch.lua`,
   if present. This file belongs to the user and loads last.

The archive SHA-256, license and adaptations are recorded with the defaults.
The existing `~/.config/hypr/hyprland.lua` remains untouched and is not loaded
by the MyArch greetd entry point. The user override was created from the
[comment-only example](../../experiments/visual/hyprland/user.example.lua)
without overwriting an existing file. A missing file leaves defaults usable;
an invalid existing file reports a Hyprland configuration error.

The supplied defaults use Dwindle, five-pixel inner gaps, 20-pixel outer gaps,
10-pixel rounding, an automatic monitor rule, input defaults, animations and
example bindings. The fictitious per-device example is commented out. MyArch's
bar starts at compositor startup, not each configuration reload. The active
MyArch theme's validated border colors are restored from existing theme data
before the user layer. Changing a theme applies colors immediately at runtime;
that runtime action can temporarily supersede a user-defined border color until
reload. The theme data file is read as data, not loaded as a watched Lua module,
so changing a theme does not force a compositor reload.

## Keybindings

| Shortcut | MyArch action |
| --- | --- |
| Super+Enter | Default terminal |
| Super+W | Close the active window |
| Super+Shift+F | Default file manager |
| Super+Shift+B | Default browser |
| Super+Shift+M | Default music player |
| Super+Shift+N | Default text editor |
| Super+F | Toggle fullscreen |
| Super+T | Toggle floating |
| Super+Space | Application launcher |
| Super+Ctrl+T | Theme selector |
| Super+Ctrl+Space | Wallpaper selector |
| Print / Alt+Print | Screenshot / screen recording |
| Super+Shift+Escape | Exit the session |

The supplied Hyprland example's other bindings remain available, including its
workspace and media-key bindings. `playerctl` 2.4.1-5 was installed for the
example's media controls; it is a controller, not a selected music player. To
replace a binding in the user file, call `hl.unbind` with the exact existing
key combination before registering a new one; duplicate binds otherwise run
multiple actions. `hyprctl binds` and `hyprctl configerrors` aid inspection.

## Replaceable applications

The bindings invoke [launch_default.py](../../experiments/visual/hyprland/launch_default.py)
with a role, not an application command. The editable file
`$XDG_CONFIG_HOME/myarchlinux/default-apps.json` defaults to
`~/.config/myarchlinux/default-apps.json` and was created without overwriting
existing user data. The [example](../../experiments/visual/hyprland/default-apps.example.json)
uses `null` for automatic selection. A future Quickshell settings window can
read and update this same JSON object; it is not implemented yet.

| JSON key | `null` behavior |
| --- | --- |
| `terminal` | `xdg-terminal-exec`, respecting the user's terminal list |
| `files` | Default `inode/directory` desktop application |
| `browser` | Default `x-scheme-handler/https` desktop application |
| `music` | Default `audio/mpeg` desktop application |
| `editor` | Default `text/plain` desktop application |

To choose a specific application, set the role to its installed desktop entry
ID, such as `"browser": "helium.desktop"`. Unknown keys are ignored for
forward compatibility. Choices are read on every launch and do not require a
Hyprland reload. Explicit invalid or missing entries report an error instead of
silently launching another application. The helper uses desktop entry APIs,
not shell evaluation. A missing default is reported to stderr and, when
available, through `notify-send`.

On the notebook, automatic selection currently resolves to Foot, Nautilus and
Helium. No music or text editor default is configured, so those two shortcuts
report that the user must select an application. Installing a player or editor
and choosing one are separate decisions. Foot's existing configuration includes
the generated MyArch color file.

## Monitors and recovery

The supplied monitor fallback uses `scale = "auto"`. When first deployed it
changed the notebook's output from 100% to 150%; the previous 100% was restored
for the active session using `hyprctl`. This restoration is not persistent:
Hyprland reload or a new session again applies the supplied automatic rule.
The monitor UI also changes scale only for the current session. For a persistent
personal scale, add a monitor rule for the intended output to the user file;
use `hyprctl monitors all` to inspect available outputs and modes. Avoid putting
machine identifiers in the versioned defaults.

A private pre-deployment copy of the installed entry point, the prior user
Hyprland file and monitor/binding snapshots is stored under
`~/.local/state/myarchlinux/hyprland-backups/before-layered-2l7dzqdp/` on this
notebook. The dumps may contain machine-specific data and must not be committed.
To restore the prior MyArch entry point from a TTY or SSH session:

```sh
backup="$HOME/.local/state/myarchlinux/hyprland-backups/before-layered-2l7dzqdp"
sudo install -m 644 "$backup/hyprland.lua" /usr/local/share/myarchlinux/experiments/visual/hyprland/hyprland.lua
```

Hyprland may reload automatically when that file changes. The additional
modules and user files remain intact; the old entry point does not load them.
Do not overwrite the user's unrelated `~/.config/hypr/hyprland.lua`.

## Verification

The isolated `tests/wayland/myarch_hyprland_config.py --labwc-root
PATH_TO_EXTRACTED_LABWC` test uses a private nested compositor, temporary
HOME/XDG paths, unavailable D-Bus sockets and a stubbed startup process. It
checks supplied defaults, all requested bindings, the real Quickshell bar and
monitor surface, theme restoration, user precedence, rebinding, auto-reload,
invalid Lua reporting and recovery, and verifies the bar startup is not repeated.
`tests/test_hyprland_default_apps.py` launches private stub desktop entries to
check every automatic and explicit role, validation and missing-default errors.

The notebook's deployed files match the tested source, `hyprctl configerrors`
is empty, and each requested binding was observed exactly once. Application
resolution was inspected without launching the owner's applications. Physical
keyboard acceptance and selection of the missing music/editor apps remain open.
