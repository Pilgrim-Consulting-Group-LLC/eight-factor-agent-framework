# SA-01 — Simplicity Audit: Over-Architecture & Context-Engineering Artifact Check

**Applies to:** all tech stacks; all framework changes, architecture plans, persona growth, new shards, and any work where process complexity may outpace delivery value.
**When to run:** at the tail end of every planning pass, design review, and framework audit — **before** any output is handed to the Engineer persona.
**Authority:** this check is a **constraint** on the Architect (and on whoever proposes a framework artifact), not a suggestion.
**Enforcement:** `peer-review` (Architect) + `manual-audit:per-WU` (the Architect's Validate-phase gate). Aspirational `automated:semgrep|netarchtest` for the most mechanical checks (e.g. "no new abstract class with one concrete subclass").
**Tier alignment:** required across all tiers; **mandatory** for any change that adds framework artifacts (rules, contexts, skills, templates, standards).

---

## Intent

Complexity is the silent tax on every future engineer, agent, and reviewer who touches this system. This audit catches two failure modes that architects are most likely to introduce:

1. **Over-architecting** — adding structural layers, abstractions, patterns, or conventions that solve problems the system does not yet have and may never have.
2. **Context-engineering artifacts** — introducing framework constructs (shards, personas, rules, cross-links, handoff documents) that exist to satisfy the framework itself rather than the engineer using it.

Neither failure mode announces itself. Both feel like diligence in the moment.

---

## The Core Question

Before any plan or design leaves the Architect persona, ask once, plainly:

> **"Does every element of this design exist because the system requires it, or because it felt thorough to include it?"**

If the honest answer is the latter for any element — remove it.

---

## Section 1 — Over-Architecture Check

A "yes" answer to a flag question is a flag, not a disqualifier — but **every flag requires a written justification** before the work proceeds.

### 1.1 Layer & Abstraction Discipline

| # | Question | Flag if... |
|---|----------|------------|
| L1 | Does every layer or abstraction in this design have a concrete, present requirement that justifies its existence? | Any layer exists "for future flexibility" with no current use case |
| L2 | Can a new engineer explain why this abstraction exists in one sentence, using only the requirements? | The explanation requires referencing the framework or architectural taste |
| L3 | Would removing this abstraction force a rewrite of more than one other component? | No — it can be removed with local changes only, meaning it is not load-bearing |
| L4 | Is the abstraction boundary enforced by a real constraint (interface, DI, module boundary, type system) or only by convention? | Convention only, with no structural enforcement |
| L5 | Does this pattern appear because the requirements call for it, or because it is the pattern we know? | Familiarity is the primary reason |

### 1.2 Pattern & Convention Overhead

| # | Question | Flag if... |
|---|----------|------------|
| P1 | Does every design pattern in this plan map to a specific requirement or constraint in the WU brief? | Any pattern is present because "it's best practice" without a traceable requirement |
| P2 | Is the complexity of this solution proportional to the complexity of the problem? | The solution is meaningfully more complex than the problem it solves |
| P3 | Are we solving for the current scale, or for a scale we have not reached and may not reach? | Future scale is the stated reason for a present architectural decision |
| P4 | Does this design require engineers to understand more than two non-obvious concepts before making a change? | Yes — each non-obvious dependency is a tax on every future contributor |
| P5 | If this were greenfield with the same requirements, would we design it the same way? | No — the design is shaped by accumulated conventions more than by the problem |

### 1.3 The Deletion Test

For each proposed component, layer, persona, or shard:

1. **Delete it mentally.**
2. **Ask:** what breaks in the current requirements?
3. **If nothing breaks today — mark it DEFERRED**, not included.
4. **Document the trigger condition** that would justify adding it back.

A deferred decision is not a failed design. It is a disciplined one.

---

## Section 2 — Context-Engineering Artifact Check

Context-engineering artifacts are framework constructs that exist to make the **framework** feel complete rather than to make engineers faster or more accurate. They are the hardest class of complexity to see because they look like rigor.

### 2.1 Shard & Standard ID Discipline

| # | Question | Flag if... |
|---|----------|------------|
| S1 | Does every shard in this WU's load list have a rule that will be applied in this specific task? | Any shard is loaded "because it might be relevant" |
| S2 | Does every new standard ID introduced solve a problem that cannot fit in an existing shard without harming selective loading? | The new ID exists because the topic felt deserving of its own document |
| S3 | Can the engineer completing this WU read **only** the cited shards and produce correct output — no more, no less? | Extra shards are needed for context that the cited ones should already provide |
| S4 | Are cross-shard references load-bearing (the engineer needs both) or decorative (the link exists for completeness)? | Any cross-reference a working engineer would not follow |
| S5 | Does the shard set for this task fit within a single coherent mental model, or does it span multiple concerns? | The shards span concerns that should be separate WUs |

### 2.2 Persona & Handoff Overhead

| # | Question | Flag if... |
|---|----------|------------|
| H1 | Does every persona involved in this WU have a distinct, non-overlapping role? | Any two personas give guidance on the same decision |
| H2 | Can an engineer identify which persona to consult for any given decision in under 10 seconds? | The answer requires reading multiple persona files |
| H3 | Does the handoff sequence between personas reduce total work, or does it add ceremony that produces no output the next persona needs? | A persona handoff produces a document that the receiving persona rewrites rather than uses |
| H4 | Are persona boundaries drawn around competency domains, or around the framework's own organizational structure? | The framework's structure is the reason for the boundary |
| H5 | Would removing one persona from this workflow cause a gap in output quality, or only a gap in process compliance? | Process compliance is the primary reason for the persona's presence |

### 2.3 Rule & Constraint Overhead

| # | Question | Flag if... |
|---|----------|------------|
| R1 | Does every `.mdc` rule in the activation chain fire on a real engineering decision, or on a framework-management decision? | Any rule exists to maintain the framework rather than to guide output |
| R2 | Are the constraints in this plan additive (they prevent real mistakes) or defensive (they prevent the architect from being blamed)? | Defensiveness is the detectable motivation |
| R3 | Would an experienced engineer, reading only the requirements and the cited shards, arrive at the same constraints independently? | No — the constraints are framework-specific rather than requirement-derived |
| R4 | Is every "must" and "never" in this plan traceable to a real failure mode seen in this codebase or this stack? | The language is inherited from another shard without a local justification |

---

## Section 3 — The Simplicity Scorecard

After running Sections 1 and 2, count flags. Score honestly.

| Flag count | Interpretation | Required action |
|------------|----------------|-----------------|
| **0 flags** | Design is lean. Proceed. | None |
| **1–3 flags** | Acceptable complexity. Each flag needs one written justification sentence. | Document justifications inline before handoff |
| **4–7 flags** | Over-architecting risk is real. Stop and simplify before proceeding. | Remove or defer flagged elements; re-run this audit |
| **8+ flags** | The design is solving for the framework, not the problem. Start over with requirements only. | Return to brief; rebuild from requirements up |

---

## Section 4 — The Five Simplicity Principles

These are not guidelines. They are **tie-breakers**. When two design options are equivalent in capability, these determine the choice.

**1. The Bored Engineer Rule**
Design for the engineer who is tired, context-switching, and reading your work at 4pm on a Friday. If they cannot follow the design safely under those conditions, the design is too complex.

**2. The Deletion Preference**
When in doubt, leave it out. Complexity added now costs more to remove later than it cost to add. The asymmetry always runs against addition.

**3. The Requirement Anchor**
Every structural decision must be traceable to a line in a requirements document, a WU brief, or a documented failure mode. "Best practice" is not an anchor. "The framework expects it" is not an anchor.

**4. The Explain-It-Once Standard**
If explaining a design decision requires more than one sentence of context, the design has taken on a dependency that does not live in the requirements. That dependency is complexity.

**5. The Future-You Test**
Read your design as if you are the next engineer, six months from now, with no memory of why decisions were made. Every element that would require you to ask "why is this here?" is a candidate for removal — or a comment that explains the requirement it satisfies.

---

## Section 5 — Architect Sign-Off Checklist

Complete this before handing any plan or design to the Engineer persona. This checklist is the artifact that **proves SA-01 was run** — not a summary of what was found, but evidence that the question was asked honestly.

```text
SIMPLICITY AUDIT — SA-01
Date: _______________
Work unit / task: _______________
Architect: _______________

[ ] Section 1 (Over-Architecture) run in full
[ ] Section 2 (Context-Engineering Artifacts) run in full
[ ] Total flag count recorded: ___
[ ] All flags either resolved (removed/deferred) or justified in writing
[ ] Deletion Test applied to every proposed new component or shard
[ ] Design can be explained to a new engineer in under 5 minutes
    using only the requirements and cited shards
[ ] No element exists solely because the framework expects it

Flagged items and dispositions:
(list each flag, the element it applied to, and the resolution)

1. _______________
2. _______________
3. _______________

Architect sign-off: the design handed to Engineer is the
simplest design that fully satisfies the requirements.
```

---

## Anti-Patterns This Document Exists to Prevent

These are the most common over-architecture and artifact patterns observed in AI-assisted engineering frameworks. Name them so they can be caught.

| Anti-pattern | Description | Symptom |
|--------------|-------------|---------|
| **Anticipatory Abstraction** | Abstracting for a future requirement that has not been committed to | "We'll need this when we scale" |
| **Completeness Theater** | Adding shards, rules, or cross-links to make the framework feel thorough | The shard is never loaded in practice |
| **Persona Inflation** | Adding a persona because a concern feels important, not because the role produces distinct output | Two personas give guidance on the same decision |
| **Standard ID Proliferation** | Creating new IDs because a topic feels significant | The new ID duplicates an existing shard with narrower scope |
| **Defensive Architecture** | Adding layers or checks that protect the architect's decisions rather than serving the engineer | The complexity cannot be explained without referencing process |
| **Convention Creep** | Applying patterns from one context to another because they are familiar | "We do it this way in stack X" applied to stack Y without a requirement |
| **Ceremony Without Output** | Handoffs or checklists that produce documents no downstream persona uses | A deliverable that is summarized and discarded by the next agent |
| **Phantom Enforcement** | Documenting constraints as if they are automated when they are only normative | "Must" language with no structural backing — see [SA-02](SA-02-output-contracts-and-structural-hygiene.md) |

---

## Companions

- **[SA-02](SA-02-output-contracts-and-structural-hygiene.md)** — output contracts and structural hygiene (the LSP / DIP / feedback-queue counterparts to the SA-01 over-architecture checks)
- **`solid-cross-stack/SOLID-01`** — the principled-design companion. SOLID without SA-01 produces over-engineered abstractions; SA-01 without SOLID produces clever fragility. They are tie-breakers in opposite directions.
- **`qa-baseline/QS-05`** — AI-assisted code review expectations (LLM-authored code is the highest source of completeness-theater)

---

*This document is a constraint, not a comfort. Its job is to make the architect uncomfortable about complexity they added — and certain about complexity the system actually needs.*
