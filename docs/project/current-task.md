# Active development round

- **Round** `clipboard-window-size`
- **Status** Authorized; implementation pending.
- **Comparison base** `68ecd93b24015505e44e6079a56210f40be2c9a0`
- **Previous round** [Keypad circular workspaces](https://github.com/PedroAugustoOK/myarchlinux/blob/68ecd93/docs/project/current-task.md).

> aumente um pouco o tamanho da janela de área de tranferência, atualmente está pequena. Também aumente mais na vertical para aparecer mais itens.

The owner authorizes resizing the existing clipboard window and applying the
change to the current MyArch session. Keep its existing design, controls and
behavior. The prior workspace round remains deployed with physical acceptance
pending.

## Plan and acceptance

Increase preferred width modestly and height more substantially, while keeping
existing screen-size limits, centered positioning and scrolling. Verify the
fixture window and small-screen behavior, and inspect the private Wayland
surface where practical. Compare the installed file against the base, save a
verified private backup, deploy directly and verify that the running shell
loads the new dimensions without accessing clipboard history. Record actual
checks, recovery and remaining physical review.
