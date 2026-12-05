# Active development round

- **Round** `differential-qt-deadline-margin`
- **Roadmap item** [Validation and maintenance](../../ROADMAP.md#development-phases)
- **Status** `Ready for review`
- **Next actor and action** Codex verifies the published deadline adjustment and the remaining output from the standard regression.
- **Comparison base** `8fbc91c7d933b3d75648fe62665312f1f128f92b`
- **Work branch** `main`
- **Delivery** The commit publishing this entry raises the differential deadline and records the timing evidence.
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

## Result

Recent [differential runtimes](CHATGPT.md#validation-environments) ranged from
38.297 to 39.824 seconds. The 55-second deadline leaves 15.176 seconds
against the slowest recorded Qt time. The new run passed the differential
suite in 39.731 seconds with 166 passes and the expected software-shadow
skip. The remaining phases of the full regression are in progress.
