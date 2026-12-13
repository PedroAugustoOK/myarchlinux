# Active development round

- **Round** `foot-line-animation-investigation`
- **Comparison base** `29fe2d3`
- **Status** Prompt animation deployed, isolated Foot animation prototype under review

> vamos colocar linha decorativa do prompt, saída dos comandos e rolagem do conteúdo. Não precisa de contorno da janela.

## Plan and authorization

Implement and test a short decorative prompt line for interactive Foot sessions. Investigate the requested output and scrolling animation against installed Foot capabilities and terminal semantics. The owner has been asked whether output animation should apply to every command or selected commands and which scrolling events should animate. Preserve interactive applications, pipelines, terminal input and the existing desktop. Develop isolated tests and a reversible change, then publish verified results and document any remaining technical choices.

## Checkpoint

The plan was published as `7d00c24`. The decorative line now draws in four frames once on opening an interactive Foot Bash session. It finishes before Readline starts and does not consume input. ANSI color 5 follows the existing Foot theme. The effect adds three short `sleep` processes and 75 ms of intentional delay at initial shell startup. Commands and their output are not wrapped. Existing windows are unchanged until reopened. The previous prompt was verified and backed up in `~/.local/state/myarchlinux/backups/foot-line-VCrTgiWr/bash-prompt.bash` before the reviewed replacement was installed.

Three isolated PTY tests passed for the animation, command output, other terminal behavior and noninteractive Bash. One synthetic isolated PTY measured about 92 ms to the first Foot prompt including Bash startup and the intentional animation. An isolated compositor rendered the final state with an actual interactive Bash prompt. `foot --check-config` passed. Physical review and interrupted shell startup remain open.

The installed Foot 1.28 configuration exposes scrollback speed controls and cursor blinking but no documented setting for animating arbitrary command output or pixel-smooth scrolling. Output can contain terminal control sequences and applications such as Neovim require interactive terminal behavior. The owner was asked whether to animate selected commands or investigate all output, and whether scrolling means navigation, incoming lines or both. No approach was applied to those two parts pending the answer. Next resume with the owner's response, investigate and test the selected scope without replacing Foot or modifying existing shell semantics silently.

## Owner direction and continuation

> - Em toda saída possível, aceitando estudar uma alteração no Foot.
> - Nos dois casos

Investigate Foot's renderer and scroll implementation for output and history navigation, using an isolated build and synthetic content. The owner authorizes studying a Foot modification. Keep the installed Arch package and existing configuration intact during the investigation. Verify sources and license, document implementation options and risks, and publish the findings and exact next action.


## Foot source study

The owner selected all feasible command output and both kinds of scrolling. The [source study](../audits/foot-renderer-animation-study.md) records the MIT-licensed upstream revision, exact paths, source findings, isolated build and diagnostic results. An isolated modified binary produced diagnostic logs for synthetic output and keyboard history navigation, and the one upstream configuration suite passed. No renderer animation was implemented, benchmarked or applied, and no personal terminal content was used. The installed Arch Foot package remains unchanged. The next bounded task is an isolated visual prototype for one-line history scrolling with frame and compatibility tests, then output scrolling and text transitions.


## Isolated prototype checkpoint

After the source study, developed and retained an [MIT-licensed experimental patch](../../experiments/foot-animation/README.md) and two private Wayland tests. It emits one halfway frame for a narrow one-line full-height normal-screen scroll, for both output and history. The diagnostic run recorded 28 output frames and one history frame. The upstream configuration suite passed. The final screenshot matched the unmodified system Foot in six runs; another run differed by 2,553 RGB bytes, with the cause unresolved. The test remains strict. The prototype is not installed and does not yet implement a timed animation, non-scrolling text animation or all requested cases. Next investigate the image discrepancy and validate intermediate frames, then implement timed interpolation and test sustained output, mouse, selections, cursor, IME, resize, scales, sixel, full-screen apps and performance before any installation.


## Follow-up on screenshot discrepancy

Repeated the final-frame probe with optional synthetic screenshot artifacts. Captured mismatched frames showed the baseline still at the bottom of history while the prototype had moved up a line. The virtual key had not reached the baseline window. The revised probe waits for the known scrollback indicator before comparison, retries an undelivered key and fails when the indicator does not appear. Five consecutive revised comparisons matched all 2,764,800 RGB bytes. The cause of this observed discrepancy is the test setup; this does not establish general rendering correctness. The prototype remains isolated and limited to one intermediate frame. Next validate that intermediate frame, implement timed multi-frame movement, and cover the output, input and rendering cases in the study before considering deployment.

## Owner authorization to continue

> faça tudo.

Continue the full requested work: build a timed and configurable Foot animation for output and history navigation, broaden supported cases and cover rendering, interactive apps, selection, resize and scaling in isolated tests. Measure against a comparable baseline and prepare a reversible side-by-side trial. Preserve the system Foot and current default while validating. Record exact outcomes and any unverified behavior. Publish the plan before implementation.
