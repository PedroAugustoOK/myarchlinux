# Active development round

- **Round** `island-calendar-keyboard-month-navigation`
- **Roadmap item** [V23-02 compact access and Calendar controls](../../ROADMAP.md#defect-register)
- **Status** `Ready for review`
- **Next actor and action** Codex confirms publication and the standard regression run, then reviews Calendar focus and raster behavior.
- **Comparison base** `a1859f517294b1a57c828268845e35d1899a3113`
- **Work branch** `main`
- **Delivery** The commit publishing this entry implements Calendar keyboard navigation.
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
