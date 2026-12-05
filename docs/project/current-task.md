# Active development round

- **Round** `island-notification-group-chevron-motion`
- **Roadmap item** [V23-07 notification history motion](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex publishes a bounded comparison of the individual notification removal and input guard.
- **Comparison base** `7f7260bd093e90ff77e1ccc08077e774bf03df69`
- **Work branch** `main`
- **Delivery** `3d961136eb480dfb16acb9e0ac1a3f23f9aa4e0e` implements the motion, with the pointer verification updated in `e8abadbe6420ea9a8779e87dfd214b052c363ba9`.
- **Authorization** Continued visual motion work in the pinned-source, synthetic-notification laboratory.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Use the existing Minflair group delegate and an identical inert pair of
   notifications to measure the chevron's expand and collapse rotation.
2. Rotate the lab's own chevron using the observed endpoint and easing
   contract. Retain its immediate endpoint when laboratory animations are
   disabled. Keep the SVG source and other group behavior unchanged.
3. Test actual intermediate angles, both endpoints, and the reduced-motion
   setting. Rerun the paired and standard suites and update the visual
   evidence. Icon raster fidelity and remaining visual choices retain their
   own scope.

## Last completed round

The notification history keyboard header was published in `a450b3c`
and reviewed in `7f7260b`.

## Result

The [group chevron test](../visual/island-notification-center-experiment.md#paired-group-chevron-rotation)
matched both rotation endpoints and all observed intermediate angles in
five focused runs. The pre-change control failed on an intermediate angle.
The reduced-motion check passed. The standard regression command runs for
delivery review.

The first full run found an integrated icon assertion that expected the
mark's symbol to switch to `up`. The mark now retains its drawing and
rotates. The pointer regression asserts 0°, 180° and 0° through expand and
collapse, and its focused rerun passed. The complete suite is being repeated
after this correction.

## Review

Compared the confirmed delivery with `7f7260b`. The fixed down mark
rotates at the existing 250 ms normal speed and honors the laboratory
animation flag. The new differential case measures actual intermediate
angles. The integrated pointer case verifies both rotated endpoints.
The corrected complete run passed 24 Python tests with 166 differential
Qt passes and one known software-shadow skip, 148 integrated Qt passes,
25 compact Qt passes and 23 straight-bar Qt passes. `git diff --check`
passed.
