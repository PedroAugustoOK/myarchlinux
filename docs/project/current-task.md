# Current task — Neutral activity icons and capture surfaces

- **Round** `capture-surface-refinement`
- **Status** Authorized
- **Comparison base** `4f38c12` on `main`
- **Next actor** Codex

## Owner instruction and authorization

> Com cores padrão eu me refiro a uma cor que não seja a do tema, e sim uma mais simples, como o branco das cores do wifi, bluetooth etc.
>
> Verifique na pasta de prints as duas ultimas prints. Veja como precisamos lapidar o design da central de capturas.

The owner clarifies that activity confirmations should use neutral white,
independent of theme. The two latest screenshots show the capture menu and
recording settings. The recording and color glyphs fall back to unrelated
characters because their code points are not in the bundled Material Symbols
subset. The recording panel has a native-looking checkbox and a heavy focus
outline inconsistent with the shell. Refine these two surfaces using existing
fonts, theme colors, spacing and keyboard behavior, without changing their
capture or recording actions. Give capture rows sufficient height on normal
screens and keep compact layouts bounded. Preserve the prior files, test
both surface geometry and keyboard flows, then apply a reversible update to
the running shell. Publish this plan before implementation.

The [previous round](https://github.com/PedroAugustoOK/myarchlinux/blob/4f38c12/docs/project/current-task.md)
records activity indicator and recording controller delivery.
