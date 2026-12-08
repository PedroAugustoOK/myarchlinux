# Active development round

- **Round** `colloid-launcher-icons`
- **Roadmap item** [Arch Linux desktop integration](../../ROADMAP.md#development-phases)
- **Status** `Prepared`
- **Comparison base** `2b1cfb845a0155cd788b6d79a031c35123cb1e1f`
- **Work branch** `main`
- **Next actor and action** Codex will install the Colloid icon theme and connect catalog icons to the live AppLauncher.
- **Authorization** The owner selected Colloid for the AppLauncher after confirming the notebook's icon packages and missing catalog integration.

> Vamos usar os ícones do Colloid.

## Plan

- Review the versioned Colloid source and Arch packaging. Install the default Colloid variant for the notebook's MyArch user.
- Carry the desktop entry's icon into the launcher and resolve named icons through Colloid, with an application icon or visual fallback where needed. Preserve the launcher layout and activation.
- Exercise icon selection and decoding in an isolated runtime, verify the notebook configuration reload and publish the result.

The [previous handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/2b1cfb8/docs/project/current-task.md) records the live window design and verification.
