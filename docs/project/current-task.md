# Active development round

- **Round** `clipboard-integration`
- **Status** Authorized. Implementation in progress.
- **Comparison base** `c347bb2445e9a1e2b12e7e8cd69dc37ff7e1e32e`
- **Previous round** [Capture stdin correction](https://github.com/PedroAugustoOK/myarchlinux/blob/c347bb2/docs/project/current-task.md).

> Agora vamos implementar o copiar e colar. Deixei um documento na pasta Downloads

## Plan

Implement the requested Omarchy-inspired universal copy and paste keys and
clipboard history, using the supplied document as a behavioral reference.
Inspect the actual Hyprland API and use a privately stored history backend
with sensitive-source handling, limits and reversible controls. Integrate the
existing clipboard panel, preserve native shortcuts and personal overrides,
and expose the requested history shortcut. Test with synthetic clipboard data,
a private Wayland compositor, application and terminal targets, cancellation,
privacy, restart and failure cases. Deploy with backup and verify the live
session without reading or publishing private clipboard contents. Record
limitations and physical acceptance separately.
