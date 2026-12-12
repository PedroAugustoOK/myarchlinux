# Active development round

- **Round** `status-hint-text-fit`
- **Status** Authorized; implementation pending.
- **Comparison base** `e3f515790c4d6cdf65dfc740ff50c5e8e9b1d80a`
- **Previous round** [Minimal bar hover](https://github.com/PedroAugustoOK/myarchlinux/blob/e3f5157/docs/project/current-task.md).

> Verifique nas duas ultimas prints que o texto fica recortado, não deixe isso acontecer. 
> Tire a prévie da central de notificações.

The owner authorizes fixing clipped status hints and removing the hover hint
for the notification center, while preserving its icon, accessible description
and click action. The two local screenshots are private and are not published.

## Plan and acceptance

Reproduce short and long hint sizing using synthetic Wi-Fi and volume values,
fix text measurement and wrapping within output bounds, and verify that neither
short values nor long labels are clipped at relevant widths. Retain plain-text
handling, theme, focus and positioning. Remove the bell hover hint only. Test
Qt behavior and notification activation, compare and back up installed files,
deploy reviewed changes directly, verify reload and IPC and document physical
acceptance and recovery.
