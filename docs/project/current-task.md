# Active development round

- **Round** `resource-anchor-power-redesign`
- **Status** Authorized, implementation pending
- **Comparison base** `6394e2d9f875bbfeafcd75cd2c10cf015ab200fe`
- **Previous round** [Stay awake indicator](https://github.com/PedroAugustoOK/myarchlinux/blob/6394e2d/docs/project/current-task.md)

> Faça o ícone de monitor do sistema aparecer do lado direito do relógio, também faça o a janela aparecer em baixo dele, assim como as outras janelas (Wifi, bluetooth etc). 
> Faça o ícone da bateria ser o a mais a direita da bar.
> Refaça o design na janela de bateria com base no exemplo que deixei na pasta de downloads

The owner authorizes moving the resource monitor beside the clock and anchoring its panel below the icon, placing the battery last on the right, and redesigning the energy panel using the supplied sharp reference while preserving functional controls. Previous physical acceptance stays open.

## Plan and acceptance

Use the new Downloads reference, preserve the current theme and live power behavior, and keep controls usable on small screens. Validate icon order, anchored panel geometry, keyboard interaction and power states in isolated Qt and private Wayland tests. Compare installed files with the base, create a verified backup, deploy the reviewed files directly and check live shell IPC and surface placement. Record verification, limitations and recovery.
