# Replaceable applications

The bindings invoke [launch_default.py](../../../experiments/visual/hyprland/launch_default.py)
with a role, not an application command. The editable file
`$XDG_CONFIG_HOME/myarchlinux/default-apps.json` defaults to
`~/.config/myarchlinux/default-apps.json` and was created without overwriting
existing user data. The [example](../../../experiments/visual/hyprland/default-apps.example.json)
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

At the previous notebook check, automatic selection resolves to Foot, Nautilus and Helium.
The `editor` role explicitly selects Neovim through `myarch-neovim.desktop`;
see the [Neovim guide](../neovim.md). No music player default is configured.
Foot's existing configuration includes the generated MyArch color file.

For the `files` role, the launcher uses a desktop entry's `new-window` or
`NewWindow` action when offered. This requests a new window even if a
D-Bus-activated Nautilus is already running. If the selected file manager has
no matching action, normal desktop activation is retained and a new window is
not guaranteed. Desktop actions do not report window creation synchronously.
The private Nautilus test opened two additional windows through two requests.

The future menu should preserve other keys, write the user JSON atomically and
store desktop entry IDs or null. Changing a role here affects MyArch launches.
The underlying MIME associations remain separate.
