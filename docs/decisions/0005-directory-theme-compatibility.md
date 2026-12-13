# Directory-based theme compatibility

**Status:** Accepted by owner instruction; compatibility work is in progress.

> Vamos recriar o formato de tema do Omarchy então.
> Implemente tudo, leve o tempo que for. Não cometa erros, sem bugs e revise tudo no final.

MyArch accepts theme directories following the Omarchy `colors.toml`,
`preview.png` and `backgrounds/` convention. Existing built-in and personal
JSON catalogs remain supported while their migration is reviewed. Directory
palettes are treated as data, mapped to MyArch semantic colors and applied by
MyArch adapters; no upstream theme code or assets are imported automatically.
The interface identifies unsupported theme resources. Personal selections and
wallpaper data must survive migration.

Format compatibility and identical behavior are separate. The implementation
is tested against the pinned upstream revision and local fixtures. Additional
work is needed for animated backgrounds, application-specific theme resources,
icon palettes, template semantics, exact visual parity and broader version and
community coverage; do not describe the current implementation as complete
compatibility. The [theme guide](../visual/straight-bar/themes/theme-system.md)
and [active round](../project/current-task.md) record behavior and evidence.
