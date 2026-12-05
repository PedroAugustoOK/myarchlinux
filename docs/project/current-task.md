# Active development round

- **Round** `island-notification-child-keyboard-access`
- **Roadmap item** [Compact geometry and input](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex checks whether shrinking an open compact history viewport keeps the already-focused group child reachable. Use both preview routes and keep the group open across height and width changes.
- **Comparison base** `8bed7e3bde7faa72171ebcef22cf35137ab39d63`
- **Work branch** `main`
- **Delivery** `37b708dc2f4643c613a187fcacd3cb9a147d5e89`
- **Authorization** Continue bounded work on the keyboard-focused synthetic visual laboratory. Publish progress and a recovery point before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Use actual Qt key events in the compact host to test whether Tab
   reaches a visible child notification and skips a collapsed group.
2. If needed, give exposed children a focus treatment and the same
   Enter and Space body toggle used for the group. Reveal the focused
   child's control area in the host viewport and restore focus to the
   group header when the child is hidden by collapse.
3. Check both compact host routes, selected offscreen scale factors,
   existing pointer behavior and the repository suite. Record the
   approved synthetic scope and the reviewed result.

## Last completed round

The [Dashboard busy-motion comparison](../visual/island-dashboard-experiment.md#paired-dashboard-busy-animations)
was delivered in `50df8f0` and reviewed in `8bed7e3`. The specification
records the profile ring difference at reappearance during a fetch.

## Result

The [compact child keyboard case](../visual/island-notification-center-experiment.md#compact-keyboard-access-to-grouped-notifications)
reproduced missing Tab access in the baseline. The preview now offers
Tab and an accent focus border for exposed group children, shows the
focused row in the list, toggles the row body with Enter or Space,
and restores focus to its header when the group collapses. The host's
notification history panel now respects its available height in low
windows. The test covers both host routes at 320 × 360, the pointer
toggle after reopening and preservation of the synthetic IDs.

## Verification

The focused case passed at scales 1, 1.25, 1.5 and 2 on Qt 6.12.1
offscreen/software. `python -m unittest discover -s tests -v` passed
all 24 Python tests in 132.264 seconds. Qt reported 171 differential
passes and the existing software-shadow skip, 149 integrated passes,
27 compact passes and 23 straight-bar passes. The standalone history
capture fixture passed seven Qt cases and produced eight dimension-
checked PNGs in a disposable directory. `git diff --check 8bed7e3`
passed.

## Review

The delivery matched remote `main`. Review compared the changes with
the recorded base and verified both the existing header keyboard case
and the new child case. The fixed-height history capture sizes
repeated at the standard window height. The work covers the synthetic
preview and actual Qt event delivery at the stated compact sizes.
