# Active development round

- **Round** `island-notification-transition`
- **Roadmap item** [V23-06](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `85459e3`
- **Previous delivery** `562e3ab`
- **Work branch** `main`
- **Next actor and action** Codex selects the next bounded synthetic visual task.
- **Delivery** The commit that published this corrective round.
- **Authorization** Continue bounded Island Visual v1 laboratory work within the approved scope.

> Continue o desenvolvimento do MyArchLinux. Siga até consumir quase todo o limite de cinco horas.

## Corrective plan

A disposable Qt 6.12 software fixture reproduced a 52-to-82-unit target
height jump when a short notification was replaced by a long one. The
new slot is explicitly invisible while its opacity is zero, so the body
undermeasures during the configured pause. Keep the slot measurable during
the fade. Add a test that fails before the correction and proves that the
incoming height is available while opacity is zero and stays steady through
entry. Retain overflow, interruption and gesture coverage.

## Result and review

The regression test failed before the correction. The slot now stays in
layout at zero opacity and resolves delayed Qt layout polish before starting
the fade. The long fixture's target height is available at zero opacity and
remains steady through the entrance.

Codex reviewed the failure control, isolated geometry and animation
coverage. The Qt 6.12 software/offscreen transition run passed five checks,
the notification geometry fixture passed seven, and disposable captures
passed sixteen. The [report](../visual/island-transient-experiment.md#replacement-height-during-the-pause)
records the reproduced geometry and corrected behavior.
