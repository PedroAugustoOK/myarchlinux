# Project working instructions

Read PROJECT_STATE.md and relevant audit evidence before starting. Preserve technical context in the repository; distinguish verified observations, source findings, documentation, hypotheses and pending work. Cite file, line and inspected revision where practical; absence of evidence is not proof of absence. Validate ambiguous static findings and distinguish source, declared and runtime dependencies.

Build a modular, minimal and maintainable desktop incrementally. Hyprland is the chosen compositor, Arch is the initial development base, Minflair the visual reference, Frameshell a future functional reference and Quickshell under evaluation. Avoid speculative abstractions and rewrites before understanding existing implementations. Favor simple readable code, explicit interfaces, suitable tests and measured performance over assumptions.

Keep project documentation in docs and add directories only as needed. Do not import third-party code or assets without identifying applicable licenses. Record dependencies, consumers, side effects, risks and evidence before proposing removal; no consumer found does not establish safety. Separate proposals from approved decisions.

Protect existing installations and data: inspect originals read-only; do not run upstream installers, remove packages, change startup services or overwrite working configurations during audits. Use isolated tests for potentially modifying operations; document risks and a reversible procedure before seeking authorization for destructive action. Never commit secrets, personal data or machine-specific sensitive output.

At each meaningful milestone update audit documents and PROJECT_STATE.md, run relevant checks, make a coherent English commit and push without force. Verify remote synchronization; if unavailable retain local changes and document the failure. Never delete unsynchronized work. Keep recovery guidance current.
