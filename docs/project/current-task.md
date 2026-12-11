# Active development round

- **Round** `floating-straight-bar`
- **Status** Authorized. Implementation in progress.
- **Comparison base** `905cbe983670e5cc1b64294a7ca43bcc9d02bf65`
- **Previous round** [Uniform window gaps](https://github.com/PedroAugustoOK/myarchlinux/blob/905cbe9/docs/project/current-task.md).

> Agora vamos começar a reformular nossa bar. 
> Ela irá flutuar assim as janelas do huprland. Deve ter o mesmo gap das bordas da tela e das janelas a abaixo dela.

## Plan

Inset the existing straight bar by 10 logical pixels at the top and sides,
keep the bar height and reserve the proper area so tiled windows remain 10
pixels below it. Adjust dependent popup placement, check different scales and
window geometry in private Wayland, and verify the live session after a
reversible deployment. Preserve user configuration, other shell changes and
the current monitor scale. Document recovery and physical review.
