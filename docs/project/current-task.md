# Active development round

- **Round** `island-launcher-short-action-viewport`
- **Roadmap item** [Compact geometry and input](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex checks the visible Launcher action through a short viewport resize in both host routes.
- **Comparison base** `c47f9b21e29fb93b668bc87951055a658f704770`
- **Work branch** `main`
- **Authorization** Continue the isolated visual and keyboard work. Keep the Launcher intents synthetic and publish a resumable checkpoint before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Expand an action list with the keyboard, select a secondary
   action, and resize to a short window. Test both host routes.
2. If the panel overflows, constrain the list to the host height.
   Reveal the selected action, including when its expanded result
   is taller than the available list. Verify Enter delivers the
   matching inert intent.
3. Repeat at selected scales, check the normal Launcher geometry and
   repository suite, and publish the reviewed outcome.

## Last completed round

The [short Clipboard viewport](../visual/island-clipboard-experiment.md#keyboard-navigation-in-a-short-viewport)
was delivered in `75e05a4` and reviewed in `c47f9b2`. Resize keeps the
keyboard-selected row visible, and Enter returns after closing the panel.
