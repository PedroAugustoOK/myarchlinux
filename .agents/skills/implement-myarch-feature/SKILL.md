---
name: implement-myarch-feature
description: Implement or review a feature in the MyArchLinux shell or desktop integration. Use for MyArch panels, menus, inputs, motion, Sharp and Rounded geometry, hardware capability handling, and runtime validation.
---

# Implement a MyArch feature

Read the [implementation guide](../../../docs/project/implementation-guide.md)
for the interaction contract, hardware states and validation matrix. Start
the round through [AGENTS.md](../../../AGENTS.md) and the
[active task](../../../docs/project/current-task.md).

1. Trace the existing user entry point through the shared control, runtime
   adapter and saved state. Use the [design handbook](../../../docs/design/README.md)
   to find the nearest precedent and identify what the requested change affects.
2. Keep applied choices, navigation focus and hover distinct. Check both
   corner styles and relevant output sizes. Detect capabilities from the
   adapter and cover unavailable, read-only and failed operations.
3. Select the guide's checks that match the change. Use private Wayland for
   compositor behaviors such as focus, mapping, scaling and surface teardown.
   Record fixture and live evidence separately in the active round.
   Follow the [repository workflow](../../../docs/project/CHATGPT.md#development-and-review)
   for review, authorized deployment and recovery.

For additions near the clock, use `TopBar`'s shared status slot and gap.
Check the visible edges on both sides of the clock in regular and compact
layouts, with optional indicators hidden and shown together. Confirm the
clock stays centered when it fits and the active workspace stays visible.
[Shell alignment rules](../../../docs/design/shell.md)

For a new palette, theme port or theme artwork, use
[$create-myarch-theme](../create-myarch-theme/SKILL.md) and the
[theme authoring guide](../../../docs/design/themes.md). For a new machine,
use the [clean Arch handoff](../../../docs/project/machine-handoff.md).
