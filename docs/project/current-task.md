# Active development round

- **Round** `island-notification-group-keyboard-toggle`
- **Roadmap item** [V23-07 notification history interaction](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex makes existing grouped notification expansion and collapse keyboard reachable in the visual lab.
- **Comparison base** `7b4d4678d83e21507e0af5ebe32daaef551e9088`
- **Work branch** `main`
- **Delivery** Pending implementation.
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
