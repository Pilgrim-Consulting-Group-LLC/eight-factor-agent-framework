# Skill: Over-architecture check

Mandatory **Validate-phase gate**. Runs on every unit before handoff to Engineer. Combines a fast 8FA-SA-01 track with 8FA-SA-02 contract hygiene checks. Target: under 2 minutes, blocking.

If this check produces findings at the blocking threshold, the brief must be revised before implementation starts.

## When to use

- At the end of Phase 2 (Validate) for every unit, before handing off to Engineer
- When reviewing a project-inception decomposition (Phase 9) across all units
- When a brief proposes a new abstraction layer, new persona, new 8FA-* shard, or new process artifact
- Activation phrases: "over-architecture check" / "OA check" / "is this too heavy?" / "check for over-engineering"

## Inputs

- The brief or unit-of-work file under review
- [`../../standards/8FA-SA-01-simplicity-audit.md`](../../standards/8FA-SA-01-simplicity-audit.md) — simplicity audit
- [`../../standards/8FA-SA-02-output-contracts-and-structural-hygiene.md`](../../standards/8FA-SA-02-output-contracts-and-structural-hygiene.md) — output contracts and structural hygiene
- [`../../standards/8FA-SOLID-01-solid-principles-across-stacks.md`](../../standards/8FA-SOLID-01-solid-principles-across-stacks.md) — for abstraction checks

## The check — two-part scorecard

### Part 1 — SA-01 fast track (5 questions, target ≤60 seconds)

Five binary questions derived from 8FA-SA-01's most common over-architecture failure modes. Answer Y (lean) or N (flag) for each.

| # | Question | Y = lean | N = flag |
|---|----------|----------|----------|
| 1 | Does every new layer or abstraction in this unit exist because 8figure needs it now (not because it felt thorough)? | Y | Flag: speculative abstraction |
| 2 | Could a tired engineer explain the purpose of every new file or class in one sentence? | Y | Flag: unclear purpose |
| 3 | Are all new handoffs between personas producing a distinct output the next persona actually uses? | Y | Flag: ceremony-only handoff |
| 4 | Does any proposed new 8FA-* shard need its own ID, or can an existing shard absorb it without hurting selective loading? | Y | Flag: shard bloat |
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
| 1 | Do the unit's exit artifacts match their mandatory-field schema (per 8FA-SA-02 §A)? | Y / N / N/A | If the unit produces a completion report, verify all mandatory fields are present in the template it references. N/A if the unit has no exit artifact yet. |
| 2 | Does the unit introduce any new hardcoded relative paths that should instead use symbolic path references (per 8FA-SA-02 §B)? | Y / N | Check any new `.md` files in the brief for `../` chains. Y = no new hardcoded paths (or paths use symbolic aliases). |
| 3 | Does the brief expose a standards gap that needs to be written to the gap queue (per 8FA-SA-02 §C)? | Y / N / N/A | If a gap is mentioned in `## Pre-flight standards gaps` or is otherwise evident, it must be appended to the gap queue. Y = gap queued or no gap found. N/A if no standards gap exists. |

## Output format

```markdown
## Over-architecture check — {unit title}

**Date:** {date}
**Phase:** Validate

### Part 1 — SA-01 fast track

| # | Question | Y = lean | N = flag |
|---|----------|----------|----------|
| 1 | New layers exist because 8figure needs them now | Y / N | |
| 2 | Every new file/class explainable in one sentence | Y / N | |
| 3 | All new handoffs produce a used, distinct output | Y / N | |
| 4 | No new 8FA-* shard that an existing shard could absorb | Y / N | |
| 5 | Complexity proportionate to problem size | Y / N | |

**SA-01 flag count:** {n}
**Interpretation:** Lean / Acceptable / Simplify

### Part 2 — SA-02 contract hygiene

| Check | Pass? | Finding |
|-------|-------|---------|
| Exit artifact fields match mandatory schema | Y / N / N/A | |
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

1. **SA-01 flag count ≥ 3:** The brief must be revised and this check re-run before Engineer handoff. The Architect should identify which flags can be resolved by removing or deferring elements, and which require redesign.
2. **Any SA-02 check fails (N):** The specific issue must be fixed before handoff:
   - Missing mandatory fields → update the template or artifact
   - Hardcoded paths → convert to symbolic references
   - Unqueued gap → append to the standards gap queue
3. **Gap-queue check surfaces a new gap:** Notify the Standards Process Engineer before implementation starts. This does not block handoff but must not be forgotten — the queue entry serves as the durable record.

## 8figure-specific notes

- `.cursor/` meta-work (new contexts, skills, standards, rules) is the area most prone to over-architecture. Apply this check with extra scrutiny.
- Cross-stack changes that propose new shared abstractions should answer question 1 and 5 with concrete evidence, not theoretical justification.
- When reviewing a full Phase 9 decomposition, run this check once per unit but also assess the collection: does the total unit count and handoff graph feel proportionate to the project scope?
