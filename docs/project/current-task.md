# Active development round

- **Round** `straight-top-bar-26-unit-layout`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** The owner reviews the [26-unit capture](../../experiments/visual/straight-bar/preview-26px.png) or runs the preview. Codex resumes when the owner requests the next design change.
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

## Result and review

The preview now renders a 26-unit strip with the Arch mark on the left before
the numbered workspaces. The physically centered clock reads
`qui. 3 dez 23:27` in the default format. Click it or press `T` to switch to
12-hour time. The compact layout uses 13-unit workspace cells so the logo and
all six sample workspaces fit alongside the longer clock format at 320 units.
The right-hand group keeps its established order and the tray hover behavior.
The new capture preserves the two earlier captures and the Island laboratory.

Run `experiments/visual/straight-bar/run.sh` from the repository root in a
graphical session to review the resizable preview. Remote main held the plan
at `b759c358127069ef3ef1df8f74db497f0f184609` before implementation.

## Verification

The [focused preview tests](../../experiments/visual/straight-bar/tests/tst_preview.qml)
reported four passes including setup and teardown at widths 320 and 1100,
with zero failures or skips on Qt 6.12.1 offscreen/software. Codex reviewed the
diff and inspected both captures. The launcher stayed up until the planned
two-second smoke timeout. `qmllint --max-warnings 0`, `sh -n` and
`git diff --check` passed.
