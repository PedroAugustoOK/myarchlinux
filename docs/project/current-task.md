# Active development round

- **Round** `island-notification-item-removal-motion`
- **Roadmap item** [V23-07 notification history motion](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex samples source and laboratory notification item removal and checks repeat input during the laboratory animation.
- **Comparison base** `683eaf45847fb294b16977b64fa9e5ebe3a75e0d`
- **Work branch** `main`
- **Delivery** Pending measurement and input verification.
- **Authorization** Continued synthetic history and motion work inside the isolated visual laboratory.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Load the pinned original notification item with inert dependencies and
   compare it to the local item under one common fixture. Measure local
   translation, height, opacity, scale and the synthetic completion call.
2. Check whether a second click can still expand the laboratory item
   during removal. If reproduced, disable its input for the removal
   interval and verify the original click-before-removal and completion
   behavior.
3. Record measured source and lab behavior separately. Preserve the
   laboratory's distinct expansion action before removal. Run focused
   and repository regression checks.

## Last completed round

The paired chevron motion was published in `3d96113`, its pointer check
was updated in `e8abadb`, and both were reviewed in `683eaf4`.
