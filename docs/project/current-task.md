# Active development round

- **Round** `straight-bar-wireless-refinement`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `4598070bf939b41ea805de96c7fe11faefc531ca`
- **Work branch** `main`
- **Delivery** The reviewed QML refinement and updated captures.
- **Next actor and action** Codex refines and verifies the existing Wi-Fi and Bluetooth previews.
- **Authorization** The owner approved the proposed refinements to both panels. Volume and Monitors remain follow-up designs.

> implemente as melhorias

## Plan

- Simplify the connected Wi-Fi card. Move detailed metrics and DNS selection
  into the connection details, keeping the available network list prominent.
- Give connected Bluetooth devices and their battery status more emphasis.
  Add a retry action directly on the failed device row.
- Strengthen keyboard focus visibility and restore focus to the originating
  row when going back. Keep Forget visually secondary.
- Preserve the read-only adapters. Exercise compact and wide Qt flows, refresh
  the visual captures and run the repository checks before publication.
