# Active development round

- **Round** `weekday-clock`
- **Status** Authorized, implementation in progress.
- **Comparison base** `72d65a3c423c0902b4f1226bae17c243da41dfde`
- **Previous round** [Taller floating bar](https://github.com/PedroAugustoOK/myarchlinux/blob/72d65a3/docs/project/current-task.md).

> Agora vamos alterar a forma como o relógio aparece na bar.
> vamos deixar como "Dia da semana" 5:18 PM (ou o formato de 24 horas)

## Plan

Show the full Portuguese weekday and time in the existing centered clock.
Keep 24-hour mode as the current default and retain the calendar toggle for
12-hour time, using an unpadded hour. Test the date changes, 12/24-hour
boundaries, alignment and interaction in Qt and private Wayland. Deploy the
reviewed bar component with recovery, then verify the running session.
