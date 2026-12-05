# Active development round

- **Round** `island-dashboard-compact-keyboard-reach`
- **Roadmap item** [V23-05 Dashboard interaction and review](../../ROADMAP.md#defect-register)
- **Status** `Ready for review`
- **Next actor and action** Codex verifies publication and the full regression run, then reviews the two compact routes.
- **Comparison base** `9f435c14969ecf3c742e6b430d84e1ef2d72dcca`
- **Work branch** `main`
- **Delivery** The commit publishing this entry adds the compact Dashboard keyboard controls.
- **Authorization** Continued keyboard-focused laboratory refinement with inert existing actions.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Make the existing contribution grid and quote keyboard reachable in
   the synthetic Dashboard. Left and Right move the grid one column
   within its bounds. Enter and Space invoke the same quote advance used
   by clicks. Reveal each focused card inside a compact viewport.
2. Exercise actual Tab, arrow and activation events through the existing
   compact single- and separate-pill routes. Check the focused card is
   visible, quote replacement stays inert, and keyboard horizontal
   movement leaves vertical position intact once the grid is focused.
3. Preserve pointer behavior and the unfocused appearance. Verify the
   existing paired and compact suites and the wide raster evidence.

## Last completed round

The settled Dashboard comparison was published in `1212173` and
reviewed in `9f435c1`.

## Result

The [compact Dashboard test](../visual/island-dashboard-experiment.md#compact-dashboard-keyboard-controls)
passed on both host routes at scales 1, 1.25, 1.5 and 2. The pre-change
negative control failed at Tab reach. The wide idle image's two decoded
panel crops matched the published evidence. The standard regression run
is part of the delivery review.
