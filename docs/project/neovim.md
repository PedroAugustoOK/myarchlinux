# Neovim IDE and MyArch themes

## ThinkPad console migration

The [first graphical login](../audits/2026-12-16-thinkpad-graphical-login.md)
uses a small development profile on Arch Neovim 0.13.0. It installs
[minimal.lua](../../config/nvim/minimal.lua) as `~/.config/nvim/init.lua`
alongside `colors/myarch.lua` and `lua/myarch/theme.lua` from the same
configuration tree. The theme watches the active palette. Native Neovim
LSP starts the installed Qt 6 qmlls for QML files. A temporary profile
test verifies server initialization, file type and colorscheme.
Super+Shift+N resolves the MyArch editor desktop entry in Foot.

The [ThinkPad repairs](../audits/2026-12-16-thinkpad-migration-repairs.md#appearance-and-development)
subsequently restored the full LazyVim setup from the earlier notebook.
The minimal profile and original data remain in the private backup.
After staging a restore, compare actual plugin commits with the repository
lockfile and check the installed Tree-sitter query links for temporary
paths. Verify QML and Python clients in the final profile.

## Choice and sources

The owner requested a themed IDE and supplied `NEOVIM_OMARCHY.md` in Downloads
(SHA-256 `a87bffc03f7fec7c7ae70228a07da200ba4e6d5a13bc52aa392ae7732df6e9ea`).
It describes LazyVim, lazy.nvim, Neo-tree and language tools in an Omarchy
installation. MyArch uses [LazyVim](https://www.lazyvim.org/) with Neo-tree,
not Omarchy's machine-specific paths or restoration scripts. LazyVim includes
completion, diagnostics, search, Git indicators and language-server integration;
additional language tools still need to be installed and configured where noted.

The [versioned baseline](../../config/nvim/) adapts the Apache-2.0
[LazyVim starter](https://github.com/LazyVim/starter) at
`803bc181d7c0d6d5eeba9274d9be49b287294d99`. Its license and attribution
are retained with the configuration. `lazy-lock.json` records plugin revisions;
for this deployment LazyVim was at `855de2264b7522ee0946c75127acc2ddca674e1b`.
Plugins and their licenses are installed separately by lazy.nvim. Fresh plugin
installation and updating require network access; plugins may download or build
native components and Tree-sitter parsers. Review updates before applying them.

## Using it

`Super+Shift+N` opens the selected editor in the selected terminal, currently
Neovim in Foot. In a terminal, run `nvim` or `nvim path/to/file`. LazyVim's
leader key is Space; press it and pause to see available commands. Useful
normal-mode bindings include:

| Keys | Action |
| --- | --- |
| Space e | Toggle the Neo-tree file explorer |
| Space f f | Find a file |
| Space s g | Search project contents |
| Space c f | Format the current buffer |
| g d / K | Go to definition / show information, when supported by the language server |
| Space l | Open the lazy.nvim plugin manager |
| Space c v | Select a Python virtual environment |
| Space d b / Space d c | Toggle a breakpoint / start or continue debugging |
| Space d O / Space d i | Step over / step into while debugging |
| Space o o / Space o w | Choose a task / toggle the task list |

Automatic formatting on save is disabled; explicit formatting is available.
Lua uses Arch's `lua-language-server` and `stylua`. The Python extra adds
Pyright for type analysis and navigation, Ruff for diagnostics and formatting,
and virtual-environment selection. JSON and YAML extras add language servers
and SchemaStore; the YAML server's telemetry is disabled in the upstream extra.
Some schemas may be downloaded when relevant files are opened. The DAP core
extra adds a debugger interface, and the Python extra connects it to Arch's
`debugpy-adapter`. Debugging other languages needs a language-specific adapter.
Overseer provides a task runner; available tasks depend on the project and run
only when selected. LazyVim's existing search, completion, diagnostics and Git
indicators were already enabled.

QML files use the Qt 6 language server supplied by `qt6-declarative`; on Arch it
lives at `/usr/lib/qt6/bin/qmlls`. The `-E` option respects `QML_IMPORT_PATH`,
and `--no-cmake-calls` avoids automatic CMake rebuilds. Some QML projects need
project-specific import or build configuration in `.qmlls.ini`; Quickshell or
custom module resolution is not guaranteed for every project. Shell files can
be formatted explicitly with Arch's `shfmt`.

These choices follow the official [Python](https://www.lazyvim.org/extras/lang/python),
[JSON](https://www.lazyvim.org/extras/lang/json),
[YAML](https://www.lazyvim.org/extras/lang/yaml),
[DAP](https://www.lazyvim.org/extras/dap/core), and
[Overseer](https://www.lazyvim.org/extras/editor/overseer) extras, and Qt's
[QML language-server documentation](https://doc.qt.io/qt-6/qtqml-tooling-qmlls.html).
Other languages do not automatically acquire a configured language server,
formatter or debugger. The `:LazyExtras` and `:Mason` interfaces can help add
them; review external downloads. Open a new Neovim instance to pick up the
installed extras. Physical appearance and interaction still need owner acceptance.

## Palette integration

`colors/myarch.lua` reads the validated semantic palette from
`$XDG_CONFIG_HOME/myarchlinux/theme-colors.json`, falling back to the existing
four-color `terminal-colors.json` and then dark Lavender if necessary. The
helper publishes both files atomically per file. Syntax, diagnostic and surface
colors use the extended palette when available. A directory watcher
reapplies the color scheme after a palette replacement, including in a running
Neovim. If the user chooses a different Neovim color scheme, MyArch does not
force it back. The MyArch scheme derives Neovim's light or dark background from
the actual frame color, and adjusts syntax and diagnostic inks toward the
theme foreground when needed against the normal, current-line and selected
surfaces. The source palettes stay unchanged. Six-theme checks cover semantic
highlights and live palette replacement; a private LazyVim startup also sampled
editor, completion, diagnostic and plugin highlights. Physical review and
complete plugin-surface coverage remain open. A Neovim instance that was already
running when the theme code itself was installed needs restarting to load it;
subsequent palette changes update that running instance automatically.

## Installed state and verification

The notebook has Arch packages `neovim 0.13.0-1`, `ripgrep 16.0.0-1`,
`fd 10.5.2-1`, `fzf 0.75.0-1`, `tree-sitter-cli 0.26.9-1`,
`lua-language-server 3.19.2-1`, `stylua 2.6.0-1` and
`ttf-jetbrains-mono-nerd 3.5.1-2`. IDE extras added `pyright 1.1.412-1`,
`ruff 0.17.7-1`, `python-debugpy 1.8.22-1`,
`vscode-json-languageserver 1.136.0-1`, `yaml-language-server 1.24.0-1`,
`shfmt 3.14.1-1` and their Arch dependencies. Qt's existing
`qt6-declarative 6.12.1-1` supplies `qmlls`. Fontconfig selected a Nerd Font fallback
for sampled icon glyphs; the physical terminal display remains to be checked.
Other package dependencies and plugin data were installed normally. The
configuration was copied to `~/.config/nvim`; it is user-editable and is not a
symlink, so future repository updates do not overwrite personal edits. The
plugin data is under `~/.local/share/nvim`. The user's existing state directory
was preserved. The `editor` field in `~/.config/myarchlinux/default-apps.json`
now selects `myarch-neovim.desktop`, which uses `xdg-terminal-exec`; all other
fields were preserved. The desktop entry is hidden from menus to avoid a
second Neovim launcher; the Arch package provides the visible entry. The XDG
`text/plain` query also resolved to the MyArch entry after registration, without
editing the user's MIME defaults explicitly.

A private XDG profile installed and restored the locked plugins and verified an atomic theme
switch in one running Neovim process, Lua LSP attachment, a real stylua buffer
format, Neo-tree, the search picker and completion plugin loading. The
project's theme test additionally covers an invalid palette and a user-selected
alternate scheme; the application test checks the real desktop entry with a
stub terminal. The installed profile started with `myarch`, attached the Lua
server and loaded its Lua parser; all 33 installed plugin revisions matched the
lockfile. The installed launcher resolves the editor to `xdg-terminal-exec nvim`
and the terminal selector to Foot. A later private-profile test attached Pyright, Ruff, JSON, YAML and QML servers,
requested a Python definition and QML document symbols, formatted Python and
shell buffers, exercised successful and failed Overseer tasks, and stopped and
continued a Python debug session at a breakpoint. The installed profile also
attached Python and QML servers; all 42 plugin revisions match the lockfile.
No physical shortcut, visual acceptance or interactive completion candidate
selection was performed.

## Changes and recovery

Customize `~/.config/nvim/lua/config/` and `~/.config/nvim/lua/plugins/`.
Compare the installed files with the repository before copying future changes;
never replace personal edits blindly. `:Lazy restore` restores revisions from
the installed lockfile; `:Lazy update` updates plugins and changes that file.
Parsers and plugin binaries are additional downloads and are not fully pinned by
that lockfile.

To switch editors, edit only the `editor` key in the default-apps JSON to
another installed desktop ID, or set it to `null` to use the XDG text default.
The original JSON is backed up privately at
`~/.local/state/myarchlinux/backups/default-apps.before-neovim.json`; inspect it
and merge deliberately rather than replacing later changes. To disable this
Neovim configuration, close Neovim and rename `~/.config/nvim` to a safe backup
name. Preserve `~/.local/share/nvim` and the state and cache directories until
any personal data and remaining consumers have been reviewed. The installed
`~/.local/share/applications/myarch-neovim.desktop` can be removed after changing
the editor selection; refresh the desktop database if needed. Package removal
is not required for rollback.

For the IDE extras update, the prior three configuration files were saved at
`~/.local/state/myarchlinux/backups/nvim-before-ide-extras/`. To roll back,
first close Neovim and compare those files with the current user configuration;
merge the previous extras and plugin settings without discarding later user
edits. Review dependencies and remaining consumers before removing plugin data
or Arch packages. Extra plugins and parsers are kept in the normal Neovim data
directory and do not need to be deleted for rollback.
