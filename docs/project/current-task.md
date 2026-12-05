# Active development round

- **Round** `straight-bar-wireless-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `0b20a6fed7100f55703db172be47c47ae9ee8684`
- **Work branch** `main`
- **Delivery** The reviewed design and verification commit.
- **Next actor and action** Codex designs and verifies standalone Wi-Fi and Bluetooth panels using the MyArch references.
- **Authorization** The owner requested both designs and readable QML within the current design-only phase.

> Comece a trabalhar. Vamos fazer o design completo desses dois componentes.
> Deixe o código o mais legivel possível, quero poder ler e editar depois.
> Use o mcp do quickshell para melhor compreensão do que está fazendo.
> Você tem permissão total para fazer tudo.

## Plan

- Compare the supplied list, detail and disabled references. Build a shared
  visual frame and independent Wi-Fi and Bluetooth content using fixture data.
- Design the overview, details, radio-off and empty states. Exercise the
  preview controls and keyboard navigation in normal and compact windows.
- Preserve the read-only adapter contract and validate via Qt tests. Consult
  the Quickshell MCP for the panel and Qt APIs, and publish review captures.
