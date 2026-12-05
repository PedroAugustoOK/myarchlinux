# Active development round

- **Round** `island-calendar-keyboard-month-navigation`
- **Roadmap item** [V23-02 compact access and Calendar controls](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex makes synthetic Calendar month navigation accessible from the keyboard.
- **Comparison base** `a1859f517294b1a57c828268845e35d1899a3113`
- **Work branch** `main`
- **Delivery** Pending implementation.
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
