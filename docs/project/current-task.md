# Active development round

- **Round** `centered-launcher-and-radio-previews`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** The owner reviews the centered launcher and independent Wi-Fi and Bluetooth panels in the graphical preview. Codex resumes with the next requested design or visual adjustment.
- **Comparison base** `982bb03f549ec35bdede5d0c3420081d8d849cc2`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Center the keyboard-first launcher and use the Downloads references for separate Wi-Fi and Bluetooth visual fixtures. Preserve the source files and use synthetic data.

> O AppLauncher deve estar centralizado no meio tela, keyboard focused e com pouca interferência do mouse.
>
> Não vamos fazer um control center, mas uma janela para cada opção da bar.
> Deixe os arquivos do Wifi e Bluetooh em Downloads.
>
> OBS: será que é necessário mudar o current task, roadmap, project_state a cada comando? Será que não é melhor fazer isso somente no fim da sessão, ou quando reparar que o limite de cinco horas ou semanal vai acabar? Isso deve economizar tokens.

## Plan and acceptance

- Center the launcher in the preview viewport, focus search on open and protect keyboard selection from passive pointer motion and outside clicks.
- Add separate Wi-Fi and Bluetooth windows from the supplied designs. Wire the matching bar icons. Show enabled and disabled states, Wi-Fi details, and grouped Bluetooth examples with inert controls. Preserve the references and use fictitious connection data.
- Check compact and wide layout and input in Qt offscreen. Publish review captures and a single round handoff.

## Result and review

`F2` opens the [launcher](../../experiments/visual/straight-bar/preview-launcher-centered.png)
at the center of the preview window with keyboard focus in search. Arrow keys
and Enter work without pointer input. Outside clicks leave the launcher and
selection intact. An explicit click on a result still emits the inert action.

The Wi-Fi and Bluetooth bar icons open separate right-aligned panels. The
[Wi-Fi overview](../../experiments/visual/straight-bar/preview-wifi.png)
includes local DNS choices and links to [connection details](../../experiments/visual/straight-bar/preview-wifi-details.png).
[Bluetooth](../../experiments/visual/straight-bar/preview-bluetooth.png) groups
connected, paired and available devices. Both panels show a dedicated disabled
state and allow scrolling in compact windows. They use the rounded variant as
the first interpretation of the supplied drawings. Network names, addresses,
device names and operations are fixtures. The Downloads originals and historic
captures were preserved.

The [Material Symbols Rounded provenance](https://github.com/PedroAugustoOK/myarchlinux/blob/8c8c05b88a7584290b9103c0b687c3f13e287339/docs/project/current-task.md#typography-and-asset-provenance)
still applies. This round retained the original five code points and added
`E648 E1A9 F01F F003 EA28 E323 E312 E7BA E627` to the local subset for disabled
radio symbols, device rows and scan actions. The pinned source and Apache
license remain the same. The workflow now explicitly batches related commands
into one round and records a checkpoint if work must stop before delivery.

## Verification

Qt 6.12.1 offscreen/software at scale 1 reported eight focused passes including
setup and teardown, with zero failures or skips. The tests cover launcher focus
and pointer isolation, wireless panel opening and switching, network details,
disabled states and compact scrolling. Input checks wait for initial layout
before clicking. Codex inspected the wide and compact captures.
`qmllint --max-warnings 0`, `sh -n` and `git diff --check` passed. Remote main
held the plan at `aeffc1e81a519bf01a1403cbd1bc6f569079f1ed` before implementation.
