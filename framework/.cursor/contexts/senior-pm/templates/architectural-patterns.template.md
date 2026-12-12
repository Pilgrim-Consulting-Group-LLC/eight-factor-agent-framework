# Architectural patterns — {Project Name}

> **Owner:** Architect subagent · **Phase:** 4.4 of project-inception · **Classification:** {type}
> **Date:** {ISO-8601}
>
> This document is a **hard input** to Phase 4.5 (implementation plan). The implementation plan MUST realize every pattern listed in §4 and MUST NOT introduce a pattern not listed here. If the Architect believes the implementation plan needs an additional pattern, the Architect loops back to Phase 4.4 via a clarification batch to the PM — not by improvising.
>
> Cap at 1500 words (§2–§6 combined). Cite concrete evidence (paths, line ranges, registry IDs) for every claim.

---

## §1 Inputs

| Input | Path |
|-------|------|
| Project background | `docs/features/{slug}/project-background.md` |
| Project plan | `docs/features/{slug}/project-plan.md` |
| Classification | `docs/features/{slug}/project-classification.md` |
| Standards registry | `.cursor/contexts/8fa-senior-architect/standards/STANDARDS-REGISTRY.md` |
| Patterns registry | `.cursor/contexts/8fa-senior-architect/patterns/PATTERNS-REGISTRY.md` |
| Pattern lookup | `.cursor/contexts/8fa-senior-architect/patterns/PATTERN-LOOKUP.md` |
| Codebase scan results | `docs/features/{slug}/architectural-patterns/scan-results.md` (if generated) |

---

## §2 Incumbent pattern inventory

Patterns already present in the affected area of the codebase. Derived from the codebase scan and Architect inspection.

If the affected area has no existing code (greenfield module), this table reads `(none)`.

| Pattern ID | Name | Evidence (paths) | Quality of fit | Notes |
|-----------|------|------------------|----------------|-------|
| 8FA-ARCH-01 | Vertical-slice modular monolith | `src/server/<module>/` | high | — |
| 8FA-ARCH-02 | Ports & adapters | `src/server/<module>/ports/` | medium | One port, one adapter — second-adapter rule untested |

---

## §3 Selection process

The candidate pool is drawn from:
- All incumbent patterns from §2 (default-on for non-greenfield types).
- The pre-selected shortlist from `PATTERN-LOOKUP.md` keyed by classification type.
- Any patterns explicitly named in the background or plan.

Each candidate is scored against:

| Factor | Question |
|--------|----------|
| **Size fit** | Does the project's scale (man-days, layers, external boundaries) justify the pattern's overhead? |
| **Complexity fit** | Does the pattern reduce or add complexity, given the *current* problem (not a hypothetical future one)? |
| **Standards alignment** | Does the pattern compose with the existing 8FA-* standards, or does it conflict with one? |
| **Reversibility** | If the pattern proves wrong in 3 sprints, what's the cost of removing it? |
| **Bias-for-Simplicity** | Per 8FA-SA-01: is the pattern earning its keep on the *first concrete problem*, or being added "in case"? |

---

## §4 Selected patterns

Maximum 6 selected patterns. Exceeding 6 triggers a Bias-for-Simplicity re-prompt.

| Pattern ID | Name | Rationale (≤ 2 sentences) | New ADR? | Mechanical-enforcement rule? |
|-----------|------|--------------------------|----------|------------------------------|
| 8FA-ARCH-01 | Vertical-slice modular monolith | Incumbent; the new feature fits inside an existing slice. | no | yes — 8FA-ARCH-01 R-NN |

---

## §5 Rejected patterns

Every pattern the Architect *considered and rejected* is logged here. Empty §5 is a hard-fail — it implies no analysis happened.

| Pattern ID | Why rejected (Bias-for-Simplicity verdict) |
|-----------|---------------------------------------------|
| PATTERN-EVENT-SOURCING | Solves a problem (audit replay) the project does not have. No second consumer of the event stream. |

---

## §6 Composition with existing 8FA-* standards

Cross-reference the **selected** patterns against the affected 8FA-* shards. Standards gaps route to the Standards Process Engineer's `standards-gap-queue.md`.

| Selected pattern | Implicates 8FA-* shards | Gap / clarification needed? |
|------------------|------------------------|------------------------------|
| 8FA-ARCH-01 | 8FA-ARCH-02, 8FA-ARCH-03, 8FA-ARCH-04 | no |

---

## §7 Implementation plan inputs

The Phase 4.5 Architect subagent receives this document as a **hard input**. The implementation plan MUST:

- Realize each selected pattern in concrete contracts (data model, ports, services, routers, components).
- Cite the pattern ID at every realization site.
- Not introduce a pattern not listed in §4.

---

## §8 Document control

| Field | Value |
|-------|-------|
| Register version after this artifact | {N} |
| Self-review iterations | 0 / 1 / 2 (skeptic) |
| User-gate decision | pending / approved / approved_with_comments / revisions_requested |
| ADRs emitted | — |
| Standards gaps emitted | — |
