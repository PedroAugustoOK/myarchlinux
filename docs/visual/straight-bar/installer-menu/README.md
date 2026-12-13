# Package installer and Arch menu

On the installed MyArch desktop, open the central menu with
**Super+Alt+Space** and choose **Instalar → Pacotes oficiais** or **Instalar → AUR**.
F8 and F9 open the two installers directly while the central menu is open.
The central menu skips unavailable entries, accepts initial letters, and
uses Home and End to jump to the first and last available entries.

Use Up and Down to select and Tab or Ctrl+Space to mark several packages.
Enter reviews the marked packages or the highlighted package. Enter again
starts installation. Escape goes back from the review or recipe and closes
the window from search. Alt+J and Alt+K scroll metadata. Alt+B or the
**PKGBUILD** button reads the selected AUR recipe. Ctrl+D toggles the compact
results and details views.

The layout follows the owner's sharp and rounded comparison. Frame and
control geometry adapt to the compositor's effective radius, and colors
come from the current MyArch theme. The detail pane shows package identity,
installed version, metadata and dependencies. The review labels selected
packages and resolved dependencies and displays the binary download estimate.
The window displays up to 250 matches. Official results prioritize exact
names and prefixes. AUR search cancels obsolete requests as the query changes.

### Live sources and installation

- **Official packages.** The shell consults the configured local pacman
  indexes and keeps each target's `repository/name` identity. The terminal
  recalculates the reviewed list before running pacman with
  `--needed --noconfirm`. Pacman owns resolution, file checks and hooks.
  The installer uses the existing indexes and normal signature policy.
  [pacman manual](https://man.archlinux.org/man/pacman.8.en)
- **AUR.** Search sends queries of two or more characters to the official
  RPC. Selecting a result loads its dependencies and community metadata.
  Alt+B reads the official PKGBUILD as text. The review lists the selected
  source packages. Yay resolves and builds them under the desktop user with
  `--noconfirm`. A detected installed conflict involving a selected
  package blocks the automated operation on either route. AUR search and
  recipe inspection need network access, and installation needs yay.
  [AUR RPC](https://wiki.archlinux.org/title/Aurweb_RPC_interface) · [yay manual](https://jguer.github.io/yay/man.html)
- **Terminal.** A dedicated Foot window opens centered and floating with the
  installer dimensions on its output. The GUI confirmation precedes the
  terminal. Sudo authenticates once when needed. Yay's later sudo calls
  validate or use the credential without prompting. The terminal checks
  requested names in the installed database and closes after two seconds
  on success or seven on error. Reopen the installer to refresh installed
  versions. Transaction output is in `$XDG_STATE_HOME/myarchlinux/packages/`
  under `official.log` or `aur.log`. The default state directory is
  `~/.local/state`. [Hyprland dispatch rules](https://wiki.hypr.land/configuring/core/dispatchers/#executing-with-rules)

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
All three routes in that standalone preview use fixture data and simulated
installation effects.

| Surface | Open | Capture |
| --- | --- | --- |
| Official packages | `F8` or **Instalar → Pacotes oficiais** | [Official packages](official-packages.png) |
| AUR | `F9` or **Instalar → AUR** | [AUR with marked entry and warning](aur.png) · [Compact](aur-compact.png) |
| Flatpak | `F10` or **Instalar → Flatpak** | [Flatpak](flatpak.png) |
| Arch menu | Arch mark or `F11` | [Main menu](arch-window.png) · [Install submenu](arch-install.png) · [Compact submenu](arch-install-compact.png) |

[Owner's installer sketches](../README.md#application-and-package-installer)

## Arch menu

The centered window uses a short list of icon-led categories. **Instalar**
opens the package routes. **Acionar**, **Configuração** and **Sistema**
group the other surfaces. Use Up and Down to
select, Right or Enter to enter a category, and Left or Escape to go back.
Escape from the root closes the window.

The owner's local Omarchy screenshot informed the hierarchy and navigation.
The labels, category layout, colors and typography follow MyArch's design.
