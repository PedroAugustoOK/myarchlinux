# Active development round

- **Round** `differential-qt-deadline-margin`
- **Roadmap item** [Validation and maintenance](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex compares recent differential runtime measurements, adjusts the isolated suite deadline and reruns the standard test command.
- **Comparison base** `8fbc91c7d933b3d75648fe62665312f1f128f92b`
- **Work branch** `main`
- **Authorization** Continue bounded maintenance of the experimental validation workflow as the visual suite grows.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Compare recent complete runs of the 166-pass differential suite and
   identify the measured margin to its 40-second process deadline.
2. Adjust only that suite's deadline to restore at least 13 seconds
   against the slowest recorded test time. Keep the assertions and
   existing timeout diagnostic.
3. Run the repository regression under the new deadline and record the
   actual timings and counts alongside the earlier measurements.

## Last completed round

The explicit PipeWire load failure was corrected in `7a628fb` and its
private service and standard repository regressions were reviewed in `8fbc91c`.
