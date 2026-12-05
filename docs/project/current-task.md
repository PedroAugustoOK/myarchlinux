# Active development round

- **Round** `straight-bar-networkmanager-wifi-read-pilot`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex presents verified NetworkManager Wi-Fi state in the existing panel.
- **Comparison base** `4c14f278f2de7367d7f15332ab2615d9434bd005`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** The owner authorized continued integration and requested a published checkpoint near the usage limit.

> você tem autorização total para fazer tudo. Siga e verifique o limite de cinco horas, se chegar perto do fim autualize o repositório e tudo que for preciso para eu continuar em outra sessão.

## Plan and verification

- Add an opt-in, read-only Quickshell NetworkManager adapter. Expose radio
  availability, the current connection and cached networks with signal.
- Keep demo-only network actions in the standalone prototype. The read view
  shows only observed fields and performs no scan request, connection change
  or DNS edit.
- Check the adapter against the notebook's current NetworkManager state
  without recording real network identifiers. Verify the panel and absent
  service behavior and publish the next precise integration step.
