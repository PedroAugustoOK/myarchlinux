# Active development round

- **Round** `install-greetd`
- **Roadmap item** [Graphical login](../../ROADMAP.md#development-phases)
- **Status** `Prepared`
- **Comparison base** `453b8ef2d5a65d1746193f99165c6a7151c7fb2c`
- **Work branch** `main`
- **Authorization** The owner requested installation and configuration of greetd.

> Intale e já configure o GreetD.

## Plan

- Install Arch's greetd and Cage, deploy the greeter and session assets, and configure the dedicated account and keyboard.
- Validate real PAM and the graphical greeter on a spare VT while preserving tty1, the existing desktop and SSH. Verify rollback and logind power authorization.
- Enable greetd on startup after verification. Record the exact state and recovery steps.

[Previous round](https://github.com/PedroAugustoOK/myarchlinux/blob/453b8ef/docs/project/current-task.md).
