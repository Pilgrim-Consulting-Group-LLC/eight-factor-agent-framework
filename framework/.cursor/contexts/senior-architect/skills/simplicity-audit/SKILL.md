# Skill: Simplicity audit

Run the **8FA-SA-01** scorecard against a design proposal, framework change, or new process/shard addition. Produce a flag count, what to remove or defer, and justification for what remains.

## When to use

- "simplicity check" / "are we over-engineering this?" / "run SA-01"
- Before handing a non-trivial framework or design change to Engineer
- New `.cursor/` shards, personas, or workflows proposed
- New abstraction layers, base classes, or shared modules proposed
- Any change where process complexity may outpace delivery value

## Inputs

- Design proposal, framework change, new shard/persona/process, or architecture plan
- [`../../standards/8FA-SA-01-simplicity-audit.md`](../../standards/8FA-SA-01-simplicity-audit.md)
- [`../../standards/8FA-SOLID-01-solid-principles-across-stacks.md`](../../standards/8FA-SOLID-01-solid-principles-across-stacks.md) (for over-abstraction checks)

## Outputs

1. **SA-01 scorecard** — flag count with interpretation
2. **Flags detail** — each flag with what to remove, defer, or justify
3. **Verdict** — proceed, simplify, or redesign

## Steps

### 1. Run the three audit dimensions

Evaluate the change against each 8FA-SA-01 dimension:

#### Architecture and abstraction

For each new layer, shard, abstraction, or document, ask:

| Question | Flag if answer is "no" or "uncertain" |
|----------|---------------------------------------|
| Does this solve a present requirement? | Flag: deferred need |
| Could a tired engineer explain why it exists in one sentence? | Flag: unclear purpose |
| If deleted, what current requirement actually breaks? | Flag: no concrete dependency |

#### Persona and handoff overhead

For each new persona, handoff, or process gate:

| Question | Flag if answer is "no" or "uncertain" |
|----------|---------------------------------------|
| Does this persona produce a distinct output the next persona actually uses? | Flag: ceremony-only handoff |
| Is this handoff reducing work or just adding ceremony? | Flag: process overhead |
| Could one existing persona own this safely instead? | Flag: unnecessary specialization |

#### Standards and artifact overhead

For each new 8FA-* ID, shard, cross-link, or artifact:

| Question | Flag if answer is "no" or "uncertain" |
|----------|---------------------------------------|
| Does this need its own shard, or can an existing shard absorb it? | Flag: shard bloat |
| Are cross-links load-bearing or merely decorative? | Flag: decorative coupling |
| Does this make the repo easier to operate, or only more complete-looking? | Flag: completeness theater |

### 2. Score and interpret

| Flag count | Interpretation | Action |
|------------|----------------|--------|
| 0 | Lean | Proceed |
| 1–3 | Acceptable | Justify each flag briefly |
| 4–7 | Risky | Simplify before proceeding |
| 8+ | Overbuilt | Return to requirements and redesign |

### 3. Produce the audit

```markdown
# Simplicity Audit (8FA-SA-01) — {scope description}

**Date:** {date}
**Reviewer:** Senior Architect

## Flags

### SA-FLAG-01 — {element}: {flag title}

**Dimension:** Architecture / Persona / Standards
**Question failed:** {the question from the audit}
**Recommendation:** Remove / Defer / Justify
**Justification (if keeping):** {why this is necessary now}

### SA-FLAG-02 — …

## Scorecard

| Dimension | Flags |
|-----------|-------|
| Architecture and abstraction | {n} |
| Persona and handoff overhead | {n} |
| Standards and artifact overhead | {n} |
| **Total** | **{n}** |

**Interpretation:** {Lean / Acceptable / Risky / Overbuilt}

## Actions taken

- Removed: {list or "nothing"}
- Deferred: {list or "nothing"}
- Justified: {list with one-line rationale each}

## Verdict

{Proceed / Simplify then proceed / Redesign}
```

## 8figure-specific checks

- `.cursor/` changes (new contexts, skills, rules): apply all three dimensions — this is the area most prone to framework growth outpacing delivery value
- New 8FA-* standard proposals: verify against existing registry for absorption opportunities before approving a new shard
- New abstraction layers in `src/server/modules/`: check if the existing tRPC router → ports → Drizzle repo pattern (8FA-ARCH-01 / 8FA-ARCH-02) already covers the need before adding another layer
- Frontend composables: verify the composable solves a real reuse case, not a hypothetical one
