# Active development round

- **Round** `uniform-window-gaps`
- **Status** Completed. Physical appearance review remains pending.
- **Comparison base** `b99b247e6179fb28be6ab6015a0c6dc7942a66f0`
- **Previous round** [Shortcut ordering](https://github.com/PedroAugustoOK/myarchlinux/blob/b99b247/docs/project/current-task.md).

> Qual o gap que as janelas tem entre elas? Faça ser o mesmo valor para as bordas da tela e bar.

## Plan

Measure the actual tiled window gaps and bar reservation in isolated Hyprland,
then set the outer gap to match the observed gap between windows while retaining
the inner gap. Test geometry, overrides and reload, deploy the reviewed system
module with backup, and verify the running session and scale. Record recovery.

## Result and verification

The configured inner gap remains 5 on each adjacent tiled window. Before the
change, a private two-window probe measured 10 logical pixels between outer
window borders, while the screen edge gap was 20. The bar reserves 26 pixels
at the top. Changed the system outer gap to 10 so tiled window borders sit
10 logical pixels from each edge and the reserved bar area.

The private Hyprland and Quickshell test measured all four margins and the
space between two tiled windows at 10 logical pixels with scale 1 and two-pixel
window borders. The full integration probe passed, including user overrides,
62 bindings, startup and theme. Two module checks passed. The installed file
matches the reviewed source. The active compositor reports gaps_in 5, gaps_out
10, 62 bindings, scale 1 and no configuration errors. Floating and fullscreen
windows follow their own rules. Physical appearance remains to be reviewed.

The prior module is saved at
`/var/backups/myarch-hyprland/gaps-pqysly5m/looknfeel.lua`. To recover, compare
the current file and preserve later changes, stage the backup in the installed
defaults directory and rename it over looknfeel.lua. Reload and verify gaps,
configuration errors and monitor scale.
