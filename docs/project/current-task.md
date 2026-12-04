# Active development round

- **Round** `straight-bar-launcher-preview`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** The owner reviews the [launcher capture](../../experiments/visual/straight-bar/preview-launcher.png) or presses `F2` in the straight-bar preview. Codex resumes with the next requested design change.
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

## Result and review

The owner reference was the local `launcher.svg`, with a 340 × 139 viewBox
and SHA-256 `8645548cf81b0f1cad24e181021e6e0d6061907884a7213acc13fdc71c36a8b4`.
The Qt Quick reproduction follows the supplied radii, dark violet surfaces,
search/result geometry and two sample marks. It uses IBM Plex Sans from the bar
and live Qt text input. The SVG was inspected in place. The earlier [bar handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/abc97e92649a60ac0c2ba9a6ebd2d770b2fdcb25/docs/project/current-task.md)
retains the 26-unit validation and links to the font provenance.

Run `experiments/visual/straight-bar/run.sh` in a graphical session and press
`F2`. The panel opens centered horizontally, 32 units below the bar, with
`fire` prefilled as in the reference. Use arrow keys or the pointer to choose
an entry, and Escape or `F2` to close it. The two sample names are used as
fixtures. Enter or a result click emits an inert activation signal and closes
the popup. The physical app inventory and launch mechanism are outside the lab.

## Verification

Qt 6.12.1 offscreen/software at scale 1 reported six focused passes including
setup and teardown, with zero failures or skips at 320 and 1100 logical units.
The tests exercise key and pointer selection, empty results, focus, Escape and
`F2`, check bounds at minimum window height and retain the bar regression
checks. A separate keyboard route handles `F2` while the popup owns focus after
the window shortcut alone failed to close it. Codex reviewed the diff and
inspected both captures. `qmllint --max-warnings 0`, `sh -n` and
`git diff --check` passed. Remote main held the plan at
`9ca418b801a9a152cf2c0fd1ca30f5f3c1aac4a6` before implementation.
