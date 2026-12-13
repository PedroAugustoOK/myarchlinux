# Package installer and Arch menu

On the installed MyArch desktop, open the central menu with
**Super+Alt+Space** and choose **Instalar → Pacotes oficiais** or **Instalar → AUR**.
Use Up and Down to select, Tab or Ctrl+Space to mark, and Enter to review the
marked packages. Enter again opens the configured terminal for confirmation.
Escape goes back from the review and closes the window from search.
Alt+J and Alt+K scroll metadata. Alt+B loads the selected AUR recipe as text.
Ctrl+D toggles the compact results and details views.

The layout follows the owner's sharp and rounded comparison. Frame and
control geometry adapt to the compositor's effective radius, and colors
come from the current MyArch theme. The window shows up to 250 matches at
once. Refine broad searches to find other entries.

### Live sources and installation

- **Official packages.** The shell queries the configured local pacman
  indexes, including their repository order and installed versions. Each
  selected target retains its `repository/name` identity. The preview lists
  the packages resolved by pacman in print mode. The terminal recalculates
  that list before handing over to interactive pacman. Actual provider and
  conflict questions, file checks and hooks belong to the native transaction.
  The installer uses the existing indexes and normal authentication.
  [pacman manual](https://man.archlinux.org/man/pacman.8.en)
- **AUR.** Search sends queries of two or more characters to the official
  AUR RPC. Selecting a result loads its dependencies and community metadata.
  The warning checks declared conflicts against installed ALPM capabilities.
  Alt+B reads the official PKGBUILD as plain text. The review lists the
  selected source packages. Interactive yay resolves build dependencies,
  presents recipe changes and handles installation. AUR search and recipe
  inspection need network access, and installation needs yay.
  [AUR RPC reference](https://wiki.archlinux.org/title/Aurweb_RPC_interface)
- The terminal opens via `xdg-terminal-exec` and remains available to read the
  result. Reopen the panel to refresh installed versions. The terminal owns
  the operation independently of the shell and verifies requested names in
  pacman's installed database afterward.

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
opens the three installer routes. **Ferramentas**, **Conexões e dispositivos**
and **Sistema** group the existing preview windows. Use Up and Down to
select, Right or Enter to enter a category, and Left or Escape to go back.
Escape from the root closes the window.

The owner's local Omarchy screenshot informed the hierarchy and navigation.
The labels, category layout, colors and typography follow MyArch's design.
