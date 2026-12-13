# Current task — Foot prompt and readability

- **Round** `foot-prompt-readability`
- **Status** Deployed; physical review pending
- **Comparison base** `66815b3` on `main`
- **Plan checkpoint** `f7ac674`
- **Next actor** Owner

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

## Result and verification

Deployed a minimal two-line [Foot Bash prompt](../../config/bash/myarch-prompt.bash)
with the current directory, Git branch when on a named branch and a marker.
It uses existing terminal palette colors. The branch lookup is read-only and
runs at each prompt; detached HEAD and non-Git directories omit it. The
existing Bash prompt hooks remain intact and other terminals retain their
previous prompt. The [Foot settings](../../config/foot/myarch-settings.ini)
set line height to 13.5 points while retaining the owner's other settings.

A private scale-1 Labwc test measured rows of 17 pixels with default font
metrics and 18 pixels with the chosen height, and a synthetic Foot session
exited successfully with accented, underscored, CJK and emoji text. This is
not a pixel-level clipping check and other scales and fallbacks need physical
review. The candidate and installed Foot configurations passed
`foot --check-config`, Bash syntax validation passed, installed files matched
the tracked files, and the installed interactive Foot Bash loaded the prompt.
Three isolated PTY tests passed for Git and non-Git directories, unchanged
non-Foot and noninteractive behavior, command execution and shell metacharacters
in directory and branch names. Three existing typography tests passed. The
standard terminal remains `foot.desktop`.

Previous `.bashrc` and settings were saved at
`~/.local/state/myarchlinux/backups/foot-readable-NZQXJ32Z/`; recovery is in
the [terminal guide](terminal.md). The first PTY test run incorrectly expected
an uninterrupted marker and space despite a color reset between them; after
correcting the test to detect the marker, all three passed. The full repository
suite was not rerun; the previous general run recorded unrelated failures.
Review confirmed the prompt does not wrap command output or change the theme,
and retains the prior terminal settings. Next the owner should reopen Foot and
review the prompt and readability on the actual display.
