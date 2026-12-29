# Package installation, removal and updates

On the installed MyArch desktop, open the central menu with
**Super+Alt+Space** and choose **Instalar → Pacotes oficiais**, **AUR** or
**Flatpak**. F8, F9 and F10 open those installers directly while the central
menu is open.
The central menu skips unavailable entries, accepts initial letters, and
uses Home and End to jump to the first and last available entries.

## Update the system

Open **Super+Alt+Space → Atualizar** or search for **Atualizar**.
The menu releases the keyboard and opens the centered Foot terminal on
its output. Selecting this action starts the update. After normal sudo
authentication it accepts the package managers' defaults, including AUR
builds without diff review. A cached sudo credential can skip the password
prompt. Use the individual package managers directly for manual review.

| Stage | Operation |
| --- | --- |
| Arch and AUR | `yay -Syu` as the desktop user with the installer's sudo wrapper. Without yay, run a full `pacman -Syu` and report the skipped AUR step. |
| Flatpak | Run `flatpak update` for the user and the default system installation separately, including runtimes. System changes can require authorization. |
| mise | Run [`mise upgrade --global --yes`](https://mise.jdx.dev/cli/upgrade.html) within configured version ranges. Look on PATH and in `~/.local/bin`. |
| Themes | Check the six [owner palettes](../themes/paired-owner-themes.md#palette-updates) and request live refresh when changed. |

The updater shares the install and removal lock. It preserves default
application associations around package transactions. Missing optional
tools are reported and skipped. Failed authentication stops the run.
Independent stages continue after a transaction error and the final status
names the failures. Review the output before pressing a key to close.
The last command output per package stage is in
`${XDG_STATE_HOME:-$HOME/.local/state}/myarchlinux/packages/update-*.log`.
Successful stages remain applied if another stage fails. Resolve any
package manager error before retrying a full upgrade. The action does
not update a Git checkout or replace the installed MyArch shell.

## Remove installed packages

Open **Super+Alt+Space → Remover → Pacotes (Arch e AUR)** or **Flatpaks**.
Both routes use the installer's search, details, multi-selection and review.
Use Tab or Ctrl+Space to mark entries and Enter to open the review. When
the plan is ready, **Remover** has focus. Enter confirms and opens the
centered, output-aware terminal. Escape returns to the list.

- **Arch and AUR.** The local pacman database supplies installed names,
  versions and details. Packages in the configured repositories are labeled
  **Repositório**. Foreign packages are labeled **AUR / local** because the
  local database alone cannot distinguish AUR builds from other sources.
  Pacman prepares the complete `-Rs` removal list, including dependencies
  that are eligible for removal. Required dependencies can block the
  review. The terminal checks the plan again before and after authentication.
  Pacman removes the reviewed package list with `-R --noconfirm` and applies
  its native dependency checks. Modified package
  configuration files eligible for backup are kept as `.pacsave` files.
  Terminal output is recorded in `remove-arch.log` under the package log
  directory. [pacman removal options](https://man.archlinux.org/man/pacman.8.en#REMOVE_OPTIONS_(APPLY_TO_-R))
- **Flatpaks.** Choose installed apps by name or ID. The list labels user
  and system installations, including separately configured system stores.
  Select from one installation per transaction. The review checks the
  exact refs and installed commits before the native removal. System
  removals can prompt through Flatpak's normal authorization. App data
  and unused runtimes are retained. A configured remote and network access
  are unnecessary. [Flatpak transactions](https://docs.flatpak.org/en/latest/libflatpak-api-reference.html#flatpak-transaction-add-uninstall)

The removal flow was informed by the Omarchy 4.6.1 installation and recovery
study supplied by the owner and checked against the Omarchy 4.6.3 source.
Omarchy starts its multi-select picker with explicitly installed packages
and uses one `pacman -Rns` transaction. Its launcher resolves a Flatpak
application and invokes the Flatpak uninstaller. MyArch confirms the exact
package list in its own installer surface, then uses the terminal for
authorization and progress. [Omarchy package removal](https://github.com/omacom/omarchy/blob/v4.6.3/bin/omarchy-pkg-remove) ·
[Omarchy launcher removal](https://github.com/omacom/omarchy/blob/v4.6.3/bin/omarchy-remove-launcher-entry)

### Browsers

Open **Instalar → Navegadores** and choose a browser. The row shows its
package source. The chosen package opens directly in the installation
terminal, which checks the target and requests sudo authorization when
needed. An already installed browser shows its installed version and skips
authentication. Use **Pacotes oficiais** or **AUR** for package details,
transaction review and AUR recipes.

| Browser | Package |
| --- | --- |
| Chromium | `extra/chromium` |
| Firefox | `extra/firefox` |
| Brave | `aur/brave-bin` |
| Google Chrome | `aur/google-chrome` |
| Helium | `aur/helium-browser-bin` |

Choose the browser for links and HTML under **Configuração → Aplicativos padrão**.
The installer keeps the existing handlers for these supported desktop roles
if a newly registered association would replace a previous fallback.
An explicit preference is respected, including a preference for an app
that becomes available during installation. Where no handler existed,
the desktop can still offer its automatic fallback.
[Default application specification](https://specifications.freedesktop.org/mime-apps/latest/default.html)
[Browser palette integration](../themes/browser-integration.md)

### Text editors

Open **Instalar → Editores de texto** and choose an editor. The terminal
lists the exact package and uses the same direct installation flow as the
browser menu. An installed editor shows its version in the terminal.

| Editor | Package |
| --- | --- |
| Visual Studio Code, Microsoft build | `aur/visual-studio-code-bin` |
| VSCodium | `aur/vscodium-bin` |
| Neovim | `extra/neovim` |
| Zed | `extra/zed` |
| Code - OSS, Arch build | `extra/code` |
| Helix | `extra/helix` |

Choose the desktop editor role in [Default applications](../../../project/hyprland/applications.md).
See the [MyArch editor palette guide](../themes/editor-integration.md) for
theme selection and refresh behavior in each editor.
[ArchWiki on Code distributions](https://wiki.archlinux.org/title/Visual_Studio_Code) ·
[VSCodium on Arch](https://github.com/VSCodium/vscodium#install-on-arch-linux)

### Installer keyboard controls

Use Up and Down to select, Page Up and Page Down to move by a page, and
Ctrl+Home or Ctrl+End to jump to the ends of the results. Tab or Ctrl+Space
marks packages. Enter reviews the marked packages or the highlighted
package. Enter again starts installation. F6 or Ctrl+D switches keyboard
navigation between results and details. Alt+J and Alt+K scroll details
directly, and Ctrl+L returns to search and selects its text. Alt+B or the
**PKGBUILD** button reads the selected AUR recipe. Escape goes back from
details, recipe and review, and closes the window from search. Ctrl+R retries
a failed lookup.

The layout follows the owner's sharp and rounded comparison. Frame and
control geometry adapt to the compositor's effective radius, and colors
come from the current MyArch theme. The detail pane shows package identity,
installed version, metadata and dependencies. The review labels selected
packages and resolved dependencies and displays the binary download estimate.
The window displays up to 250 matches. Exact names and prefixes rank first.
The selected result retains its position when the local catalog refreshes.
The active list or detail view has an accent indicator.

### Installer refinement

The laboratory preview gives the source its own heading, leaves the framed
search at full width and places the controls below the results. The current
row has a marker, and each checked box identifies a target included in the
review. Narrow windows switch between the list and details with a labeled
button. AUR recipe inspection remains available by keyboard and pointer.

Review spans the window and hides the search and results. Conflicts and
unavailable tools appear before the operation list. Each operation names its
source and identifies a selected target, dependency or Flatpak runtime. Escape
or **Voltar** restores search focus and preserves the query and marks. The
standalone preview opens the same review step with sample rows and an inert
final confirmation.

[Official search and compact AUR review](refinement.png) ·
[Compact PKGBUILD preview](recipe-refinement.png)

### Live sources and installation

- **Official packages.** The shell consults the configured local pacman
  indexes and keeps each target's `repository/name` identity. The terminal
  recalculates the reviewed list before running pacman with
  `--needed --noconfirm`. Pacman owns resolution, file checks and hooks.
  The installer uses the existing indexes and normal signature policy.
  [pacman manual](https://man.archlinux.org/man/pacman.8.en)
- **AUR.** Browse names, descriptions and package metadata from a local copy
  of the official extended metadata archive. The first refresh runs in the
  background and live RPC serves searches while it finishes. Short cold
  queries use the name lookup. The index refreshes on open when six hours
  old. A failed refresh keeps the last complete copy usable offline.
  The local database is in `$XDG_CACHE_HOME/myarchlinux/packages/`, with
  `~/.cache` as the default.
  [Official archive announcement](https://lists.archlinux.org/pipermail/aur-general/2021-November/036659.html)
- **AUR installation.** The PKGBUILD view and review query the current AUR
  source. Yay resolves and builds the selected packages under the desktop
  user with `--noconfirm`. A detected installed conflict involving a
  selected package blocks the automated operation on either route. Recipe
  inspection and installation require network access.
  [AUR RPC](https://wiki.archlinux.org/title/Aurweb_RPC_interface) · [yay manual](https://jguer.github.io/yay/man.html)
- **Flatpak.** Browse applications from enabled, enumerable user remotes by
  displayed name, application ID or description. If no source is available,
  **Adicionar Flathub** adds the official signed remote to the user account.
  Flatpak's local catalog opens first and stale AppStream metadata refreshes
  in the background. The details show the source, branch, runtime and
  selected categories of declared sandbox permissions. The review lists the
  exact application and runtime operations with an upper-bound download
  size. Native libflatpak re-resolves the refs and commits before applying
  the review to the user installation without sudo. A changed plan requires
  a new review. The transaction rejects implicit remote additions and removals.
  This route uses Flatpak 1.18 or later and Arch's `python-gobject`.
  [Flatpak commands](https://docs.flatpak.org/en/latest/flatpak-command-reference.html) ·
  [libflatpak transactions](https://docs.flatpak.org/en/latest/libflatpak-api-reference.html) ·
  [Flathub setup for Arch](https://flathub.org/en/setup/Arch)
- **Terminal.** A dedicated Foot window opens centered and floating on the
  menu's output. It uses the compositor's current resolution, scale,
  rotation and reserved edges to compute logical dimensions. The maximum
  is 900 × 480 logical px, with a smaller rectangle on compact outputs.
  Package search keeps its GUI review. Curated apps open the terminal on
  selection. Sudo authenticates once when needed. Yay's later sudo calls
  validate or use the credential without prompting. The terminal checks
  requested names in the installed database. After the result, press any key
  to close the window. Reopen the installer to refresh installed
  versions. Transaction output is in `$XDG_STATE_HOME/myarchlinux/packages/`
  under `official.log` or `aur.log`. The default state directory is
  `~/.local/state`. [Hyprland dispatch rules](https://wiki.hypr.land/configuring/core/dispatchers/#executing-with-rules)
- **Terminal colors.** The installer uses Foot's active ANSI palette. Blue
  highlights the heading and progress, green marks verified success, red
  shows failure, amber marks interruption, and cyan highlights **Pressione
  qualquer tecla para fechar…**. Pacman and yay receive the
  explicit color option so their formatting can reach the window through
  the output pipe. Redirected output, a dumb terminal or `NO_COLOR` disable
  the installer colors. The recorded transaction log strips ANSI color
  and cursor sequences, including sequences split across reads.
  [pacman color option](https://man.archlinux.org/man/pacman.8.en#OPTIONS) · [Foot ANSI palette](https://man.archlinux.org/man/foot.ini.5.en#SECTION:_colors)

### Omarchy reference

The v4.6.1 menu routes both package selectors to terminals with a dedicated
app ID. The selectors use fzf to choose names and preview package information.
After selection they authenticate using `sudo -v` with a periodic refresh,
then call pacman or yay with `--noconfirm`. The AUR command qualifies its
targets with `aur/`. MyArch provides its own QML picker, review and launch
rules, and puts native transaction output in a temporary terminal.
[Menu](https://github.com/omacom/omarchy/blob/v4.6.1/default/omarchy/omarchy-menu.jsonc#L255) ·
[Official packages](https://github.com/omacom/omarchy/blob/v4.6.1/bin/omarchy-pkg-install#L15-L23) ·
[AUR](https://github.com/omacom/omarchy/blob/v4.6.1/bin/omarchy-pkg-aur-install#L16-L25) ·
[Sudo refresh](https://github.com/omacom/omarchy/blob/v4.6.1/bin/omarchy-sudo-keepalive#L5-L9)

### Fixture preview

Run `./experiments/visual/straight-bar/run.sh` from the repository root.
The standalone preview uses fixture data and simulated package operations.

| Surface | Open | Capture |
| --- | --- | --- |
| Official packages | `F8` or **Instalar → Pacotes oficiais** | [Official packages](official-packages.png) |
| AUR | `F9` or **Instalar → AUR** | [AUR with marked entry and warning](aur.png) · [Compact](aur-compact.png) |
| Flatpak | `F10` or **Instalar → Flatpak** | [Flatpak](flatpak.png) |
| Remove packages | **Remover → Pacotes (Arch e AUR)** | Installed repository and foreign package samples |
| Remove Flatpaks | **Remover → Flatpaks** | User and system installation samples |
| Browsers | **Instalar → Navegadores** | Five package shortcuts with a simulated terminal handoff |
| Text editors | **Instalar → Editores de texto** | Six package shortcuts with a simulated terminal handoff |
| Arch menu | Arch mark or `F11` | [Main menu](arch-window.png) · [Install submenu](arch-install.png) · [Compact submenu](arch-install-compact.png) |

[Owner's installer sketches](../README.md#application-and-package-installer)

## Arch menu

The centered window uses a short list of icon-led categories. **Instalar**
and **Remover** open the package routes. **Acionar**, **Configuração** and **Sistema**
group the other surfaces. Use Up and Down to
select, Right or Enter to enter a category, and Left or Escape to go back.
Escape from the root closes the window.

The owner's local Omarchy screenshot informed the hierarchy and navigation.
The labels, category layout, colors and typography follow MyArch's design.
