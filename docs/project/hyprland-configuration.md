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
the example window rules. The fictitious per-device example is commented out. MyArch's
bar starts at compositor startup, not each configuration reload. The active
MyArch theme's validated border colors are restored from existing theme data
before the user layer. Changing a theme applies colors immediately at runtime;
that runtime action can temporarily supersede a user-defined border color until
reload. The theme data file is read as data, not loaded as a watched Lua module,
so changing a theme does not force a compositor reload.

## Keybindings

The [complete shortcut guide](hyprland-keybindings.md) lists the consolidated
MyArch bindings, their actions and dependencies. The repository now keeps
bindings in one MyArch module; the example window rules remain in the defaults
module. The installed files and user override can differ from the repository;
check the active round for the current deployment status. To replace a binding
in the user file, call `hl.unbind` with the exact existing key combination
before registering a new one; duplicate binds otherwise run multiple actions.
`hyprctl binds` and `hyprctl configerrors` aid inspection.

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

On the notebook, automatic selection resolves to Foot, Nautilus and Helium.
The `editor` role explicitly selects Neovim through `myarch-neovim.desktop`;
see the [Neovim guide](neovim.md). No music player default is configured.
Foot's existing configuration includes the generated MyArch color file.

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

## Apply the reviewed binding revision

A controlled reload restored the previously missing workspace and focus keys in
the active notebook session. The revised single-file installation restored the
additional distinct actions. The current revision adds directional window swaps;
the final reload registered all 61 combinations without errors or duplicates.
The [active round](current-task.md) records the verification and physical
acceptance remains pending. The [helper](../../tools/apply-hyprland-bindings.py)
checks the exact reviewed source and installed hashes, saves both binding files
under a new private `/var/backups/myarch-hyprland/bindings-*` directory, then
atomically replaces the changed MyArch module. It refuses divergence and does
not edit the user override. This revision is already installed; rerunning the
one-time helper will refuse the changed baseline. A final reload and live
binding inventory are required after future installations; success writing
files does not prove the active session loaded them.

Hyprland may reload on file replacement. A reload can restore the configured
automatic monitor scale; preserve the active scale and keep a TTY/SSH recovery
path available. The previous restoration backup is `/var/backups/myarch-hyprland/bindings-dldx_ove`;
the directional-swap installation backup is
`/var/backups/myarch-hyprland/bindings-vq8n331c`; and the descriptions added
for the live shortcuts window are backed up at
`/var/backups/myarch-hyprland/bindings-eup8er44`. Inspect `hyprctl configerrors`
and `hyprctl binds`, then physically check the shortcuts; a private nested
compositor cannot establish physical behavior.

For recovery after an interrupted deployment or failed live verification, use
the **printed backup directory** in place of `BACKUP` below. Restore both files
from it, then verify the compositor configuration. Each installation is staged
beside its target and renamed to avoid writing a partial Lua file:

```sh
backup=BACKUP
base=/usr/local/share/myarchlinux/experiments/visual/hyprland
sudo install -m 644 "$backup/defaults/bindings.lua" "$base/defaults/.bindings-restore.lua"
sudo mv -f "$base/defaults/.bindings-restore.lua" "$base/defaults/bindings.lua"
sudo install -m 644 "$backup/myarch/bindings.lua" "$base/myarch/.bindings-restore.lua"
sudo mv -f "$base/myarch/.bindings-restore.lua" "$base/myarch/bindings.lua"
```

After a forced interruption, verify both installed files against the backup;
a two-file update cannot be atomic as a pair. If configuration errors persist,
use the existing TTY/SSH recovery procedure above.

## Verification

The isolated `tests/wayland/myarch_hyprland_config.py --labwc-root
PATH_TO_EXTRACTED_LABWC` test uses a private nested compositor, temporary
HOME/XDG paths, unavailable D-Bus sockets and a stubbed startup process. It
checks supplied defaults, all requested bindings, the real Quickshell bar and
monitor surface, theme restoration, user precedence, rebinding, auto-reload,
invalid Lua reporting and recovery, and verifies the bar startup is not repeated.
`tests/test_hyprland_default_apps.py` launches private stub desktop entries to
check every automatic and explicit role, validation and missing-default errors.

The post-deployment audit found only 20 registered bindings in the notebook's
active session. After the corrected deployment and directional-swap update,
all 61 are registered;
physical keyboard acceptance remains open. Application resolution was previously
inspected without launching the owner's applications.
Selection of a music player remains open.
