# Editor palette integration

Changing theme in **Aparência** updates the MyArch editor themes. The theme
publisher uses the active semantic colors for the editor surface, sidebar,
selection, diagnostics and syntax. Integrated terminals in the graphical
editors receive the palette's ANSI colors when available. The generators
keep the selected palette's frame and selection colors and adjust syntax
ink against the editor surfaces for readability.

| Editor | Enable MyArch | After a palette change |
| --- | --- | --- |
| VS Code, VSCodium and Code - OSS | Select **MyArch** in **Preferences: Color Theme** if the profile has a different choice. | An open window refreshes its MyArch colors. **Developer: Reload Window** also reloads the palette. |
| Zed | Select **MyArch** with **theme selector: toggle** if the profile has a different choice. | The open editor refreshes automatically. |
| Helix | Set `theme = "myarch"` at the top of `config.toml`. | The next launch uses the new colors. In an open session use `:config-reload`, or run `:theme myarch` to reload only the theme. |
| Neovim | Select the existing `myarch` colorscheme. | The palette watcher updates the running editor. |

[VS Code themes](https://code.visualstudio.com/api/extension-guides/color-theme) ·
[Zed themes](https://zed.dev/docs/themes) ·
[Helix themes](https://docs.helix-editor.com/themes.html) ·
[Neovim integration](../../../project/neovim.md#palette-integration)

The local VS Code theme extension provides **MyArch** and **MyArch Light**
with dark and light base styles. Both pick up the active palette. Profiles
that use the editor's system appearance detection can select **MyArch** for
the preferred dark theme and **MyArch Light** for the preferred light theme.
The extension supplies **MyArch** as the default where a profile has no
explicit theme choice. Zed and Helix receive a minimal MyArch selection
only when their settings file is absent. Existing settings files are kept.

## Paths and recovery

- Native VS Code reads `~/.vscode/extensions`. The native Code - OSS and
  VSCodium builds from the installation menu share `~/.vscode-oss/extensions`.
  The extension identity is `myarchlinux.system-palette`. Fresh default
  profiles discover it at startup. When a default profile has an existing
  extension registry, MyArch uses the editor's own command line to register
  a local, data-only VSIX. Reapply the current theme after installing the
  editor if an existing profile hasn't picked it up. Custom extension
  directories and named profiles use their own extension setup.
- Zed reads `${XDG_CONFIG_HOME:-$HOME/.config}/zed/themes/myarch.json` and
  Helix reads `${XDG_CONFIG_HOME:-$HOME/.config}/helix/themes/myarch.toml`.
  The publisher writes only after the desktop accepts a palette. Generated
  files carry a MyArch marker and the adapter reports conflicts with files
  it cannot replace.
- To stop publishing these editor themes, set `"editors": false` in
  `${XDG_CONFIG_HOME:-$HOME/.config}/myarchlinux/theme-integrations.json`
  while preserving the other keys. Select a different theme in the editor
  to leave MyArch. The editor itself can uninstall the Code-family extension
  once publication is disabled. See the active round for runtime rollback.

[Editor theme renderer](../../../../experiments/visual/straight-bar/editor_theme.py) ·
[Local VSIX installation](https://code.visualstudio.com/docs/configure/extensions/extension-marketplace#_install-from-a-vsix)
