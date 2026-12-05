# Active development round

- **Round** `straight-bar-wifi-loader-failure`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex publishes a plan to run the existing straight-bar Qt checks from the standard repository test command.
- **Comparison base** `f0ece1963f556bfa8e69340d66398427376fcfe8`
- **Work branch** `main`
- **Delivery** `17dadbb1c139ca92f078b7fe03239d20e1f8daa6` on `origin/main`.
- **Authorization** Continued experimental integration, using private environments for failure injection.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Inspect the [read-only NetworkManager Wi-Fi pilot](../audits/2026-12-04-straight-bar-wayland-host.md#read-only-networkmanager-wi-fi-pilot).
   Verify whether a temporary copy of the shell with a failing adapter
   import shows fixture networks when `MYARCH_WIFI=networkmanager`.
2. Keep the opt-in radio read-only on adapter loading failure, with the
   unavailable panel state. Distinguish loader failure from a successfully
   loaded adapter reporting an unavailable service. Keep the default
   fixture and the normal NetworkManager path.
3. Verify the opt-out, missing-module, and unreachable-bus paths in
   isolation. Check the working notebook NetworkManager route with an
   aggregate read-only comparison. Rerun the straight-bar Qt suite.

## Last completed round

The read-only Monitors pilot was published in `b85c687` and reviewed
in `f0ece19`.

## Result

The [loader error audit](../audits/2026-12-04-straight-bar-wayland-host.md#adapter-import-failure)
records the faulty fixture fallback and the corrected missing-import,
unreachable-bus and opt-out cases. The notebook aggregate read-only check,
the targeted Qt lint, and all 23 straight-bar Qt checks passed.

## Review

Compared the delivery with `f0ece19`. The opt-in loader returns an
unavailable, empty status object if its item is missing. The Qt object
provides the change-signal contract required by the panel's Connections.
The default path leaves the loader inactive and the panel uses fixtures.
The captured missing-import and unreachable-bus messages were distinct.
No changes were made to the actual NetworkManager adapter or its API calls.
`git diff --check` passed.
