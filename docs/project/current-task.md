# Active development round

- **Round** `straight-bar-clipboard-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `1652020f9aa6e0a0dbd4f28c7912b3603ee06cd8`
- **Work branch** `main`
- **Delivery** A searchable clipboard design preview, verification and captures.
- **Next actor and action** Codex implements the clipboard surface with sample data.
- **Authorization** The owner asked to continue the design sequence. The clipboard is the next surface in the shared OSD and clipboard reference set.

> Vamos seguir

## Plan

- Build a centered square panel with a searchable list and a text, link
  or image preview. Use a switchable single pane in compact windows.
- Give the search field initial focus and support arrow selection, Enter
  to simulate copying, and removal of sample entries.
- Open with F3 in the Qt preview and IPC in the experimental host. Keep all
  clipboard data local to the sample and publish tested captures.
