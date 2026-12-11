# Active development round

- **Round** `hyprland-swap-bindings`
- **Roadmap item** [Hyprland desktop configuration](../../ROADMAP.md#development-phases)
- **Status** `Authorized`; next actor: Codex
- **Comparison base** `a1446bbfc37d2180dc1e8e8bd9435917639dd79f`
- **Work branch** `main`
- **Previous round** [Published shortcut recovery](https://github.com/PedroAugustoOK/myarchlinux/blob/a1446bbfc37d2180dc1e8e8bd9435917639dd79f/docs/project/current-task.md).

> Adicione as seguintes binds:
> File manager padrão: Super + Shift + F
> Alternar posição das janelas na workspace: Super + Shift + (setas do teclado)

## Authorization and plan

The owner authorizes the specified shortcuts and their installation in the
MyArch session. Super+Shift+F already calls the configurable default file
manager and is registered once in the active compositor; preserve and verify
it. Bind Super+Shift+arrows to swapping the focused window with its neighbor
in that direction, using the Hyprland 0.57 Lua dispatcher. Preserve all existing
bindings and the user-owned override.

Publish the plan first; implement and document the four shortcuts; verify the
real dispatcher's behavior with isolated tiled windows and check all key
registrations, duplicate combinations, default file-manager resolution and
user override precedence. Test the reversible one-file deployment and final
reload in a private compositor. Then deploy with the established backup,
verify active bindings and errors, preserve monitor scale and report physical
acceptance separately. Record tests, result, review and next action.

## Tested checkpoint

- Super+Shift+F already resolves the configured default file-manager role and
  was registered once in the existing session. Added four directional swap
  bindings using Hyprland 0.57's [documented swap dispatcher](https://wiki.hypr.land/0.57.0/configuring/core/dispatchers/#window).
- The private nested compositor deployed the revised single module, made a
  backup and reloaded. The inventory showed each of the four swap combinations
  once with the swap dispatcher and retained all previous keys. Two disposable
  tiled Foot windows exchanged coordinates when the dispatcher was invoked;
  this confirms the operation separately from key registration. The user
  override, error recovery and reload checks passed. Six focused deployment and
  application-role tests passed.
- **Next action:** install the tested revision, then explicitly reload and
  inspect the live inventory, default file-manager binding, configuration errors
  and output scale. Physical key delivery remains an owner check.
