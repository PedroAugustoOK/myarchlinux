# Active development round

- **Round** `hyprland-swap-bindings`
- **Roadmap item** [Hyprland desktop configuration](../../ROADMAP.md#development-phases)
- **Status** `Completed`; next actor: owner (physical shortcut review)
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

## Delivery and review

- The delivering implementation is `6b9718f`; the current installed MyArch
  and defaults modules match that source. The source and a private desktop-entry
  test establish that Super+Shift+F invokes the configured `files` role. The
  live compositor registers that exec binding exactly once, and read-only
  default resolution selected Nautilus. Hyprland exposes an opaque dispatcher
  argument, so the live inventory alone does not prove its command or physical
  key delivery.
- The four Super+Shift+arrow bindings each register once as a swap dispatcher.
  A private compositor with two disposable tiled windows verified the rightward
  dispatcher actually exchanged their coordinates; all four bindings were
  separately inspected. Existing focus and all 20 workspace bindings remain
  registered. The live inventory has 61 unique combinations and no configuration
  errors. The user override was not changed. Physical keyboard and multi-window
  acceptance on the owner's seat remain open.
- The reviewed helper installed one changed module and backed up both former
  files to `/var/backups/myarch-hyprland/bindings-vq8n331c`. Automatic reload
  during replacement changed the output scale to 1.5 before the explicit reload
  check. The previous handoff recorded 1.0, which was restored; 1.0 was verified
  afterward. The exact pre-install scale was not sampled, so preservation across
  the first automatic reload cannot be claimed. Future deployments must capture
  scale **before** writing watched files.
- Six targeted Python checks passed. The private Wayland test exercised the
  helper, backup, explicit reload, key inventory, actual tiled swap and user
  override behavior. See the verification entry below for the full suite.
- **Review and next action:** owner physically checks Super+Shift+F and the
  four swap directions. A swap needs an eligible neighboring window; the tested
  behavior is for tiled windows. If a specific direction or window arrangement
  differs on the physical seat, record it before selecting a correction.

### Full-suite verification

`python -m unittest discover -s tests -v` completed 68 Python entries in
115.916 seconds, with the same previously recorded three failures, two errors
and three skips: missing ImageMagick in capture checks, historical Island
compact focus and Noto Sans expectations, and missing Minflair audit inputs.
The targeted Hyprland and private compositor checks above passed. These results
are not physical keyboard acceptance.
