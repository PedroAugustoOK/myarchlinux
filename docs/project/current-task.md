# Active development round

- **Round** `centered-launcher-and-radio-previews`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex adjusts the launcher and builds the dedicated Wi-Fi and Bluetooth previews.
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
