# Current task — Foot terminal reset

- **Round** `foot-terminal-reset`
- **Status** Completed — waiting for the owner’s new terminal design direction
- **Comparison base** `0e85b7f` on `main`
- **Plan checkpoint** `8fd0d17`
- **Next actor** Owner

## Owner instruction and authorization

> não gostei de nada. Dele todas as nossas modificações até aqui (incluindo as prévias) e vamos começar do zero de novo.

The owner rejected the terminal work and authorized removing the terminal
appearance, prompt and animation changes, including previews. Restore the
Foot configuration, font and Bash integration to their verified
pre-terminal-work state while preserving unrelated configuration and theme
integration. Remove the preview launcher and experimental executable, plus
rejected project-owned terminal implementation and tests. Keep historical
evidence in Git. Verify Foot configuration, prompt startup, launcher removal
and default terminal selection. A new appearance direction is not yet
specified.

The [previous round at revision 0e85b7f](https://github.com/PedroAugustoOK/myarchlinux/blob/0e85b7f/docs/project/current-task.md)
records the original instructions, implementation and findings as historical
evidence. The former preview and next actions were superseded by the owner's
reset instruction.

## Result, verification and next action

The installed Foot configuration, font include and `.bashrc` now match the
verified pre-terminal-work backups byte for byte. The terminal appearance
include, custom prompt, animated Foot executable and launcher entry were
removed. The rejected implementation, preview assets and their dedicated
tests were removed from the working tree. Selected temporary preview and
build files and obsolete preview copies were also removed. Historical
project evidence remains available through the published revision above.
The existing theme and typography integration, Foot package and terminal
selection remain in place.

`foot --check-config`, `bash -n ~/.bashrc` and an interactive Bash prompt
check passed. Gio no longer found the preview desktop entry;
`xdg-terminal-exec --print-id` returned `foot.desktop` and `pacman -Q foot`
returned `1.28.0-2`. The three focused typography tests passed. Existing
terminal windows must be reopened to load the restored settings. Review
confirmed the font and shell backups match the installed baseline and that
the removed files were the recorded terminal work. A complete repository
suite was not rerun for this removal; the previous round recorded its unrelated
failures.

The next action is for the owner to specify the new terminal design direction
before implementation. Do not resume the rejected preview.
