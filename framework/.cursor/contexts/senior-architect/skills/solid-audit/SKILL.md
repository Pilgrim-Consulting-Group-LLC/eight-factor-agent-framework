# Skill: SOLID audit

Audit code for SOLID principle compliance using **8FA-SOLID-01**. Produce findings with specific violations, principle tension analysis, and recommended fixes.

## When to use

- "audit for SOLID" / "check SOLID compliance" / "SOLID review"
- PR introduces a new base class, shared interface, or abstract module
- A service class has more than three injected dependencies
- PR adds mode flags, type-switching, or growing if/else chains
- A subclass or implementation overrides base behavior
- PR creates a new shared module or composable consumed by multiple callers
- Cross-stack or multi-service architecture changes

## Inputs

- Code files, PR diff, or a completed unit of work
- [`../../standards/8FA-SOLID-01-solid-principles-across-stacks.md`](../../standards/8FA-SOLID-01-solid-principles-across-stacks.md)
- [`../../standards/8FA-SA-01-simplicity-audit.md`](../../standards/8FA-SA-01-simplicity-audit.md) (to guard against over-applying SOLID)

## Outputs

1. **SOLID findings table** — per-file or per-module findings with principle, severity, and fix
2. **Principle tensions** — any SOLID tensions identified and resolution applied
3. **Anti-pattern scan** — matches against the 8FA-SOLID-01 anti-pattern table

## Steps

### 1. Identify the stack(s) in scope

Map affected files to the 8FA-SOLID-01 stack columns: Node.js / TypeScript server, React 19 client, tRPC, Drizzle / MySQL, Ports & adapters, Composition root. Load only the relevant rows from each principle's mapping table.

### 2. Evaluate each principle

For each file or module in scope, assess:

| Principle | Question | Signal of violation |
|-----------|----------|---------------------|
| **S — Single Responsibility** | Does this module have one reason to change? | tRPC procedure body contains SQL AND business logic AND outbound HTTP; React hook fetches AND mutates AND formats |
| **O — Open/Closed** | Is new behavior added by extension or by modifying existing code? | Growing `if (provider === 'x')` chains in service code instead of new adapters behind a port (8FA-ARCH-02) |
| **L — Liskov Substitution** | Do subtypes honor base contracts? | A new adapter for an existing port narrows the return shape, throws different errors, or weakens preconditions |
| **I — Interface Segregation** | Are consumers forced to depend on methods they don't use? | God ports / kitchen-sink `AppContext` extensions / utility modules exporting unrelated symbols |
| **D — Dependency Inversion** | Are dependencies injected or instantiated inline? | `new SomeClient()` inside service methods, direct `process.env` reads outside the typed env loader (8FA-NODE-04), inline `mysql2` connections outside `src/server/db/` |

### 3. Scan for anti-patterns

Check each file against the 8FA-SOLID-01 anti-pattern table:

| Anti-pattern | Violates | What to look for |
|-------------|----------|------------------|
| God class / god controller | S, I | Classes > 300 lines with multiple unrelated methods |
| Flag-driven behavior | O | `if mode === 'x'` / `if type === 'y'` branching |
| Breaking base contracts | L | Subclass overrides that change return types or error behavior |
| Kitchen sink interfaces/exports | I | Modules exporting 10+ unrelated symbols |
| Inline instantiation | D | `new Service()` inside business logic |
| Over-abstraction | SA-01 | Interfaces with only one implementation, abstractions for hypothetical variation |

### 4. Evaluate principle tensions

When two SOLID principles conflict in the code, apply the 8FA-SOLID-01 tension hierarchy:

| Tension | Resolution |
|---------|-----------|
| SRP vs DRY | Prefer duplication over the wrong abstraction |
| OCP vs YAGNI | Don't build extension points until a second case appears |
| DIP vs simplicity | Inject only when the class has tests or multiple callers |
| ISP vs practicality | Split only when the interface forces meaningless implementations |
| LSP vs performance | Optimizations are fine if the observable contract is preserved |

Record which tensions were found and which resolution was applied.

### 5. Produce the findings

Write findings in this format:

```markdown
# SOLID Audit — {scope description}

**Date:** {date}
**Files reviewed:** {list}

## Findings

### SOLID-01 — {file/module}: {finding title}

**Principle:** {S / O / L / I / D}
**Severity:** Critical / High / Medium / Low
**Description:** {what violates the principle}
**Stack guidance:** {relevant row from 8FA-SOLID-01 mapping table}
**Recommendation:** {specific fix}

### SOLID-02 — …

## Anti-pattern matches

| File | Anti-pattern | Principle | Severity | Recommendation |
|------|-------------|-----------|----------|----------------|

## Principle tensions

| Tension | Where | Resolution applied |
|---------|-------|--------------------|

## Summary

- Total findings: {count}
- Critical/High: {count}
- Over-abstraction flags (8FA-SA-01): {count}
- Verdict: {Clean / Minor issues / Needs refactoring}
```

## 8figure-specific checks

- tRPC routers in `src/server/<module>/router.ts`: verify ≤ 200 LOC, body delegates to a service, both `.input` and `.output` Zod schemas present (8FA-TRPC-01)
- Server services: verify dependencies arrive via `AppContext` or explicit args (no `new SomeClient()` in service bodies); errors mapped to domain errors (8FA-NODE-03 + 8FA-ARCH-04)
- Drizzle repos in `*.repo.ts`: verify focused responsibility per aggregate; no business logic; tenant predicate present (8FA-DRIZZLE-01)
- Ports & adapters under `src/server/<module>/ports/` and `adapters/`: verify the second-adapter rule (8FA-ARCH-02) — branching on provider in service code is a violation
- React hooks in `src/client/hooks/` (and feature hooks): verify single-behavior focus; data fetching goes through tRPC + TanStack Query, not raw `fetch` (8FA-FE-03, 8FA-FE-04)
- Check that any `over-abstraction` flag triggers 8FA-SA-01 consideration
