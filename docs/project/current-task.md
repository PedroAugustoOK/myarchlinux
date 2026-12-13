# Current task — Omarchy-compatible theme format

- **Round** `omarchy-theme-format`
- **Status** Authorized
- **Comparison base** `3d38023` on `main`
- **Next actor** Codex: implement the compatible catalog and review integrations

## Owner instruction and authorization

> Vamos recriar o formato de tema do Omarchy então.
> Implemente tudo, leve o tempo que for. Não cometa erros, sem bugs e revise tudo no final.

Adopt directory-based `colors.toml`, `preview.png` and `backgrounds/` theme
sources compatible with the documented Omarchy format, including legacy theme
palettes where feasible. Preserve existing built-in and personal JSON themes,
current settings, wallpaper selections, shell design, and the existing theme
adapters with reversible deployment. Discover and validate themes as data,
map their colors to MyArch's semantic and ANSI palette, show real previews and
per-theme images, and make unsupported features explicit. Avoid executing
third-party theme code or modifying Omarchy's installation. Inspect and pin the
upstream format, test real and synthetic themes in isolated environments,
review edge cases, test startup, switching, persistence and failure recovery,
then document compatibility limits. Publish plan, results and recovery,
commit and push without force. No new theme artwork is requested.

The [previous wallpaper round](https://github.com/PedroAugustoOK/myarchlinux/blob/3d38023/docs/project/current-task.md)
remains deployed pending physical review.
