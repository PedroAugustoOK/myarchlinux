# Active development round

- **Round** `floating-straight-bar`
- **Status** Completed. The owner reviews the physical bar and panel placement.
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

## Delivery and verification

The live 26-pixel bar has 10 logical pixel top and side margins. Hyprland
reserves 36 pixels at the top, including the margin, and its outer gap adds
10 pixels to tiled windows. The menu surfaces and notification banner use the
new bar bottom when calculating their positions. Their existing 8-pixel popup
spacing is unchanged. The bar margin is fixed at 10, so a later personal change
to Hyprland gap values does not automatically change the bar margin.

The private compositor test measured all window gaps and bar coordinates,
including 10 logical pixels between the bar and window borders. The scale
geometry probe passed at 1, 1.25, 1.5 and 2, including 15 panels and the
launcher. The probe was corrected for the reduced available height on compact
screens. Output removal and replacement passed. The actual session showed one
bar at x=10, y=10, width=1900 and height=26 on the 1920-wide screen, 36
reserved pixels, scale 1, 62 bindings and no Hyprland configuration errors.
The monitor panel opened below the bar and closed through IPC. No physical
keyboard, pointer or visual review was performed. Qt still reports the existing
Quickshell build-version warning.

The shell was staged from the installed snapshot and exchanged, preserving
unrelated files. The previous snapshot is
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-rdw_el0e/straight-bar`.
To recover, compare current files and preserve any newer changes, then use the
[tested snapshot exchange procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
with this backup and `names = ('straight-bar',)`. Verify the watcher reload,
bar geometry, reserved area and scale afterward. Do not discard the backup.

Reference: [Quickshell PanelWindow anchors, margins and exclusive zones](https://quickshell.org/docs/v0.3.2/types/Quickshell/PanelWindow/).
