# Active development round

- **Round** `clock-focus-color`
- **Status** Authorized, implementation in progress.
- **Comparison base** `b923b771488b08e19b842d2b01fec01bc775a561`
- **Previous round** [Weekday clock](https://github.com/PedroAugustoOK/myarchlinux/blob/b923b77/docs/project/current-task.md).

> Observe na pasta de prints que ao selecionar o relógio ele fica com um retangulo de seleção em volta que não deveria aparecer, poderia ser somente como os outros ícones, ficar colorido.

## Plan

The screenshot shows a rectangle surrounding the clock when its calendar is
open. Remove this rectangle and use the theme accent for both clock texts when
focused or selected, like the other bar controls. Keep keyboard focus and
calendar interactions, test Qt and private compositor behavior, then deploy
the reviewed component with backup and verify the live shell.
