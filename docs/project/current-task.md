# Active development round

- **Round** `island-calendar-keyboard-month-navigation`
- **Roadmap item** [V23-02 compact access and Calendar controls](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex publishes a bounded plan for keyboard access to the synthetic notification history header actions.
- **Comparison base** `a1859f517294b1a57c828268845e35d1899a3113`
- **Work branch** `main`
- **Delivery** `f9b4de6c1970d933647b9c0140dc953160e0e83a` on `origin/main`.
- **Authorization** Continued keyboard-focused refinement inside the Island Visual v1 laboratory.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Allow Tab to focus the adapted Calendar in either preview host route.
   Use Left and Right for the same month transitions as the pointer
   buttons, and Home to reset to the supplied current month. Indicate
   keyboard focus within the existing header bounds.
2. Exercise direct Qt key events in compact views for both routes, including
   December–January rollover and reset to the synthetic clock month.
   Keep the panel from taking focus automatically on open.
3. Run the existing paired Calendar snapshot and pointer tests plus the
   standard repository command. Preserve the unfocused reference comparison
   and the independent visual acceptance gate.

## Last completed round

The pinned WidgetLoader warning provenance was published and reviewed
in `a1859f5`.

## Result

The [compact Calendar test](../visual/island-calendar-experiment.md#compact-calendar-keyboard-navigation)
passed on both preview routes at scales 1, 1.25, 1.5 and 2. It follows
Tab, Left, Right and Home with English and Brazilian Portuguese data. The
negative control failed Tab reach, and the original/adapted snapshot and
pointer suite passed. The full standard command runs for delivery review.

## Review

Compared the confirmed delivery with `a1859f5`. The laboratory Calendar
uses the same month and reset logic for pointer and keyboard. Focus is
opted into through Tab, and the outline fits the existing header. The
unfocused paired snapshot remained pixel-equal. The standard run passed
24 Python tests, with 165 differential Qt passes and one known
software-shadow skip, 148 integrated Qt passes, 24 compact Qt passes and
23 straight-bar Qt passes. A comparison with the base found the same 19
Calendar delegate lint messages. `git diff --check` passed.
