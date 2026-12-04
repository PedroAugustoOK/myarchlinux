# Active development round

- **Round** `straight-top-bar-26-unit-layout`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex updates and validates the straight-bar preview.
- **Comparison base** `8c8c05b88a7584290b9103c0b687c3f13e287339`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Change the straight-bar height to 26 units, reverse the clock order and move the Arch mark before the workspaces. [Earlier layout and font provenance](https://github.com/PedroAugustoOK/myarchlinux/blob/8c8c05b88a7584290b9103c0b687c3f13e287339/docs/project/current-task.md#typography-and-asset-provenance).

> Vamos deixar a altura da bar com 26px.
>
> Inverta a ordem da data e hora.
> Coloque a logo do Arch no esquerda, antes dos workspaces.

## Plan and acceptance

- Render a 26-unit strip with the Arch mark before the workspace list and the centered date before the time. Preserve both time formats and the right-side order.
- Validate compact and wide renders, including clock centering, workspace visibility, logo placement and tray hover. Publish a new capture alongside the previous ones and verify the remote delivery.
