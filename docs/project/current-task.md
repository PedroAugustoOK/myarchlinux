# Active development round

- **Round** `island-short-viewport-inventory`
- **Roadmap item** [Compact geometry](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex corrects the observed Calendar shell overflow at height 360 and verifies that the complete month grid and keyboard controls remain in view.
- **Comparison base** `68a998f824648bfb26b848ba4d7dee42ddaa404f`
- **Work branch** `main`
- **Delivery** `faeb31465360ee13e0d15ee61b2310a9c83fc96a`
- **Authorization** Continue the isolated visual inventory and publish the reviewed evidence and next bounded task before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Measure the settled pill and content extents of the standard
   named synthetic panels at 320 × 360 and 640 × 360 in both
   routes. Include a 320 × 720 control.
2. Repeat in isolation, compare the bounds to the logical scene,
   and document confirmed overflow with relevant source locations.
3. Publish the inventory and select the next bounded short-viewport
   task from the observed cases.

## Last completed round

The [short System Usage selector case](../visual/island-system-usage-experiment.md#keyboard-selectors-in-short-windows)
was delivered in `2f40e86` and reviewed in `68a998f`. The focused
selector and popup fit the tested scene in both preview routes.

## Result and verification

The [bounds inventory](../visual/island-compact-geometry.md#short-viewport-inventory)
measured 72 observations in each of three isolated Qt 6.12.1
offscreen/software runs. Two scale-1 runs and one at 1.5 had equal
logical bounds. In both height-360 scenes and both routes, Calendar's
shell ended at y = 367 and its content at y = 351. The other 11
default panels fit. The 720-high control fit in both routes.

Each probe reported three Qt passes including setup and cleanup.
The round changed the evidence and roadmap. The last complete
repository suite remains the System Usage run at `2f40e86`.
`git diff --check 68a998f` passed.

## Review

The delivery matched remote `main`. Review checked the three
probe logs, including the loaded panel count, the scale-1.5 case
and matching logical bounds. The Calendar content fit within the
scene at height 360. The surrounding shell exceeded it by seven
units, which defines the next focused correction.
