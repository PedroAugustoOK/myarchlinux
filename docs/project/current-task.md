# Active development round

- **Round** `straight-bar-pipewire-unavailable-state`
- **Roadmap item** [Straight-bar service pilots](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex checks the explicit PipeWire selection with a deliberately unresolved adapter import in an isolated host, then corrects fixture fallback if reproduced.
- **Comparison base** `f6d44d467e2354fefecbcecfc96bafb5d932d67f`
- **Work branch** `main`
- **Authorization** Continue the existing opt-in Volume experiment and validate its unavailable state in disposable environments.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Check default Volume, explicit PipeWire with no private server and
   explicit PipeWire with a deliberately unresolved QML import. Inspect the
   list of device controls and whether the fixture controls appear.
2. If the explicit import failure falls back to the demo, retain that demo
   for the default preview and show the unavailable state with disabled
   service controls in explicit mode.
3. Verify the regression in Qt, repeat the private controls and run the
   repository regression. Record the result and boundaries.

## Last completed round

The experimental Hyprland bar run guide was published in `37de7c3` and
reviewed in `f6d44d4`.
