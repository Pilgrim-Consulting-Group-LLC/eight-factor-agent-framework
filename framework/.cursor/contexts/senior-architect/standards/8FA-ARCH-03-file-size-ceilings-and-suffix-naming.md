# 8FA-ARCH-03 — File-size ceilings and suffix-driven naming

**Stack:** All TypeScript files under `src/`
**Source of truth:** `docs/plans/refactor/code-review.md` Part 4 — "AI-Friendliness Checklist" rules 1, 2, 3, 8

## Intent

Ship code that an AI agent can read in one pass and that a human can hold in working memory. The two mechanical levers are file size and naming uniformity. Above 500 LOC, AI context cost balloons and accuracy drops measurably; below 300 LOC, comprehension is fast. Suffix-driven naming lets the AI (and humans) know what shape to expect from a file before opening it.

## Rules

1. **Hard file-size ceiling: 500 LOC.** No file exceeds 500 LOC at merge. PRs that push a file past 500 are blocked until the file is decomposed. Exemptions require an Architect waiver documented in the WU completion report — and the waiver is a **target for the next refactor**, not a permanent license.
2. **Soft target: 300 LOC.** Engineers aim for ≤ 300 LOC on new files. Files in the 300–500 LOC range are acceptable but flagged in code review for "should we split this now or later?"
3. **Generated code is exempt.** Drizzle migrations under `drizzle/migrations/`, generated `*.d.ts`, and `pnpm-lock.yaml` are not LOC-counted. Hand-written code in `drizzle/schema*.ts` IS counted.
4. **One concept per file, signaled by suffix.** New files MUST use one of the canonical suffixes:

   | Suffix | What lives there | Example |
   |---|---|---|
   | `*.port.ts` | Interface defining a collaborator a module needs | `llm.port.ts`, `metric-provider.port.ts` |
   | `*.adapter.ts` | Generic concrete implementation of a port | `vault-store.adapter.ts` |
   | `*.provider.ts` | Adapter for an external data/metric source | `klaviyo.provider.ts`, `forge.provider.ts` |
   | `*.repo.ts` | Aggregate-scoped repository (Drizzle queries) | `client.repo.ts`, `agency.repo.ts` |
   | `*.service.ts` | Use cases (no SQL, no HTTP) for a module | `metric.service.ts` |
   | `*.router.ts` | Thin tRPC procedure file | `client.router.ts` |
   | `*.signal.ts` | A single watchdog signal | `low-engagement.signal.ts` |
   | `*.agent.ts` | A single agent (declares meta + schedule + run) | `churn-risk.agent.ts` |
   | `*.channel.ts` | A single notification channel | `slack.channel.ts` |
   | `*.registry.ts` | Catalog + lookup for a port's adapters | `metric.registry.ts` |
   | `*.catalog.ts` | Enumeration of registered items (companion to a registry) | `metric.catalog.ts` |
   | `*.types.ts` | Plain types / Zod schemas | `client.types.ts` |
   | `*.test.ts` / `*.test.tsx` | Vitest tests, co-located with source | `metric.service.test.ts` |
   | `*.mock.ts` | Hand-rolled mock implementing a port | `llm.mock.ts` |

   The suffix tells the AI (and humans) what shape to expect. Files without a suffix are reserved for special cases: `index.ts` (public API), `domain.ts` (entities), `ports.ts` (collated interfaces for one module), `composition.ts`, `App.tsx`, page components.

5. **One concept per file, period.** A `metric.service.ts` does not also contain a Slack channel or a Drizzle query. If a file logically holds two concepts, split before merging.
6. **Module READMEs are mandatory and ≤ 80 lines.** Every `src/server/modules/<slice>/` and `src/client/features/<slice>/` ships a `README.md` containing: purpose (1 paragraph), public API (the `index.ts` exports), ports it depends on, adapters it ships, how to add a new instance of the module's "thing of a kind" (3–10 lines). This is the file the AI reads before editing.
7. **Naming is uniform across modules.** `register()`, `list()`, `get(slug)`, `require(slug)` on every registry. `meta`, `slug`, `displayName` on every adapter. The AI learns the pattern once.
8. **Comments explain *why*, not *what*.** Bad: `// loop over signals`. Good: `// signal failures contribute 0 — never abort the whole evaluation`. Comments that narrate code are noise the AI has to discount; comments that capture intent or constraints are signal.

## Design guardrails

1. **Splitting a god file is not "moving the problem around."** A 1,800-LOC file split into six 300-LOC files is genuinely better — even if no logic changed — because each smaller file fits in the AI's context window and can be reasoned about independently.
2. **Suffixes are part of the public contract.** Renaming `klaviyo.ts` to `klaviyo.provider.ts` is not just cosmetic — it's a signal to every reader (human or AI) that this file implements the `MetricProvider` port.
3. **Resist the pull of "shared utility files."** When two modules need the same helper, ask first: which module *owns* the concept? Promote the helper there, and let the other import from its `index.ts`. A `lib/utils.ts` grab-bag is the start of the next god module.

## Verification

- `find src -type f \\( -name '*.ts' -o -name '*.tsx' \\) -not -path '*/node_modules/*' -not -path '*/dist/*' -not -path '*/drizzle/migrations/*' | xargs wc -l | awk '$1 > 500 {print}'` — output is the list of files over the hard ceiling. New entries require an Architect waiver.
- A future Semgrep / lint rule (`8fa-arch-03-file-too-long`) will block merges; until it ships, this is enforced in code review.
- Every new module ships a `README.md` ≤ 80 lines.
- Suffix usage is consistent: `find src/server/modules -name '*.ts' | grep -vE '\\.(port|adapter|provider|repo|service|router|signal|agent|channel|registry|catalog|types|test|mock)\\.ts$|^.*\\b(index|domain|ports|composition)\\.ts$'` should mostly return 0 hits over time.

## Owner persona

Senior Architect (waiver authority on the 500 LOC ceiling) + Senior Engineer (split-or-defer call during implementation) + Senior Standards Process Engineer (mechanical rule authoring).

## Companions

8FA-ARCH-01 (modular-monolith layout), 8FA-ARCH-02 (port + adapter shape), 8FA-FE-01 (frontend slicing).
