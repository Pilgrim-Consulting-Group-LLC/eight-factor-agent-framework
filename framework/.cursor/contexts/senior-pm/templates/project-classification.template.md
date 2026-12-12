# Project classification — {Project Name}

> **Owner:** PM · **Phase:** 1.8 of project-inception · **Tier:** simple | medium | complex | critical
> **Date:** {ISO-8601}
>
> This document assigns a machine-readable project type. The type controls which optional phases run and what the default pattern set is. For `bug_fix` and `spike` this document is a one-paragraph stub; the PM completes §1 and §3 and leaves §2–§4 minimal.

---

## §1 Type and confidence

| Field | Value |
|-------|-------|
| **Type** | greenfield / feature_enhancement / refactor / bug_fix / migration / spike / platform_uplift / integration |
| **Confidence** | high / medium / low |
| **Mixed?** | yes / no — list secondary types if yes (e.g. "primarily feature_enhancement, with a small refactor sub-scope") |

---

## §2 Evidence

How was the type determined? At least two of the four source rows must have content; all four are required for `low` confidence.

| Source | Finding | Path / line |
|--------|---------|-------------|
| Background document | Section / sentence that named the type or implied it | `project-background.md §<n>` |
| Existing code | Files that already implement (or fail to implement) the affected behavior | `src/...` |
| Existing docs | Prior ADRs, plans, or refactor notes | `docs/...` |
| User clarification | Answer to a clarification batch question, if asked | `clarification-batches/batch-NN.md Q-NN` or "—" |

---

## §3 Phase implications

Per the classification taxonomy in `docs/framework/architectural-patterns.md §5.1`:

- **Phase 4.4 (architectural pattern analysis):** required / skipped / scoped to {area}
- **Multi-persona feedback (Phases 2 / 4):** standard tier rules / elevated to {tier}
- **Security plan (Phase 5):** included / not included — rationale
- **Quality plan emphasis:** unit tests / integration tests / browser flows / regression / smoke
- **Default pattern set:** {list of 8FA-ARCH-* and PATTERN-* IDs, or "inherit incumbent"}
- **ADRs expected:** none / one per added pattern / one per platform decision

---

## §4 Open questions for the user gate

If anything in §1–§3 is uncertain and the PM is uncomfortable with the default, list it here for the Phase 1.9 user gate. Otherwise: "(none)".

- (none)

---

## §5 Document control

| Field | Value |
|-------|-------|
| Register version after this artifact | {N} |
| Self-review iteration | 0 / 1 |
| User-gate decision | pending / approved / approved_with_comments / revisions_requested |
| Source register | `docs/features/{slug}/project-register.json` |
