# Active development round

- **Round** `foot-line-animation-investigation`
- **Comparison base** `29fe2d3`
- **Status** Separate timed Foot preview deployed, physical and compatibility review pending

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


## Timed preview delivery

Owner continuation plan published as `f9d3ba1`. The [timed prototype](../../experiments/foot-animation/README.md#timed-preview) adds 90 ms text and scroll transitions with environment-variable controls. It suppresses animation during rapid output, avoids effects on the alternate screen and active selections, and retains row-quantized touchpad input. It is an experimental preview with assertions, not a replacement for the Arch package. Rebuilding from the documented tag and patch is required after upgrades.

The `foot_timed_*.py` tests used private Labwc or nested Hyprland sessions and synthetic output. Captures at 500 ms duration differed at intermediate and final frames for text and history scroll; a final screenshot matched an identically built unmodified Foot. Neovim successfully edited and saved a disposable file. Unicode and escape sequences, alternate screens, partial scroll regions, 50,000 lines, repeated screen switches and sixel requests exited successfully. A pinned MIT-licensed wlr protocol fixture drove virtual pointer selection and mouse-wheel history navigation. Four scale changes kept the preview alive. These checks do not prove correct pixels for all cases or physical touchpad, IME, long-running apps, selection during motion or real monitor behavior.

For 400 synthetic lines at 3 ms intervals in an isolated compositor, three baseline CPU samples including the child were 377, 395 and 362 ms; three preview samples were 386, 387 and 394 ms. Wall times were approximately 1.9 seconds. A repeated run using the repository benchmark measured 362–378 ms CPU for the baseline and 390–407 ms for the preview. Prior to burst suppression, the preview used 678–689 ms CPU against 364–379 ms baseline. Debug and non-PGO builds were compared on the same machine; no conclusions about battery, live input latency or every workload follow. Upstream Meson configuration tests passed.

Installed the tested preview as `~/.local/share/myarchlinux/foot-animated-preview/foot` with SHA-256 `78943284377bfd1ea2b5f00dde33c2761357bc5bb846899c888d74fada40a5c1`, plus a new `~/.local/share/applications/myarch-foot-animated-preview.desktop`. The executable matched the isolated tested build, `desktop-file-validate` passed and the preview appeared in a catalog query using the live shell environment. A synthetic preview window appeared in the active Hyprland session and was closed. `xdg-terminal-exec --print-id` still returned `foot.desktop` and `pacman -Q foot` remained `1.28.0-2`.

## Review, recovery and exact next action

The preview is available as **Foot animado (prévia)** in the app launcher. The normal Foot and Super+Enter remain unchanged. Compare the two newly created paths against the recorded binary hash and local edits before retiring them; no removal of the Arch package or terminal configuration is needed. The [experiment guide](../../experiments/foot-animation/README.md#timed-preview) records the source license, options, tests and limitations. Next perform physical visual review using the preview, then resolve alternate-screen, mouse/touchpad, selection during movement, IME, partial-region rendering and latency/battery measurements before considering the default terminal.

## Owner feedback and Minflair comparison

> não vi nenhuma animação no terminal.
> Veja o que essas dots fazem com o terminal e o que é possível fazer com o nosso. (https://github.com/t4lentles5/minflair)

The [comparison](../audits/minflair-terminal-comparison.md) records the inspected Minflair revision, its Kitty cursor trail, themed Starship prompt, compositor transitions and separate package-manager console. It distinguishes source findings from tests. Confirmed the MyArch preview binary is unchanged and the standard terminal remains `foot.desktop`; no current Foot process was visible, so the user's earlier launch route is unknown. Repeated synthetic tests against the installed preview, including a separate 500 ms visual-frame test. The current prototype does not implement the cursor trail present in Minflair and the physical visibility of its 90 ms effects remains unverified. No terminal settings were changed during this comparison. Next create and test a Foot cursor-trail prototype if the owner wants that effect, and separately address the current preview's visibility without assuming every fast output should be animated.

## Owner direction and Minflair-inspired preview plan

> fiz o teste do pelo foot animado pelo applauncher. 
> Tente deixar nosso terminal o mais parecido possível com o do Minflair

Comparison base `0e16bf2`. The owner confirms testing the launcher preview and authorizes bringing the Foot preview closer to Minflair. Implement and validate a visible cursor trail in the separate MIT-licensed Foot experiment, inspect the Minflair prompt and proportions, and adapt the preview where practical without changing the selected terminal. Test synthetic cursor movement, interactive behavior, rendering and the existing preview checks. Preserve and document a reversible copy before updating the existing launcher preview. Record source distinctions, limitations, review and the exact next action. Publish this plan before implementation.

## Minflair-inspired preview delivery and review

Plan published at `3d10294`. The [experiment](../../experiments/foot-animation/README.md#minflair-inspired-cursor-and-appearance-preview) now implements a 180 ms theme-colored cursor trail in the experimental Foot renderer, including the alternate screen, and keeps the logical cursor current. The launcher preview selects JetBrainsMono Nerd Font 11, 16-pixel padding and a two-line Bash prompt inspired by Minflair's Starship configuration. The simplified Git label omits status and detached HEAD. Other shells keep their own prompts. No Kitty terminal or Starship dependency was added.

The private Labwc [cursor test](../../tests/wayland/foot_cursor_trail.py) observed intermediate and settled frames on normal and alternate screens at a deliberately extended 800 ms duration. The normal default is 180 ms and requires owner visual review. The existing text and scrolling frame tests passed, the synthetic final screenshot matched the same-options Foot baseline byte for byte, Neovim edited and saved a disposable file, and virtual mouse selection and wheel history navigation passed. Synthetic Unicode, alternate screens, partial regions, sustained output, rapid switches and sixel requests exited successfully. The upstream Meson configuration test passed. Four isolated prompt tests passed, including preview Git output and noninteractive behavior. The installed launcher entry passed `desktop-file-validate`, was found by Gio and its binary matches the tested build. The standard terminal remains `foot.desktop`.

A three-sample synthetic benchmark measured baseline 350–383 ms and preview 373–400 ms CPU including the child process, with approximately 1.9 seconds wall time. The headless benchmark did not establish keyboard focus, so it does not measure the cursor trail itself. This limited result does not establish real input latency or battery use. The renderer forces full-view repaints during animation; cursor overlays combined with selection, scroll, IME, multiple outputs and sustained interactive use need further review. The implementation is an independent visual approximation, not Kitty's trail implementation. The preview has assertions and remains separate from the Arch package.

The prior preview binary, desktop entry and Bash prompt are saved at `~/.local/state/myarchlinux/backups/foot-minflair-preview-TpHBeIR5/`; the updated binary SHA-256 is `cab3d1e840cebaea45ea8daf1fdbb10690c6a18bc80b17672a42fe1a14eae4a6`. Review checked the source patch against upstream, tested patch application, verified existing files against the prior tracked version and compared the installed executable to the tested build. Next the owner should reopen **Foot animado (prévia)** through the launcher and assess the default cursor trail, typography and prompt in normal use. If approved, resolve the listed rendering and performance limitations before considering the standard terminal.

The repository-wide `python -m unittest discover -s tests -v` ran 108 tests in 154.566 seconds and failed with four failures, two errors and three skips. Two capture comparison errors and the capture destination failure reproduced separately because the `magick` executable is absent. Three other failures were in offscreen QML checks for notification focus on resize, notification geometry and Wi-Fi NetworkManager state. These are outside the Foot files changed here; their underlying causes were not investigated in this round. The focused Foot checks above passed.

## Owner direction: reset terminal work

> não gostei de nada. Dele todas as nossas modificações até aqui (incluindo as prévias) e vamos começar do zero de novo.

Comparison base `0e85b7f`. The owner rejects the terminal work and authorizes removing the terminal appearance, prompt and animation changes, including previews. Restore the Foot configuration, font and Bash integration to their verified pre-terminal-work state while preserving subsequent unrelated edits and the existing theme integration. Remove the preview launcher and experimental executable, plus the rejected project-owned terminal implementation and tests. Keep historical evidence in Git, update current documentation and correct links. Verify Foot configuration, prompt startup, launcher removal and default terminal selection; document recovery and the clean baseline. Publish this plan before implementation. A new appearance direction is not yet specified.
