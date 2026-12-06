# System Resource Monitor design

The centered panel adapts the [owner's sharp sketch](../README.md#system-resource-monitor).
It puts CPU and GPU history, memory and storage meters, and network rates
above a read-only process table. Fine dividers and lavender indicators
separate the readings in the shared square frame.

| Capture | What it shows |
| --- | --- |
| [Default](overview.png) | Metrics, process search, and descending CPU order |
| [Filtered](filtered.png) | The matching process and its PID, CPU and RAM |
| [Empty query result](empty.png) | Search with zero matching processes |
| [Compact overview](compact-metrics.png) | All metric groups at 320 × 220 |
| [Compact processes](compact-processes.png) | The selected last row scrolled into view at 320 × 220 |

Run `./experiments/visual/straight-bar/run.sh` and press `F7`. Search by
process name or PID. The Up and Down keys select rows. Tab reaches the
column headings. Enter on a heading sorts by that column, and Enter again
reverses the order. Escape closes the monitor.

In a compact window, **Visão geral** shows the metrics and **Processos**
shows the search and table. Use Ctrl+Tab to switch between them.
All readings, history samples and process rows are fixture data held by
the [QML component](../../../../experiments/visual/straight-bar/ResourcePanel.qml).
