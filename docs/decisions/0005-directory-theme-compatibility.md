# Directory-based theme compatibility

**Status:** Accepted by owner instruction; compatibility work is in progress.

> Vamos recriar o formato de tema do Omarchy então.
> Implemente tudo, leve o tempo que for. Não cometa erros, sem bugs e revise tudo no final.

MyArch accepts theme directories following the Omarchy `colors.toml`,
`preview.png` and `backgrounds/` convention. Existing built-in themes are represented in directory format, with their JSON
catalog retained as a compatibility fallback; personal JSON catalogs remain supported. Directory
palettes are treated as data, mapped to MyArch semantic colors and applied by
MyArch adapters; no upstream theme code or assets are imported automatically.
The interface identifies unsupported theme resources. Personal selections and
wallpaper data must survive migration.

Format compatibility and identical behavior are separate. The implementation
is tested against the pinned upstream revision and local fixtures. Additional work is needed for non-Foot application resources,
full template semantics, video transitions, exact visual parity and
broader version and community coverage; do not describe the current implementation as complete
compatibility. The [theme guide](../visual/straight-bar/themes/theme-system.md)
and [active round](../project/current-task.md) record behavior and evidence.

## Fixed icon theme

> não precisamos da geração de ícones, eles serão sempre o colloid.

The owner selected the base `Colloid` icon theme for all MyArch themes. Icon
generation and per-theme icon variants are excluded from this work. Existing
legacy metadata and installed variants are retained for compatibility and
recovery, but do not control the applied icon theme.

### Folder-color update

The owner later revised the fixed-color restriction:

> vamos implementar de novo essa função, ela serve para complementar os temas.
> As diferentes versões devem mudar somente as cores das pastas, os ícones devem permanecer os mesmo.

MyArch keeps Colloid as the underlying icon theme and may generate inherited
variants that recolor only folder artwork to the active theme accent. Other
icons continue to resolve through the original Colloid. This replaces the
fixed-folder-color restriction above; it does not authorize replacing the
rest of the icon theme. Preserve source, license and modification notices, and
do not overwrite existing icon themes.

## Paired owner themes

The owner selected Lula, Oráculo and Veredas as the only currently selectable
theme families, each with a light and dark variant chosen by the existing mode
control. Preserve other personal data for recovery. The source revisions and
artwork provenance are recorded in the [paired theme guide](../visual/straight-bar/themes/paired-owner-themes.md).
