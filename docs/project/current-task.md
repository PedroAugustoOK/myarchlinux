# Current task — Neutral activity icons and capture surfaces

- **Round** `capture-surface-refinement`
- **Status** Deployed; physical review pending
- **Comparison base** `4f38c12` on `main`
- **Plan checkpoint** `00e91d7`
- **Next actor** Owner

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

## Result and verification

The stay-awake coffee and MyArch recording dot now use the same fixed neutral
white (`#e4e3e8`) regardless of theme. The capture menu uses verified glyphs
from the installed Symbols Nerd Font for screenshot, recording, text and
color, replacing the unsupported Material Symbols code points shown in the
owner's screenshots. Capture rows use the normal 38-pixel height except on
screens shorter than 300 logical pixels. The recording panel uses a compact
heading, a themed audio switch and two icon rows with a filled keyboard-focus
state. The existing region/monitor actions, default audio setting and keyboard
navigation are preserved.

Inspected the two owner screenshots without adding personal screenshots to the
repository. Rendered synthetic Qt screenshots of both updated surfaces and
reviewed their spacing, glyphs and controls. Focused offscreen tests passed
for wide and compact activity layouts, fixed icon colors across themes,
capture menu keyboard navigation, region recording and keyboard navigation to
the audio toggle and silent monitor recording. Five fake recording-controller
tests passed. The private nested Wayland geometry test passed at scales 1,
1.25, 1.5 and 2 and with a rotated second output. The full straight-bar Qt
suite had 66 passes and the same previously documented unrelated Wi-Fi state
fixture failure (actual 285, expected 227).

The five installed QML files match the reviewed sources after atomic updates;
the existing shell reloaded successfully, the recording watcher restarted,
and recording status IPC returned false while idle. The pre-change files are
saved in `~/.local/state/myarchlinux/backups/capture-refine-D41j6MPL/`.
Compare for later edits before restoring corresponding runtime files and
reloading the shell. A live recording was not started during this round. Next
the owner should review the two panels and indicators on the actual display.
