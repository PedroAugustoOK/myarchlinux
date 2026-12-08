# Active development round

- **Round** `colloid-launcher-icons`
- **Roadmap item** [Arch Linux desktop integration](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `2b1cfb845a0155cd788b6d79a031c35123cb1e1f`
- **Work branch** `main`
- **Next actor and action** The owner can open the AppLauncher with Super+Space and review the application icons on the notebook.
- **Authorization** The owner selected Colloid for the AppLauncher after confirming the notebook's icon packages and missing catalog integration.

> Vamos usar os ícones do Colloid.

## Plan

- Review the versioned Colloid source and Arch packaging. Install the default Colloid variant for the notebook's MyArch user.
- Carry the desktop entry's icon into the launcher and resolve named icons through Colloid, with an application icon or visual fallback where needed. Preserve the launcher layout and activation.
- Exercise icon selection and decoding in an isolated runtime, verify the notebook configuration reload and publish the result.

The [previous handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/2b1cfb8/docs/project/current-task.md) records the live window design and verification.

## Result and verification

- The default Colloid icon set is installed for the notebook user, including
  its linked Light and Dark directories. The release archive tag
  `2026-08-10` matched the SHA-256 in the reviewed
  [Arch packaging recipe](https://aur.archlinux.org/cgit/aur.git/tree/PKGBUILD?h=colloid-icon-theme).
  The theme was staged in isolation using the recipe's icon-cache adjustment.
  The installed directories retain the upstream license. No icon assets
  were copied into the project.
- The application catalog now exports declared icon names and encodes
  absolute icon paths as local file URLs. The AppLauncher resolves names
  through the Colloid theme selected by its Quickshell entry points.
  Colloid inherits Hicolor for application-supplied icons. The existing
  marker covers absent and unreadable icons.
- The straight-bar suite passed ten Python entries and 43 Qt cases, including
  named and absolute desktop-entry icons, image decoding and the missing
  icon marker. A private Hyprland and Quickshell run decoded a Colloid-only
  Firefox icon, a local icon path with spaces, and the real Foot and Kitty
  catalog icons. An unknown name used the existing marker.
- A fresh Quickshell process mapped the notebook bar and wallpaper in the
  same Hyprland session. Icon preferences are scoped to MyArch's Quickshell
  entry points. The user-level Colloid directories are independent of the
  shell and can be moved out of the XDG icon location to roll back the
  local installation.
