# Active development round

- **Round** `minimal-bar-hover`
- **Status** Authorized; implementation pending.
- **Comparison base** `5d17f999c0b206ea52dd46d9b529969fd50284ef`
- **Previous round** [Themed hover hints](https://github.com/PedroAugustoOK/myarchlinux/blob/5d17f99/docs/project/current-task.md).

> tente deixar mais minimalista, somente a % do voulme ou nome da rede. Além disso tire essas mesmas prévias dos workspaces

The owner requests concise Wi-Fi and volume hints and removal of workspace hover
previews. Preserve the other bar icons, workspace states and navigation, richer
accessible descriptions and disconnected or unavailable fallbacks. Do not
persist or publish real network names or window titles.

## Plan and acceptance

Display the connected network name in the Wi-Fi hint when known and only the
numeric volume percentage when an output reading is available. Preserve honest
fallbacks when a name or level is unavailable and keep remaining hints. Remove
workspace hover surfaces and their now-obsolete test hooks without changing
click, wheel or keyboard behavior. Verify synthetic status updates, plain-text
handling and workspace interactions, inspect a fixture preview, back up the
installed files, deploy directly and verify reload and IPC. Record recovery and
physical acceptance separately.
