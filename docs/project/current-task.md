# Active development round

- **Round** `straight-top-bar-first-preview`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** The owner reviews the straight bar over the square-window grid. Codex resumes with the requested layout or styling changes once the owner has reviewed the preview.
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

## Result and review

Run `experiments/visual/straight-bar/run.sh` from the repository root in a
graphical session. It opens a normal resizable Qt Quick window. The
[preview capture](../../experiments/visual/straight-bar/preview.png) shows the
32-unit solid strip, four numbered workspaces with a rectangular active state,
the centered fixture clock and date, and the ordered tray, Internet, Bluetooth,
Volume, Displays and AI marks. The bar's artwork uses simple project-drawn
paths. Its fixed synthetic date fits the 320-unit layout using a short format.
The four mock windows have right angles and an eight-unit gap, also used below
the bar. There is no side or bottom frame. The indicators are visual fixtures,
and the bar does not register with Hyprland or use real services.

Codex reviewed the diff from the comparison base and inspected both renders.
The earlier visual experiments and local conversation sketch were preserved.
Remote main held the plan at `e35165c46221e2f2671f4203342265be83304060`
before implementation.

## Verification

Qt 6.12.1 offscreen/software at scale 1 rendered the actual preview at widths
1100 and 320. A disposable Qt Quick Test fixture reported four passes including
setup and teardown, with zero failures or skips. It checked bar bounds and
corner pixels, clock centering, separation of the three regions, six status
slots, square-window grid spacing and the absence of a side or bottom fill.
The launcher stayed up until the planned two-second offscreen timeout, and
`qmllint --max-warnings 0`, `sh -n` and `git diff --check` passed. The
capture comes from the 1100 × 300 fixture render. Physical compositor behavior
remains outside this verification.
