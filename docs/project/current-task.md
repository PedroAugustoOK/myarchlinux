# Current task — Foot typography and spacing

- **Round** `foot-font-spacing-baseline`
- **Status** Deployed; physical review pending
- **Comparison base** `00dc2ee` on `main`
- **Plan checkpoint** `8b7626f`
- **Next actor** Owner

## Owner instruction and authorization

> vamos começar com a fonte e espaçamento. 
> - Fonte: (definida antes), tamanho 9.
> - Espaçamento: 14 pixels nas bordas.
> - Histórico: 10 mil linhas; multiplicador de rolagem de 7.
> - Cursor: bloco, sem piscar.

The existing font configuration identifies IBM Plex Mono with Symbols Nerd
Font Mono and Noto Color Emoji fallbacks. Set those existing faces to size 9,
configure Foot padding 14 by 14, scrollback 10000 and mouse scroll multiplier
7, and specify the nonblinking block cursor. Preserve theme and other desktop
configuration. Publish the plan before implementation; inspect and back up
installed files, validate Foot configuration and verify installed files match
the tracked configuration. Document recovery and physical review.

The [previous reset round](https://github.com/PedroAugustoOK/myarchlinux/blob/00dc2ee/docs/project/current-task.md)
records the pre-change baseline and rejected preview.

## Result and verification

Installed the requested settings using the existing font families and a new
separate [Foot settings include](../../config/foot/myarch-settings.ini).
The installed font and settings match the tracked files. The previous
`foot.ini` and font include were saved under
`~/.local/state/myarchlinux/backups/foot-settings-mjJkP7L4/`; recovery is
documented in the [terminal guide](terminal.md).

Validated a candidate configuration and the installed configuration with
`foot --check-config`. The three focused typography tests passed, fontconfig
matched IBM Plex Mono, and `xdg-terminal-exec --print-id` returned
`foot.desktop`. The installed manual states that padding is a minimum
subject to output scaling and that applications can override cursor style.
The scroll multiplier applies to mouse scrolling. Existing windows retain
their prior settings until reopened. Review confirmed that the change is
limited to the requested values and keeps the existing theme include.

Next the owner can reopen Foot and review the physical appearance and
scrolling behavior. A full repository suite was not rerun for this small
configuration change; the prior reset round references the last general
suite's unrelated failures.
