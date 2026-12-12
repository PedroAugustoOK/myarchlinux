# Active development round

- **Round** `files-and-window-pop`
- **Status** Authorized; implementation pending.
- **Comparison base** `29d1b59e255b876810fc0712116ce5f17fb61ce3`
- **Previous round** [Status hint fit](https://github.com/PedroAugustoOK/myarchlinux/blob/29d1b59/docs/project/current-task.md).

> modifique a bind para o usuário conseguir abrir mais de um file manager.
> Além disse implemente o Super + O que deixei documentado em Downloads

The referenced `~/Downloads/IMPLEMENTACAO_SUPER_O.md` has SHA-256
`f6aa3e48fd6e0fe6e48a59f3b826b68813977949d476c43f22693ebeb2bc7f8d`.
Its instruction explicitly authorizes this behavior in the active MyArch
configuration. Super+O has no active conflict; Super+Shift+F has one binding.

## Plan and acceptance

Keep the configurable file manager role and prefer its desktop-entry new-window
action where provided; verify repeated activations and document fallback for
other managers. Implement the document's exact pin/toggle, geometry, ordering,
tag and cross-monitor recenter semantics without depending on Omarchy at
runtime. Identify and retain the upstream license and provenance. The notebook
lacks `jq`; use an equivalent existing Python JSON reader in the adapted script
rather than installing a package, and document the adaptation. Verify shell
syntax, mock dispatch, failure and fallback paths, optional geometry and
isolated application activation; check the real configuration in a private
compositor if available. Preserve existing installed files and personal settings,
then deploy reviewed files, reload and check binding counts and errors. Record
physical tests and any missing compositor coverage without claiming them.
