# Selected-row contrast review

This pass sampled the six palettes already shipped in the shell. The
[theme review script](../../../.agents/skills/create-myarch-theme/scripts/review_theme.py)
resolved and rendered the six curated TOML variants in a private Qt process.
The measurements below use the Qt preview's
[palette catalog](../../../experiments/visual/straight-bar/appearance/ThemeCatalog.js)
at comparison base `7db477989fd4ff435713bf7e8e493cf9362950e1`. They compare
the colors actually used on selected rows and the applied profile.

| Ink against selected fill | Lowest ratio | Use after review |
| --- | --- | --- |
| Muted | 3.39:1, Lula Dark | Supporting captions outside the selected row |
| Accent | 3.35:1, Lula Dark | Selection markers and focus outlines |
| Foreground | 6.85:1, Veredas Dark | Small text on selected rows and active profiles |

The review uses a 4.5:1 target for small text and a 3:1 target for focus
outlines. The selected-row accent remains above 3:1 in all six variants.
The foreground role brings the affected captions above 4.5:1 while their
size continues to distinguish secondary text from the primary line.
The reviewed controls are the clipboard image caption, shortcut keys and
submap, package source name, and active power profile. The power profile
keeps an accent marker visible as keyboard focus moves to a different option.
Shared rows retain explicit detail colors supplied by their callers.

The pairs show Lula Dark clipboard and shortcuts, then Veredas Light power.
Each row shows the previous capture followed by the revised capture.
[Compact comparison](selected-row-contrast.png)

The bundled palette resolver also reported Foot ANSI slot 0 at 1:1 on the
background for all six variants; it is the background-like slot. The shell
control review uses the existing palette data and terminal adapter.
