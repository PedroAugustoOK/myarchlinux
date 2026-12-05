# Active development round

- **Round** `island-notification-group-keyboard-toggle`
- **Roadmap item** [V23-07 notification history interaction](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex documents and verifies the public entry commands for the experimental straight-bar host in an isolated Hyprland session.
- **Comparison base** `7b4d4678d83e21507e0af5ebe32daaef551e9088`
- **Work branch** `main`
- **Delivery** `52e9f0543f6ae4535d4b370141737e7e8b6a4523`
- **Authorization** Continued keyboard interaction work with synthetic notifications and the existing isolated preview.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Make each instantiated grouped notification's header Tab-reachable.
   Enter and Space use the existing group toggle without changing history.
   Show focus and reveal a clipped focused header within its ListView.
2. Test the compact single- and separate-pill routes with a partially
   clipped group. Verify expansion and collapse, focus, visible bounds
   and the original history contents. Retain pointer behavior and
   the paired chevron evidence.
3. Record the scope of keyboard expansion and the standard regression
   results. Leave keyboard removal, full-list navigation and live
   notification integration separate.

## Last completed round

The item removal motion and input guard were published in `bca699c` and
reviewed in `7b4d467`.

## Result

The [compact group test](../visual/island-notification-center-experiment.md#compact-notification-group-keyboard-toggle)
passed with a partially clipped notification group in both preview routes
at scales 1, 1.25, 1.5 and 2. It verifies reveal on focus, Enter and Space,
rotation endpoints, retained focus and the same history IDs. The pre-change
control failed Tab reach.

## Review

The grouped header uses the same toggle for pointer, keyboard and the
accessible press action. Auto-repeat is consumed without toggling again.
Focus scrolls the existing ListView delegate into view, with the focus
outline limited to the header. Individual items retain their existing
behavior. The tests cover instantiated headers in the synthetic panel.

`python -m unittest discover -s tests -v` passed all 24 Python checks, with
166 differential Qt passes and the known software-shadow skip, 149 integrated
Qt passes, 26 compact Qt passes and 23 straight-bar Qt passes. The delivery
SHA matched public `main`, and `git diff --check` passed against the
comparison base.
