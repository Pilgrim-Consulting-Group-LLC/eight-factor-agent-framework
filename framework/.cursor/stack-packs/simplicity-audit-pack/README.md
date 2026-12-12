# `simplicity-audit-pack` Stack Pack

The YAGNI counterweight to `solid-cross-stack`. Two cross-stack Architect-owned standards (SA-01, SA-02) and two ready-to-drop-in Architect skills (`simplicity-audit`, `over-architecture-check`).

## What this pack covers

| ID / Asset | Topic |
|-----------|-------|
| **SA-01** | Simplicity Audit: 25-question scorecard catching over-architecture and context-engineering artifact bloat. Includes the Five Simplicity Principles (Bored Engineer Rule, Deletion Preference, Requirement Anchor, Explain-It-Once, Future-You Test). |
| **SA-02** | Output contracts (LSP), path coupling (DIP), and standards-feedback queue hygiene. Operationalizes SOLID for framework artifacts. |
| `skills/simplicity-audit/` | Full SA-01 scorecard run with worked output template |
| `skills/over-architecture-check/` | Two-minute Validate-phase gate (SA-01 fast track + SA-02 contract hygiene). Designed to be **blocking**. |

## Why use this pack

LLM-driven coding agents over-architect by default. They invent abstractions for hypothetical futures, add ceremony that feels like rigor, and stack standards on standards because each topic feels significant. SA-01 names the failure modes (Anticipatory Abstraction, Completeness Theater, Persona Inflation, Standard ID Proliferation, Defensive Architecture, Convention Creep, Ceremony Without Output, Phantom Enforcement) and gives the Architect a 25-question scorecard to catch them.

This is the **mandatory counterweight** to `solid-cross-stack`. Adopt both, not one. SOLID without simplicity discipline produces over-engineered abstractions; simplicity without SOLID produces clever fragility.

## Adoption (10 minutes)

1. Copy `standards/SA-*.md` into your project's standards collection.
2. Copy `skills/{simplicity-audit,over-architecture-check}/` into your Architect persona's skills directory.
3. Add the matrix rows from [`STANDARDS-REGISTRY.md`](STANDARDS-REGISTRY.md) to your `standards-enforcement-matrix.md`.
4. Wire your Architect persona to run `over-architecture-check` at every Validate-phase gate as a **blocking** check (not advisory).
5. Set up the standards gap queue file per [SA-02 §C](standards/SA-02-output-contracts-and-structural-hygiene.md).

## Tier mapping

| Tier | What this pack contributes |
|------|----------------------------|
| `lightweight` / `minimal` | SA-01 only (skip the formal gap queue and per-PR Validate gate). |
| `standard` | Both standards + both skills + Validate-phase blocking gate + standards gap queue. |
| `enterprise` | All of the above + automated schema-lint of Completion Report front matter + automated linkcheck on path references. |

## Source attribution

- **SA-01** is based primarily on the longer, more thorough version from [`.cursor/examples/project-layers/360/`](../../examples/project-layers/360/) (`SIMPLICITY-AUDIT.md`), with the persona/handoff dimension from [`.cursor/examples/project-layers/heatmap/`](../../examples/project-layers/heatmap/) (`HM-SA-01`) folded in.
- **SA-02** is based on the heatmap layer's `HM-SA-02`, disidentified to point at the agnostic core's `completion-report.md` and `work-unit.md` rather than at any specific project's templates.
- The two skills are disidentified from the heatmap layer's Architect skills.
