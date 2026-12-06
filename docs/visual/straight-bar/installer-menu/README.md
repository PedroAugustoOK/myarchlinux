# Installer and Arch menu designs

Run `./experiments/visual/straight-bar/run.sh` from the repository root.

| Surface | Open | Capture |
| --- | --- | --- |
| Official packages | `F8` or **Instalar → Pacotes oficiais** | [Official packages](official-packages.png) |
| AUR | `F9` or **Instalar → AUR** | [AUR with marked entry and warning](aur.png) · [Compact](aur-compact.png) |
| Flatpak | `F10` or **Instalar → Flatpak** | [Flatpak](flatpak.png) |
| Arch menu | Arch mark or `F11` | [Main menu](arch-window.png) · [Install submenu](arch-install.png) · [Compact submenu](arch-install-compact.png) |

## Installers

Each installer opens independently with search at the top, a markable
results list on the left, and scrollable key-value metadata on the right.
The AUR warning flags a matching official package when the example supplies
one. Flatpak details use an application ID, branch and runtime. The three
catalogs and all installation effects are simulated within the preview.

Use arrows to select, Tab or Ctrl+Space to mark, and Enter to simulate
installation. Alt+J and Alt+K scroll the details. Alt+B in AUR switches to
a read-only sample of PKGBUILD metadata. Ctrl+D or **Detalhes** switches
between results and details in a compact window.

[Owner's installer sketches](../README.md#application-and-package-installer)

## Arch menu

The centered window uses a short list of icon-led categories. **Instalar**
opens the three installer routes. **Ferramentas**, **Conexões e dispositivos**
and **Sistema** group the existing preview windows. Use Up and Down to
select, Right or Enter to enter a category, and Left or Escape to go back.
Escape from the root closes the window.

The owner's local Omarchy screenshot informed the hierarchy and navigation.
The labels, category layout, colors and typography follow MyArch's design.
