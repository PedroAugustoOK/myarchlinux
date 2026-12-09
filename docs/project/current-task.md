# Active development round

- **Round** `greeter-motion-and-power`
- **Roadmap item** [Graphical login](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `26e3228`
- **Work branch** `main`
- **Authorization** The owner requested animation refinement, the machine user name and shutdown and restart controls.

> ainda precisamos trabalhar mais na animações.
> O "usuário" deve ser o nome do usuário da máquina.
> Além disso precisamos trabalhar nos botões de desligar e reiniciar.

## Plan

- Configure the intended login account explicitly in the greeter deployment example and show the current user in the local preview.
- Add restrained transitions and keyboard-accessible power controls with confirmation for shutdown and restart.
- Verify the UI, simulated actions and greetd protocol and publish the result.

The [previous handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/26e3228/docs/project/current-task.md) records the initial greeter candidate.


## Result and verification

- The local preview uses the current account's home-directory name. The
  greetd example selects the notebook account via `MYARCH_GREETER_USER`.
  The account can still be changed at the login screen.
- Added fade-in and focus transitions and a power menu with separately
  confirmed restart and shutdown actions. The runtime requests the
  corresponding systemd action without interactive authorization.
- The Qt power test passed confirmation, action selection and cancellation.
  The greetd protocol test passed offscreen and under isolated Cage.
  Real power authorization and physical PAM handoff remain to be verified
  during the supervised greetd trial.
