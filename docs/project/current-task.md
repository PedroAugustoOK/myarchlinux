# Active development round

- **Round** `straight-bar-design-reference-baseline`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex uses the archived Wi-Fi and Bluetooth references for the next straight-bar visual comparison.
- **Comparison base** `3103c64d7d6d0d019f742da3ba4001f473be7159`
- **Work branch** `main`
- **Delivery** The commit that publishes the design baseline and reference archive.
- **Authorization** The owner set the straight bar as the current project focus, limited the phase to design, and requested that the MyArch previews be added to the repository.

> Vamos trabalhar somente na bara reta por agora.
> O island deve ser somente para aprender como trabalhar com Quickshell. Estamos entrando na fase de construção do nosso quickshell próprio.
> Ele será baseado nos previews que coloquei na pasta em ~/Downloads/MyArch (Coloque no repo). Por enquanto somente design.

## Plan

- Inventory and import the visual previews into the design documentation.
  Preserve the original files and document source and usage.
- Record the straight bar as the only active design track. Keep the Island
  work available as Quickshell learning material.
- Carry forward the owner's confirmed bar decisions and index suggested
  surfaces for later design rounds. Keep behavior and runtime integration
  outside this round.


## Result and verification

- Added 19 owner-supplied visual previews to the [reference index](../visual/straight-bar/README.md).
  The archive contains 13 PNGs, five SVGs and one HTML mockup. The two Markdown
  study files remain outside the visual collection.
- Verified every imported file against its source by SHA-256. Decoded all
  PNGs, parsed all SVGs and checked the local index links.
- Recorded the [design scope decision](../decisions/0003-straight-bar-design-scope.md)
  and aligned the README, roadmap, project state and working instructions.
  Island and existing runtime evidence remain available for study.
- The existing straight-bar Qt preview passed all 23 checks.
