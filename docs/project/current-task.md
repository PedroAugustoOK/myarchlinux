# Active development round

- **Round** `island-tray-keyboard`
- **Roadmap item** [V32-03](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex implements and validates the authorized keyboard contract.
- **Comparison base** `fe3631e604f5451a998957a3329d2fe503403f4d`
- **Work branch** `main`
- **Published checkpoint or delivery** Pending.
- **Authorization** The owner authorized the exact [published prompt](https://github.com/PedroAugustoOK/myarchlinux/blob/7de1cf855b018a813bb717760fdcc8bdb399d4fb/docs/project/current-task.md).

> Autorizo a execução do prompt island-tray-keyboard publicado no commit 7de1cf855b018a813bb717760fdcc8bdb399d4fb, em docs/project/current-task.md. Siga o fluxo do repositório, publique a entrega e me informe o SHA para revisão.

## Rationale

The synthetic tray supports mouse navigation and opens with F7, but the menu lacks a complete keyboard contract. This task can progress in the existing isolated laboratory while V32-01 awaits a viable graphics setup. The previous round's review and acceptance are recorded in `fe3631e:docs/project/current-task.md`.

## Prepared prompt

```text
Execute a rodada island-tray-keyboard (V32-03) do MyArchLinux. A base de comparação é fe3631e604f5451a998957a3329d2fe503403f4d. Leia AGENTS.md, PROJECT_STATE.md, docs/project/current-task.md e o trecho relevante do ROADMAP.md. Conforme docs/project/CHATGPT.md, registre e publique a autorização deste prompt na rodada ativa antes de alterar a implementação.

Implemente a navegação por teclado somente no menu sintético da bandeja do Island. Confira docs/visual/island-tray-menu-experiment.md, PreviewScene.qml, TrayMenu.qml, TrayMenuItem.qml e tests/preview/tst_tray_menu.qml. Reaproveite as rotas existentes de abrir, voltar e ativar.

Critérios de aceitação no laboratório:
- Ao abrir pelo F7 ou pela bandeja sintética, o menu recebe foco e indica a seleção de teclado. As setas para cima e para baixo percorrem itens habilitados, pulam separadores e itens desabilitados e mantêm o item selecionado visível ao rolar.
- Enter abre o submenu selecionado ou aciona um item final pelo mesmo caminho do clique. Seta para a direita abre o submenu selecionado. Seta para a esquerda ou Esc volta um nível e recupera a seleção do item pai. Esc na raiz fecha o menu e devolve o foco à prévia. Menu vazio permite sair sem disparar ação.
- Teste com eventos reais de teclado do Qt, passando pela prévia integrada. Cubra Three-Pill e Single, incluindo um menu longo em janela estreita, um submenu, a restauração de foco após fechar e a preservação da navegação por mouse. As ações devem continuar restritas aos dados fictícios do laboratório.

Mantenha o trabalho no escopo experimental. Preserve as capturas históricas e o código original do Minflair. Não acesse a bandeja real, D-Bus, Hyprland ativo nem configurações do usuário. V32-01 e a integração com o compositor estão fora desta rodada.

Execute python -m unittest discover -s tests -v. Registre os resultados e eventuais skips, atualize o relatório da bandeja e o status de V32-03 conforme a evidência. Atualize a rodada ativa com a primeira ação pendente, publique sem force-push, verifique o remoto e informe o SHA para revisão.
```

## Result and review

Execution, validation and review are pending.
