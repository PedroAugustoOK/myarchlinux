# Active development round

- **Round** `uniform-window-gaps`
- **Status** Authorized, implementation in progress.
- **Comparison base** `b99b247e6179fb28be6ab6015a0c6dc7942a66f0`
- **Previous round** [Shortcut ordering](https://github.com/PedroAugustoOK/myarchlinux/blob/b99b247/docs/project/current-task.md).

> Qual o gap que as janelas tem entre elas? Faça ser o mesmo valor para as bordas da tela e bar.

## Plan

Measure the actual tiled window gaps and bar reservation in isolated Hyprland,
then set the outer gap to match the observed gap between windows while retaining
the inner gap. Test geometry, overrides and reload, deploy the reviewed system
module with backup, and verify the running session and scale. Record recovery.
