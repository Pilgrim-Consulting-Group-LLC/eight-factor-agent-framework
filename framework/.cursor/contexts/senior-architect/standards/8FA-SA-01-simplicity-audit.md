# 8FA-SA-01 — Simplicity audit: over-architecture and artifact check

**Applies to:** framework changes, architecture plans, persona growth, new shards, and any work where process complexity may outpace delivery value.

## Intent

This audit exists to catch two failure modes:

1. over-architecting the product or framework
2. adding framework artifacts that exist to satisfy the framework rather than the engineer using it

## Core question

Before handing work to Engineer, ask:

> Does every element of this design or framework change exist because 8figure needs it now, or because it felt thorough to add?

If the honest answer is the latter, defer or remove it.

## Audit checks

### 1. Architecture and abstraction

- Does each new layer, shard, or document solve a present requirement?
- Could a tired engineer explain why it exists in one sentence?
- If deleted, what current requirement actually breaks?

### 2. Persona and handoff overhead

- Does each persona produce a distinct output the next persona actually uses?
- Is a new handoff reducing work or just adding ceremony?
- Could one existing persona own this safely instead?

### 3. Standards and artifact overhead

- Does a proposed new 8FA-* ID need its own shard, or can an existing shard absorb it without hurting selective loading?
- Are cross-links load-bearing or merely decorative?
- Does this framework addition make the repo easier to operate, or only more complete-looking?

## Scorecard

| Flag count | Interpretation | Action |
|------------|----------------|--------|
| 0 | Lean | Proceed |
| 1-3 | Acceptable | Justify each flag briefly |
| 4-7 | Risky | Simplify before proceeding |
| 8+ | Overbuilt | Return to requirements and redesign |

## Artifact

When this shard is cited, record:

- total flags
- what was removed or deferred
- why the remaining structure is still necessary

## Companions

- **8FA-QS-05** — AI-assisted review expectations
- **8FA-SA-01** is especially relevant for `.cursor` and `docs/framework` changes
