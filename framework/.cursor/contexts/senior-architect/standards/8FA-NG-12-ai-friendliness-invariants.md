# 8FA-NG-12 — AI-friendliness invariants

**Stack:** every Angular file
**Evidence:** file sizes, import patterns, comment density, type-narrowness across the entire `src/app/` tree
**Enforcement:** CI file-size scan + `automated:eslint` + `peer-review`

## Intent

LLM-driven development thrives or fails based on a small set of mechanical invariants in the codebase. The invariants below are not stylistic preferences — they are the difference between an AI agent that can correctly modify a file and one that hallucinates structures that don't exist.

## Rules

1. **File-size ceilings are non-negotiable.**
   - Components: 300 LOC soft, 400 LOC hard (template + class combined when inline).
   - Services: 500 LOC hard.
   - Stores: 400 LOC hard.
   - Templates (`.html` files): 250 LOC hard.
   Files at or above the soft limit trigger a refactor notice in the PR. Files above the hard limit MUST be decomposed before merge. **Why:** a file under ~300 LOC fits comfortably in an LLM's working context with surrounding files; above that, the model loses track of structure and starts inventing imports.
2. **No deep relative imports.** `../../../../foo` is forbidden. Use `@app/`, `@core/`, `@shared/`, `@features/<slice>` aliases (8FA-NG-01 R4). **Why:** an AI agent reading a file with deep relative imports cannot tell what slice the import belongs to without resolving it.
3. **Public API of a slice is one file.** `features/<slice>/index.ts` is the single source of truth for what the slice exports. **Why:** an AI agent searching for "what can I import from orders" reads one file, not eight.
4. **No magic strings for routes, events, or storage keys.** Define named constants:
   ```ts
   export const ROUTES = {
     orders: { list: '/orders', detail: (id: string) => `/orders/${id}` },
   } as const;
   ```
   **Why:** an AI agent that needs to navigate to a route should reach for a typed constant, not invent a string.
5. **No `any` and no `as any` in committed code** (8FA-NG-02 R3). **Why:** every `any` is a place where the AI agent's type inference becomes a guess.
6. **Discriminated unions over flag bags.** `AsyncState<T>` over four parallel booleans (8FA-NG-08 R8). **Why:** an AI agent generating a switch over a discriminated union gets exhaustiveness from the compiler; an AI agent reading four parallel booleans cannot tell which combinations are valid.
7. **Side effects are confined to known places.** `effect()`, HTTP calls in API services, mutations in stores. **Why:** an AI agent refactoring a component should be able to identify side-effecting code without grepping the entire file.
8. **Top-of-file imports only.** No `await import(...)` outside the route-level lazy-load pattern (8FA-NG-02 R7). **Why:** every dynamic import is a place where the AI agent's understanding of the module graph fails.
9. **Suffix-driven naming is mandatory** (8FA-NG-11 R1). **Why:** suffixes let the AI agent (and `rg`) locate files by type with certainty.
10. **One concept per file.** A `.component.ts` file exports one component. A `.service.ts` exports one service. **Why:** reasoning over multi-export files requires the AI agent to keep all exports in mind simultaneously.
11. **JSDoc on public service methods** (8FA-NG-11 R10). **Why:** a docstring + signature is the contract the AI agent reads before generating a call site. Without it, the agent guesses.
12. **No metaprogramming, no property-name strings into untyped objects, no `eval`-equivalents.** Decorators are fine (Angular requires them); reflection on user-defined types is not. **Why:** AI agents cannot reason through dynamic property access.
13. **AI-generated code is reviewed against this shard.** When a PR is significantly AI-generated, the Engineer's completion report cites 8FA-NG-12 explicitly and confirms each invariant. (Companion: 8FA-AI-01.)
14. **Standards IDs in PR descriptions.** Every PR lists the NG-* IDs applied. **Why:** standards IDs are a compact way to communicate what design decisions a PR encodes; AI agents tasked with future modifications read the PR history and pick up context faster.

## Design guardrails

1. **The codebase is the prompt.** Every conventions decision shapes how an LLM agent will modify the code. Optimize accordingly.
2. **Mechanical enforcement beats reviewer vigilance.** Every rule above that can become an ESLint rule SHOULD become one over time.

## Verification

- File-size scan in CI:
  ```bash
  find src/app -name '*.ts' -not -name '*.spec.ts' | xargs wc -l | awk '$1 > 400 && $2 != "total"'
  ```
  returns 0 lines.
- `rg "from '\\.\\./\\.\\./\\.\\." src/app` returns 0 hits.
- `rg "as any|: any" src/app` returns 0 hits (excluding tests with documented exceptions).
- AI-generated PRs cite 8FA-NG-12 in the completion report.

## Pre-completion checklist (cite when applying NG standards)

For any Angular WU, the Engineer's completion report SHOULD include:

```markdown
## Angular standards applied

- [ ] **NG-01** — slice structure honored; new code is standalone; no NgModule
- [ ] **NG-02** — `npm run typecheck`, `lint`, `format -- --check` all green; `--max-warnings=0`
- [ ] **NG-03** — components are OnPush; signal inputs/outputs; new control flow; no method calls in templates
- [ ] **NG-04** — DTOs translated at API boundary; typed errors; correlation IDs propagate
- [ ] **NG-05** — state ladder respected (local → slice service → store); discriminated `AsyncState`
- [ ] **NG-06** — lazy-loaded routes; functional guards; `withComponentInputBinding` for params
- [ ] **NG-07** — typed reactive forms; centralized validator catalog; server-error mapping
- [ ] **NG-08** — `AsyncState` for async ops; co-located skeletons; named empty states; one toast contract
- [ ] **NG-09** — coverage targets met; ATL queries; mocks honor LSP; no fdescribe / fit
- [ ] **NG-10** — a11y baseline (semantic HTML, focus, contrast); bundle budgets pass; OnPush; ngSrc
- [ ] **NG-11** — naming + JSDoc + slice public-surface conventions
- [ ] **NG-12** — file-size ceilings under hard limit; aliases used; no deep relative imports

Tier: { minimal | standard | enterprise }
Evidence: { ESLint output | coverage report | Lighthouse CI run | Architect note }
```

## Companions

8FA-NG-01, 8FA-NG-02, 8FA-NG-08, 8FA-NG-11, 8FA-AI-01, 8FA-FE-18, 8FA-ARCH-03.

## Owner persona

Senior Architect (defines invariants) + Senior Standards Process Engineer (mechanizes them in lint).
