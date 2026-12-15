# Theme authoring

A theme gives the shell and supported apps a consistent palette and optional
artwork. Keep the role of each color stable in light and dark. Start with the
background and readable text, then choose the accent, interactive states,
feedback colors and terminal colors. Review labels, icons and focus against
their actual backgrounds.

## Files

Use one directory per variant. For a family, give the variants the same stem
with `-light` and `-dark` suffixes and set `mode` explicitly in both files.
Place candidates in a work directory for review.

```text
variants/
  example-light/
    colors.toml
  example-dark/
    colors.toml
```

The directory resolver reads a top-level TOML palette. These keys give direct
control over the core roles. The [curated variants](../../experiments/visual/straight-bar/appearance/themes)
provide complete palettes with ANSI colors.

| Key | Use |
| --- | --- |
| `mode` | `"light"` or `"dark"` |
| `background`, `foreground` | Required base colors. The background supplies the desktop and panel frame, and the foreground supplies primary text. Use quoted `"#RRGGBB"` values. |
| `dark_background`, `lighter_background` | Bar and tile surfaces. The legacy key names describe roles in both modes. |
| `accent`, `muted`, `selection` | Interactive emphasis, legible supporting text and the selected surface. |
| `red`, `yellow`, `green` | Error, warning and success. Choose these independently of any ANSI overrides. |
| `color0`–`color15` | The eight normal and eight bright terminal colors. Supply all sixteen to control the complete palette. |

The [resolver](../../experiments/visual/straight-bar/theme_catalog.py) defines
fallbacks and supported format aliases. Use `preview.png` and `backgrounds/`
for optional artwork and `foot.ini` for validated Foot color overrides.
Bounded shell overrides and Hyprland gradient fields are available for
specific compatibility needs. Import palettes as data and record the origin,
license and modifications for external assets. Colloid is the underlying
icon theme, with accent tinting available for folders. See the
[theme integration reference](../visual/straight-bar/themes/theme-system.md)
for the exact files, supported keys, precedence and behavior.

## Preview and review

Run the review from the repository root. Use `--pair` for a complete family
and omit it when working on a single mode.

```sh
python .agents/skills/create-myarch-theme/scripts/review_theme.py /path/to/variants \
    --pair --captures /path/to/empty-output
```

Python 3.11 or newer is required. Captures also use Qt 6 Quick Test and IBM
Plex Mono. The review loads the real directory resolver, compares the
resolved shell roles and Foot text, selection and ANSI colors, and can render
the bar, launcher and Wi-Fi with synthetic data. The 320 by 220 preview
covers the Wi-Fi overview, guest portal, hidden-network form and eduroam
guide. In the short form, follow the keyboard focus to check fields that
continue below the visible frame. Contrast findings are advisory. Review
small text at 4.5:1, including frame-colored labels on the accent, and focus
outlines at 3:1 against the surrounding surface. The raw bar accent checks
show where MyArch needs to adapt the workspace color for readability.
Check the actual use of ANSI colors with terminal content, including the
background-like ANSI slots. Parser failures or incorrect pair naming fail
the command.
[Compact wireless captures from the Oráculo pair](../visual/straight-bar/themes/compact-review.png)

Compare the pair for text hierarchy, focus, selection, muted information
and error colors. Verify terminal output, artwork and any requested
application effects separately. The Qt renders cover the shell palette.
Capture uses a private profile and temporary preview slot. Lula, Oráculo and
Veredas retain their six curated picker entries. A change to that picker or
to installed settings belongs in a separately authorized round.
