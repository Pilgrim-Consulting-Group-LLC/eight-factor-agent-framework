# Skill: Over-architecture check

Mandatory **Validate-phase gate**. Runs on every WU before handoff to Engineer. Combines a fast [SA-01](../../standards/SA-01-simplicity-audit.md) track with [SA-02](../../standards/SA-02-output-contracts-and-structural-hygiene.md) contract-hygiene checks. Target: under 2 minutes, blocking.

If this check produces findings at the blocking threshold, the brief MUST be revised before implementation starts.

## When to use

- At the end of the Validate phase for every WU, before handing off to Engineer
- When reviewing a project decomposition (rolling-wave Phase E or equivalent) across all WUs
- When a brief proposes a new abstraction layer, new persona, new standard ID, or new process artifact
- Activation phrases: "over-architecture check" / "OA check" / "is this too heavy?" / "check for over-engineering"

## Inputs

- The brief or WU file under review
- [`{STANDARDS_ROOT}/SA-01-simplicity-audit.md`](../../standards/SA-01-simplicity-audit.md)
- [`{STANDARDS_ROOT}/SA-02-output-contracts-and-structural-hygiene.md`](../../standards/SA-02-output-contracts-and-structural-hygiene.md)
- [`{STACK_PACKS_ROOT}/solid-cross-stack/standards/SOLID-01-solid-principles-across-stacks.md`](../../../solid-cross-stack/standards/SOLID-01-solid-principles-across-stacks.md) (for abstraction checks)

## The check — two-part scorecard

### Part 1 — SA-01 fast track (5 questions, target ≤60 seconds)

Five binary questions derived from SA-01's most common over-architecture failure modes. Answer Y (lean) or N (flag).

| # | Question | Y = lean | N = flag |
|---|----------|----------|----------|
| 1 | Does every new layer or abstraction in this WU exist because the system needs it now (not because it felt thorough)? | Y | Flag: speculative abstraction |
| 2 | Could a tired engineer explain the purpose of every new file or class in one sentence? | Y | Flag: unclear purpose |
| 3 | Are all new handoffs between personas producing a distinct output the next persona actually uses? | Y | Flag: ceremony-only handoff |
| 4 | Does any proposed new standard ID need its own shard, or can an existing shard absorb it without hurting selective loading? | Y | Flag: shard bloat |
| 5 | Is the implementation complexity proportionate to the problem size (not the theoretical worst case)? | Y | Flag: gold-plating |

**Scoring:**

| Flag count | Interpretation | Action |
|------------|----------------|--------|
| 0 | Lean | Proceed |
| 1–2 | Acceptable | Justify each flag briefly, then proceed |
| 3+ | Simplify | Revise brief before Engineer handoff |

### Part 2 — SA-02 contract hygiene (3 checks)

| # | Check | Pass? | How to evaluate |
|---|-------|-------|-----------------|
| 1 | Do the WU's exit artifacts match their mandatory-field schema (per [SA-02 §A](../../standards/SA-02-output-contracts-and-structural-hygiene.md))? | Y / N / N/A | If the WU produces a Completion Report, verify all mandatory fields are present in the template it references. N/A if the WU has no exit artifact yet. |
| 2 | Does the WU introduce any new hardcoded relative paths that should instead use symbolic path references (per [SA-02 §B](../../standards/SA-02-output-contracts-and-structural-hygiene.md))? | Y / N | Check any new `.md` files in the brief for `../` chains. Y = no new hardcoded paths (or paths use symbolic aliases). |
| 3 | Does the brief expose a standards gap that needs to be written to the gap queue (per [SA-02 §C](../../standards/SA-02-output-contracts-and-structural-hygiene.md))? | Y / N / N/A | If a gap is mentioned in `## Pre-flight standards gaps` or is otherwise evident, it must be appended to the gap queue. Y = gap queued or no gap found. N/A if no standards gap exists. |

## Output format

```markdown
## Over-architecture check — {WU title}

**Date:** {date}
**Phase:** Validate

### Part 1 — SA-01 fast track

| # | Question | Y / N |
|---|----------|-------|
| 1 | New layers exist because the system needs them now | |
| 2 | Every new file/class explainable in one sentence | |
| 3 | All new handoffs produce a used, distinct output | |
| 4 | No new standard ID that an existing shard could absorb | |
| 5 | Complexity proportionate to problem size | |

**SA-01 flag count:** {n}
**Interpretation:** Lean / Acceptable / Simplify

### Part 2 — SA-02 contract hygiene

| Check | Pass? | Finding |
|-------|-------|---------|
| Exit-artifact fields match mandatory schema | Y / N / N/A | |
| No new hardcoded relative paths introduced | Y / N | |
| Standards gap queue updated if gap found | Y / N / N/A | |

### Findings (if any)

**OA-F01 — {element}**
- Concern: {what the flag or check failure indicates}
- Recommendation: {specific action — remove, simplify, defer, or justify}

**OA-F02 — …**

### Verdict

{Proceed / Simplify then proceed / Redesign}

**Handoff to Engineer:** {Yes — brief is unchanged / Yes — brief revised as noted / No — blocked pending simplification}
```

## Escalation rules

1. **SA-01 flag count ≥ 3:** the brief MUST be revised and this check re-run before Engineer handoff. The Architect should identify which flags can be resolved by removing or deferring elements, and which require redesign.
2. **Any SA-02 check fails (N):**
   - Missing mandatory fields → update the template or artifact
   - Hardcoded paths → convert to symbolic references
   - Unqueued gap → append to the standards gap queue
3. **Gap-queue check surfaces a new gap:** notify the Standards Process Engineer before implementation starts. This does **not** block handoff but must not be forgotten — the queue entry serves as the durable record.

## Particularly relevant for

- Framework / `.cursor/` meta-work (new contexts, skills, standards, rules) — apply this check with extra scrutiny.
- Cross-stack changes that propose new shared abstractions should answer questions 1 and 5 with **concrete evidence**, not theoretical justification.
- When reviewing a full project decomposition, run this check **once per WU** but also assess the **collection**: does the total WU count and handoff graph feel proportionate to the project scope?
