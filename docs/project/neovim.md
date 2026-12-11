# Neovim IDE and MyArch themes

## Choice and sources

The owner requested a themed IDE and supplied `NEOVIM_OMARCHY.md` in Downloads
(SHA-256 `a87bffc03f7fec7c7ae70228a07da200ba4e6d5a13bc52aa392ae7732df6e9ea`).
It describes LazyVim, lazy.nvim, Neo-tree and language tools in an Omarchy
installation. MyArch uses [LazyVim](https://www.lazyvim.org/) with Neo-tree,
not Omarchy's machine-specific paths or restoration scripts. LazyVim includes
completion, diagnostics, search, Git indicators and language-server integration;
individual language tools still need to be installed and configured.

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

Automatic formatting on save is disabled; explicit formatting is available.
Lua uses Arch's `lua-language-server` and `stylua` rather than silently
installing copies through Mason. Other languages do not automatically acquire
a fully configured language server or formatter. The built-in `:LazyExtras`
interface and `:Mason` can help configure additional languages; consult their
upstream documentation and review external downloads. The editor is keyboard
focused and the notebook's physical appearance and interaction still need owner
acceptance.

## Palette integration

`colors/myarch.lua` reads the four validated colors from
`$XDG_CONFIG_HOME/myarchlinux/terminal-colors.json` (normally under
`~/.config`). This is the existing palette written atomically by MyArch's theme
helper for Foot. It derives syntax, diagnostic and interface colors and uses a
dark Lavender fallback if the palette is absent or invalid. A directory watcher
reapplies the color scheme after a palette replacement, including in a running
Neovim. If the user chooses a different Neovim color scheme, MyArch does not
force it back. A separate visual review of each palette and plugin surface has
not yet been performed.

## Installed state and verification

The notebook has Arch packages `neovim 0.13.0-1`, `ripgrep 16.0.0-1`,
`fd 10.5.2-1`, `fzf 0.75.0-1`, `tree-sitter-cli 0.26.9-1`,
`lua-language-server 3.19.2-1`, `stylua 2.6.0-1` and
`ttf-jetbrains-mono-nerd 3.5.1-2`. Fontconfig selected a Nerd Font fallback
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
server and loaded its Lua parser; all 33 installed plugin revisions matched the lockfile; the installed launcher resolves the editor to
`xdg-terminal-exec nvim` and the terminal selector to Foot. No physical shortcut,
visual acceptance or interactive completion candidate selection was performed.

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
