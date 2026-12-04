# Active development round

- **Round** `straight-bar-launcher-preview`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex builds and validates the launcher in the straight-bar preview.
- **Comparison base** `abc97e92649a60ac0c2ba9a6ebd2d770b2fdcb25`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Start the app-launcher design using the owner's Downloads reference in the existing isolated Qt Quick preview.

> Gostei, agora vamos fazer o design de outras janelas importantes.
>
> Vamos começar app launcher, deixei um prévia de como deve ser na pasta de downloads. (Launcher.svg)

## Plan and acceptance

- Recreate the owner reference as an editable Qt Quick panel with IBM Plex Sans. Preserve the reference's search and result composition, dark surfaces, rounded corners and selection treatment. Keep the 26-unit straight bar as the host.
- Open with `F2`; support focus, local search, arrow selection, Enter and Escape against the two example entries. Keep activation as an inert preview signal.
- Render and inspect standard and compact windows, run focused Qt checks for input and bounds, and publish a new review capture. Preserve the original SVG and earlier experiments and captures.
