# Active development round

- **Round** `island-tray-short-menu-viewport`
- **Roadmap item** [Synthetic tray keyboard navigation](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex checks long synthetic tray menus and nested actions in short preview windows.
- **Comparison base** `a044a35b8640a03f4197fbfaf6cf6dad5bafede5`
- **Work branch** `main`
- **Authorization** Continue the keyboard-focused preview laboratory with inert tray actions. Publish evidence and a resumable checkpoint before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Measure a long synthetic tray menu and its submenu when the
   window shrinks to height 360 in both host routes. Use Qt keys
   to follow and activate the selected rows.
2. If needed, constrain the menu height while retaining its
   existing scroll and selection behavior during resize and return
   from the submenu.
3. Repeat the focused scales, run the repository suite and
   publish the reviewed outcome.

## Last completed round

The [Calendar shell correction](../visual/island-compact-geometry.md#calendar-shell-at-height-360)
was delivered in `d858fc4` and reviewed in `a044a35`. The short
shell fits and the complete month grid retains its dimensions.
