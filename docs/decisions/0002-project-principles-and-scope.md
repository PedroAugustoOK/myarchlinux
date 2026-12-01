# Project principles and scope

**Status: ACCEPTED for established principles and the solo workflow, Prompt 45.1.** This record consolidates existing user direction. It does not approve an architecture proposal, production deployment, additional integrations or remaining visual deviations.

## Context

MyArchLinux aims to become a cohesive, minimal, modular, keyboard-focused and maintainable Linux desktop environment that can progressively replace Omarchy in daily use. It is more than a collection of dotfiles, but is not necessarily a complete distribution. A distribution, operating-system infrastructure, desktop environment, shell, applications and services are distinct concerns and must not be treated as interchangeable.

## Approved decisions

- Hyprland is the chosen compositor; Arch Linux is the initial development base, not a final distribution-composition decision. Minflair is the primary visual and behavioral reference, inspected at a pinned revision. Quickshell and QML are under evaluation, not finalized production choices. Convex and Island were the initially investigated bar styles; Island Visual v1 is the current priority.
- Omarchy is a future usability and functional reference, including possible investigation of minimal configuration, packages/AUR, themes, wallpapers, launcher, Omasnap, keyboard interaction, Wi-Fi and Bluetooth. Frameshell is a complementary future functional reference. These are research topics, not blanket implementation approvals; assess components individually for reuse, adaptation, independent implementation or rejection.
- Prefer project-owned, cohesive architecture with conceptual separation of visual presentation, behavior/interaction, service integration and system infrastructure. Exact interfaces, ownership and runtime composition remain proposals requiring evaluation and approval. Avoid unnecessary coupling to reference projects and implementation technologies.
- The future direction favors independent specialized Network, Bluetooth, Audio, Display and Agents panels rather than pages inside one monolithic Control Center. Shared presentation may be appropriate, while dimensions, interactions and navigation may differ. No comprehensive plugin architecture is required: discovery, manifests, event buses, third-party APIs and dynamic-registration frameworks are not approved. The current Control Center is provisional and frozen, not an adopted final structure.
- Prefer simplicity, performance, modularity, maintainability, visual consistency, integration, explicit responsibilities, controlled dependencies, incremental implementation, verifiability, reversibility and architectural independence. Inspect consumers and dependencies before changes or removals. Debloat removes demonstrated unnecessary complexity, not dependencies indiscriminately. Avoid speculative abstractions and rewrites; substantiate performance claims with measurements.
- The current visual-first laboratory uses synthetic data and application identities, inert actions, isolated Qt Quick windows, scoped fixtures and controlled comparisons. Visual validation does not prove operational readiness or authorize a production shell or real integration.
- Selective Minflair visual-code reuse and GPLv3 are permitted only as described in [decision 0001](0001-visual-reuse-gplv3.md). Preserve applicable sources, notices, licenses and modification markings. Review third-party assets individually; unresolved SVG origins remain unresolved, and an independent drawing does not establish upstream provenance. GPLv3-only versus GPLv3-or-later for project-authored shell code and final distribution/dependency composition remain undecided.
- Distinguish source findings, observed laboratory behavior, documentation claims, hypotheses, proposals, approved decisions, unknowns and intentional differences proposed for acceptance. A synthetic pass does not establish desktop integration; a skip is not a pass; missing evidence is not a confirmed defect; source-raster equality requires matched evidence. Apply the [A/B/C capture policy](../visual/island-capture-reproducibility.md#stage-38--bounded-software-composition-investigation).
- The repository is the authoritative source of project knowledge across machine changes, OS reinstalls, accounts, conversations, model changes and Codex restarts. Preserve decisions and evidence in the appropriate repository documents. The [published workflow](../project/CHATGPT.md#development-and-review) and [active round](../project/current-task.md) carry the prompt, authorization, result and next action across accounts.
- The project has one human developer and owner. In the established workflow, ChatGPT assists with architecture, research, planning, prompts, critical review and scope; Codex CLI inspects the repository, carries out authorized implementation, tests, documentation, commits and synchronization; the human authorizes scope, makes product decisions, accepts results and controls the machines. These are responsibilities in a solo workflow, not departments or mandatory additional reviewers. Direct-to-main is valid for reviewed, bounded changes; short-lived branches can isolate risky work. Never force-push or discard unsynchronized work.

## Rationale and consequences

Visual reverse engineering before real integration reduces operational risk and keeps decisions reviewable. Incremental experiments retain an evidence trail while avoiding dependence on a single reference project's architecture. This requires honest separation between source contracts, synthetic-window validation and production readiness, and individual review before distributing third-party assets or introducing operational services.

## Current scope and explicit non-goals

The current scope is the Island Visual v1 laboratory and its documented quality work. The [current state](../../PROJECT_STATE.md) and [roadmap](../../ROADMAP.md) define the immediate handoff and priorities. Do not implement a production shell, layer-shell host, real services, hardware integration, plugin framework, new Control Center pages or functional desktop changes solely on the basis of this record. Future shell and system integration require explicit authorization.

## Deferred decisions

Final shell architecture; production technology selection; default applications; complete service design; output ownership and multi-monitor policy; distribution composition; production deployment; exact licensing wording not already approved; and acceptance of remaining visual deviations remain open. Architecture documents under `docs/architecture/` are proposals unless separately accepted.

## References

- [Selective visual reuse and GPLv3](0001-visual-reuse-gplv3.md).
- [Visual v1 audit](../visual/island-visual-v1-audit.md), [asset provenance](../visual/visual-assets-and-licenses.md), and [capture reproducibility](../visual/island-capture-reproducibility.md).
- [Agent instructions](../../AGENTS.md), [ChatGPT collaboration](../project/CHATGPT.md), [roadmap](../../ROADMAP.md), and [current state](../../PROJECT_STATE.md).
