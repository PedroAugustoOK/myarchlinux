# Active development round

- **Round** `myarch-clean-arch-initial-configuration`
- **Roadmap item** [Initial MyArch configuration plan](arch-reinstall.md#initial-myarch-configuration-plan)
- **Status** `Authorized`
- **Comparison base** `8e6dc1b`
- **Work branch** `main`
- **Next actor and action** Codex verifies the recovery path and carries out the initial setup and local pilot checks.
- **Authorization** The owner authorized executing the remaining setup plan, including its system and session changes. Authentication material supplied separately is omitted.

> Fiz login no github.
> Execute os resto do plano de ação. Você tem permissão e acesso total a tudo.

## Plan

- Synchronize the existing local commits and set clone-local Git identity and authentication.
- Verify the local seat, stock boot and SSH recovery. Save private copies of existing configuration, then migrate DNS with the existing rollback procedure.
- Compare installed packages with the minimal base and exercise local audio and Bluetooth with available hardware.
- Prepare a standalone Hyprland candidate and validate its configuration, session and keyboard workflow. Exercise the MyArch bar in the foreground without making it a startup component.
- Record which physical checks were observed and publish the verified configuration and remaining checks.

## Checkpoint

GitHub CLI authentication worked. The clone now uses the authenticated
account's GitHub no-reply commit identity and a clone-local credential helper.
The initial plan and inventory reached remote `main` at `8e6dc1b`.
The [previous inventory](https://github.com/PedroAugustoOK/myarchlinux/blob/47eb2f5/docs/project/current-task.md)
contains the original preflight results.
