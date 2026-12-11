# Active development round

- **Round** `live-shortcut-window`
- **Roadmap item** [Project-owned Quickshell and desktop integration](../../ROADMAP.md#development-phases)
- **Status** `Completed`; next actor: owner (physical shortcut window review)
- **Comparison base** `8ec35cfaf4d877966b6cbcde14568a3ea0819e2b`
- **Work branch** `main`
- **Previous round** [Published binding delivery](https://github.com/PedroAugustoOK/myarchlinux/blob/8ec35cfaf4d877966b6cbcde14568a3ea0819e2b/docs/project/current-task.md).

> Deixei uma pasta na pasta de Downloads. 
> Veja o exemplo da janela de atalhos. Implemente ela com os atalhos presentes no sistema agora.
> Existe uma forma segura dela atualizar automaticamente? Se sim, implemente.

## Authorization and plan

The owner authorizes a live, project-owned shortcuts window based on the supplied
`~/Downloads/NOVOS/atalhos.png`, with safe automatic updates. Use the sharp
layout, current MyArch palette, search, keyboard navigation and a centered,
independent surface. Open it from the existing central menu; retain existing
shortcuts. The reference labels are examples and do not supersede the active
bindings.

Read Hyprland's registered binds using its read-only JSON interface when the
surface is open, without running or exposing shortcut commands. Add human
readable descriptions to MyArch's actual binding declarations; show unknown or
undescribed user bindings honestly instead of guessing commands. Respect user
bindings, keycodes, submaps and duplicate combinations, bound data and query
time, and show an explicit unavailable state on failure. Refresh while open and
stop polling when closed. User-provided text must render as plain text.

Publish this plan first. Verify the adapter with synthetic data including
untrusted descriptions, unavailable compositor, changing bindings and overrides;
test Qt keyboard/search/compact behavior and real private Hyprland lifecycle,
including reload and current descriptions. Deploy with private backups, inspect
automatic reload and actual window and live data, preserve monitor scale, and
record review and rollback. Keep physical-seat visual/keyboard acceptance
separate; do not collect or publish private user commands or configuration.

## Tested checkpoint

- Implemented the [shortcuts window](../visual/straight-bar/shortcuts/README.md)
  and read-only bounded inventory; the owner's reference SHA-256 is recorded
  there. MyArch binds now carry their own descriptions. Undescribed bindings
  remain visible without revealing or guessing command arguments.
- The isolated Qt suite passed 54 cases, including wide/compact menu routing,
  search, keyboard navigation, empty results and plain-text rendering. Five
  targeted Python cases passed for filtering, keycodes, hostile descriptions,
  timeout, size limit, query failure and disposable snapshot deployment.
  The private Hyprland test verified live changes, unknown user descriptions,
  no command leak, closing and reopening, and no polling while closed. A private
  scale probe checked all surfaces, including this one, at 1, 1.25, 1.5 and 2;
  its synthetic screenshot is in the guide. No personal shortcuts were saved.
- The installed shell and binding files match the recorded comparison base;
  new targets do not exist. The reviewed shell deployment stages from the
  installed snapshot, exchanges directories atomically and preserves its old
  contents. The binding helper backs up and replaces only the binding module.
  The complete repository suite is still running.
- **Next action:** capture current output scale before changing watched files,
  install the reviewed descriptions and staged shell with separate backups,
  verify the actual Quickshell reload and live panel, restore scale if necessary
  and document recovery and the full test result.

## Delivery and review

- **Status** `Completed`; the implementation checkpoint is `11b7031`. The
  installed shell and Hyprland modules match the reviewed files. The owner can
  open the window through **Configuração → Atalhos de teclado** in the central
  menu. The design, reference hash, update and recovery instructions are in the
  [shortcuts guide](../visual/straight-bar/shortcuts/README.md).
- The actual session registered 61 bindings with 61 descriptions, zero duplicate
  combinations and no Hyprland configuration errors. Opening the new surface
  through IPC produced the expected layer; its live rendered window showed the
  current shortcuts, and closing removed the layer. The installed read-only
  adapter reported the expected 61 entries. A second observation after closure
  found no inventory process at either end of a 3.5-second interval. The
  private nested test established dynamic updates, an undescribed user binding,
  no command leakage, close/reopen and no polling while closed. Physical-seat
  keyboard and visual acceptance remain open.
- Before changing watched files, the active monitor scale was captured at 1.0.
  The Hyprland description installation and explicit reload completed; the
  original scale was restored and checked. The shell was exchanged from a
  staged copy of the installed snapshot, preserving unrelated deployed files.
  The live Quickshell reloaded, and its recent log contained no TypeError,
  ReferenceError or binding loop messages. The existing Qt/Quickshell version
  warning is unchanged.
- Recovery snapshots are `/var/backups/myarch-hyprland/bindings-eup8er44` and
  `/usr/local/share/myarchlinux/resource-backups/shortcut-window-nlvcpnxc`.
  The guide gives comparison, rollback, watcher and monitor-scale instructions.
  No user override was modified and no personal bindings or command arguments
  were saved to the repository.
- **Verification:** the Qt straight-bar suite passed 54 cases; five targeted
  Python checks passed for conversion, bounds, failure and snapshot exchange.
  The private Hyprland test passed including before/after comparison of keys,
  dispatcher types and flags (opaque dispatcher arguments cannot be compared
  this way), live update and output lifecycle. The private scale probe passed at
  1, 1.25, 1.5 and 2. The complete `python -m unittest discover -s tests -v`
  run completed 73 entries in 116.053 seconds with the previously documented
  three failures, two errors and three skips in historical Island and missing
  ImageMagick/Minflair inputs. The final private comparison ran after that suite.
- **Review and next action:** the owner reviews appearance, scrolling and
  keyboard use on the physical notebook. If a user-defined binding lacks a
  description, the panel intentionally labels it as undescribed; add a
  description to the binding for a meaningful label. Registered Hyprland binds
  are in scope; application-internal shortcuts are not discovered.
