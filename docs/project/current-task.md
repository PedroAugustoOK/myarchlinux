# Current task — Foot prompt and readability

- **Round** `foot-prompt-readability`
- **Status** Authorized
- **Comparison base** `66815b3` on `main`
- **Next actor** Codex

## Owner instruction and authorization

> Comece pelo prompt e leitura.

The owner selected the proposed prompt and readability work. Implement a
minimal two-line Foot Bash prompt showing the working directory, a Git branch
when available, and a theme-colored marker. Preserve input handling and shell
hooks; do not evaluate directory or branch names as shell code. Inspect the
existing font metrics and adjust line spacing only if it provides a modest
increase without clipping. Keep existing color and selection theme integration.
Publish the plan before implementation. Back up changed installed files,
validate the Foot configuration and interactive Bash behavior in disposable
sessions, and document physical review and recovery. The [previous round](https://github.com/PedroAugustoOK/myarchlinux/blob/66815b3/docs/project/current-task.md)
records the existing terminal settings.
