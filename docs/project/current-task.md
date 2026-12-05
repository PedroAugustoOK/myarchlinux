# Active development round

- **Round** `island-wallpaper-short-gallery`
- **Roadmap item** [Compact geometry](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex checks the short synthetic Wallpaper gallery with a selected card and active keyboard input.
- **Comparison base** `d1114bce44af636a840c50d36e14fe8ac916a197`
- **Work branch** `main`
- **Authorization** Continue isolated preview geometry and keyboard validation using the existing synthetic assets. Publish the reviewed state before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Select a wallpaper with Qt keys, resize to 320 × 220 and
   inspect the selected card's shell, title and image bounds in
   both host routes.
2. If the gallery overflows, fit the card geometry within the
   host while preserving its proportions and keeping the search
   field and selected card reachable. Check horizontal realignment
   after the card size changes and the selected synthetic intent.
3. Repeat on selected software-rendered scales, verify the standard
   gallery and repository suite, and publish the reviewed evidence.

## Last completed round

The [long tray viewport work](../visual/island-tray-menu-experiment.md#long-tray-menus-in-short-windows)
was delivered in `5f35314` and reviewed in `d1114bc`. The tray fit
the shorter windows and recovered the visible parent row on return.
