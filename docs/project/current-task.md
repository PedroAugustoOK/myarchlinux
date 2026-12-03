# Active development round

- **Round** `straight-top-bar-first-preview`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex builds and validates the separate visual preview.
- **Comparison base** `8f8f24695ce0a8399914b9d518de470db90e9bfc`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Start the straight top-bar design in a new directory and preserve existing work. The earlier [Island Visual v1 handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/8f8f24695ce0a8399914b9d518de470db90e9bfc/docs/project/current-task.md) still carries its pending owner review.

> Vamos começar com faixa reta primeiro.
>
> Não delete nenhum de nosso trabalhos, vamos apenas criar um pasta nova e começar esse novo design lá.

## Plan and acceptance

- Add a standalone Qt Quick lab under `experiments/visual/straight-bar`. Draw a continuous square-corner top strip and a synthetic square-window grid for comparison. Use numbered workspaces, a centered date and time, and the agreed right-side controls in order.
- Keep the first prototype visual. Use fixtures and a normal resizable preview window. Use no system sessions or services for preview behavior and import no reference assets.
- Verify the launcher and layout on Qt offscreen/software at wide and compact widths. Record the design choices, owner review action and confirmed remote delivery.
