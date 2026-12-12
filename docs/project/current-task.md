# Active development round

- **Round** `bar-status-tooltips`
- **Status** Authorized; implementation pending.
- **Comparison base** `56569b1b859e49dc2f71712f0f4500528f744bd6`
- **Previous round** [Clock and launcher feedback](https://github.com/PedroAugustoOK/myarchlinux/blob/56569b1/docs/project/current-task.md).

> observe na última print que eu tirei que ao passar o mouse em cima dis ícones ele mostra um informação breve.
> Refina essa janela, atualemtne não segue nosso design. Além disso ele precisa aparecer em baixo da bar.

The owner authorizes refinement and live deployment of the status icon hover
hints. The latest screenshot shows the Qt default light tooltip over the bar.
It can contain private screen data and will not be published.

## Plan and acceptance

Replace the default bar status tooltips with a small project-themed surface
below the bar, following the active theme and frame geometry. Keep the existing
status descriptions, hover delay and accessible names; avoid stealing focus or
intercepting input. Keep the surface within the current output at narrow widths
and hide it when the pointer leaves or a panel is open. Test hover transitions,
text updates, placement and fixture rendering, then save verified installed
originals, deploy directly and verify reload. Record physical and compositor
limitations and recovery.
