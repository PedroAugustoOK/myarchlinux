# Straight-bar visual design

The live bar shows three centered capsules for the Arch menu, clock and
Wi-Fi, following the owner's `fastfetch e blur.png` reference. The Arch
logo retains its existing glyph and styling. Hover over the Arch logo
for workspaces or over Wi-Fi for additional status controls. The Arch
menu also offers the secondary panels on narrow screens. The active
MyArch palette supplies the capsule colors. See the
[active round](../../project/current-task.md) for verification and recovery.

The owner's newer design set and current implementation status are documented
in the [December redesign index](redesign-2026-12/README.md). That index
supersedes the earlier visual treatments where they differ.

The MyArch previews supplied by the owner form the design reference set for
our Quickshell shell. The source is `~/Downloads/MyArch`. The 19 visual files
are preserved with their original names and contents. Two Markdown studies in
the source folder remain outside this visual index. The owner described the
previews as AI-generated and asked that they be treated as suggestions.
[Design scope decision](../../decisions/0003-straight-bar-design-scope.md).

The files are archived for review. The HTML package installer mockup references
the Tabler Icons 3.42.0 webfont on jsDelivr. The repository does not bundle
that font or use the mockup to run the shell. [Tabler Icons license](https://github.com/tabler/tabler-icons/blob/v3.42.0/LICENSE).

## Established direction

- Build around a straight 26 px top bar with square edges and a simple,
  keyboard-first visual style. Use IBM Plex Sans for the shell, IBM Plex Mono
  for the terminal, and Material Symbols Rounded with Nerd symbols for shell icons.
- Put the Arch mark before the numbered workspaces. Keep workspaces 1–5
  visible, distinguish active, occupied and empty states, and show higher
  numbers while active or occupied.
- Center the date before the time and retain the 12-hour AM/PM option.
  The Resource Monitor sits to the right of the clock. The right-side order
  is tray, IA, Notifications, Wi-Fi, Bluetooth, Volume, Monitors and battery.
  The tray uses one `<` glyph that moves left on hover.
- Keep an independent surface for each status panel. The launcher opens at
  the center, prioritizes keyboard focus and supports use with little mouse
  interaction.
- Several sketches compare rounded and sharp variants. Use them to review
  panel geometry while keeping the established square top bar.

[Current Qt preview](../../../experiments/visual/straight-bar/preview-26px.png) ·
[Run the design preview](../../../README.md#run-the-straight-bar-preview) ·
[Complete design review and shortcuts](completion/README.md) ·
[Before and after for the first 11 surfaces](minimal/README.md) ·
[Current IA design and screenshots](agent/README.md) ·
[Earlier runtime pilots](runtime-pilots.md)

[Central menu](central-menu.md) · [Keyboard shortcuts](shortcuts/README.md) · [Live resource monitor](resources/README.md)

## Reference index

The original references record the starting point for each design.

### Wi-Fi and Bluetooth

[Current panel designs and screenshots](wireless/README.md)

- [Bluetooth.svg](references/Wifi%20e%20Bluetooth/Bluetooth.svg)
- [Wifi e Bluetooth se desativados.png](references/Wifi%20e%20Bluetooth/Wifi%20e%20Bluetooth%20se%20desativados.png)
- [Wifi.png](references/Wifi%20e%20Bluetooth/Wifi.png)
- [Wifi2 (Se clicar na rede).png](references/Wifi%20e%20Bluetooth/Wifi2%20%28Se%20clicar%20na%20rede%29.png)

### Volume and monitors

[Current Volume design and screenshots](volume/README.md) ·
[Current Monitors design and screenshots](monitors/README.md)

- [Monitor rounded.svg](references/Volume%20e%20Monitores/Monitor%20rounded.svg)
- [Monitor sharp.svg](references/Volume%20e%20Monitores/Monitor%20sharp.svg)
- [Volume rounded.svg](references/Volume%20e%20Monitores/Volume%20rounded.svg)
- [Volume Sharp.svg](references/Volume%20e%20Monitores/Volume%20Sharp.svg)

### Notifications, calendar and clock

[Current Calendar and Clock design and screenshots](calendar/README.md) ·
[Current Notifications design and screenshots](notifications/README.md)

- [Calendário e Relógio.png](references/Notifica%C3%A7%C3%B5es%20e%20Calend%C3%A1rio%26Rel%C3%B3gio/Calend%C3%A1rio%20e%20Rel%C3%B3gio.png)
- [Notificações.png](references/Notifica%C3%A7%C3%B5es%20e%20Calend%C3%A1rio%26Rel%C3%B3gio/Notifica%C3%A7%C3%B5es.png)

### Volume and brightness OSD and clipboard

[Current Volume and Brightness OSD design and screenshots](osd/README.md) ·
[Current Clipboard design and screenshots](clipboard/README.md)

- [Gerenciador da área de transferência.png](references/OSD%20de%20volume%20%26%20brilho%20e%20Gerenciador%20de%20%C3%A1rea%20de%20transfer%C3%AAncia/Gerenciador%20da%20%C3%A1rea%20de%20transfer%C3%AAncia.png)
- [OSD de volume e brilho.png](references/OSD%20de%20volume%20%26%20brilho%20e%20Gerenciador%20de%20%C3%A1rea%20de%20transfer%C3%AAncia/OSD%20de%20volume%20e%20brilho.png)

### Power, battery and session actions

[Current Energy, Battery and Session designs](power/README.md)

- [Energia e Bateria.png](references/Energia%20e%20bateria%20e%20Menu%20de%20encerramento%20de%20sess%C3%A3o/Energia%20e%20Bateria.png)
- [Menu de encerramento.png](references/Energia%20e%20bateria%20e%20Menu%20de%20encerramento%20de%20sess%C3%A3o/Menu%20de%20encerramento.png)

### Application and package installer

[Current Official Packages, AUR and Flatpak windows](installer-menu/README.md)

- [Instalador de Pacotes.png](references/Instalador%20de%20aplicativos%20e%20pacotes/Instalador%20de%20Pacotes.png)
- [instalador_aur_janela_anexada_painel_omarchy.html](references/Instalador%20de%20aplicativos%20e%20pacotes/instalador_aur_janela_anexada_painel_omarchy.html)

### System resource monitor

[Current System Resource Monitor and captures](resources/README.md)

- [Monitor de recursos do sistema.png](references/Monitor%20de%20recursos%20do%20sistema/Monitor%20de%20recursos%20do%20sistema.png)

### Emoji picker

[Current emoji picker and captures](emoji/README.md)

- [Seletor de emojis.png](references/Seletor%20de%20emojis/Seletor%20de%20emojis.png)

### Themes and wallpapers

[Retired theme and wallpaper picker designs](completion/README.md#retired-designs)

- [Seletor de Temas e Wallpapers.png](references/Seletor%20de%20temas%20e%20Seletor%20de%20wallpapers/Seletor%20de%20Temas%20e%20Wallpapers.png)
