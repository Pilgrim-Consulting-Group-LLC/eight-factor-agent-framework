# 8FA-AI-01 — AI output validation patterns

**Applies to:** all code generated or substantially modified by AI tools (Cursor, Claude, GPT, Copilot, or any LLM-assisted development). Any PR where a significant portion of the diff was AI-generated.

## Intent

8FA-QS-05 defines review expectations for AI-generated code (the reviewer's job). This shard defines reusable patterns for the **Engineer** to validate AI output **before** committing — preventing slop at the source rather than catching it at review.

## Contract-first development

When using AI to implement a feature:

1. **Define the interface first.** Write the TypeScript interface, port (8FA-ARCH-02), tRPC procedure shape (8FA-TRPC-01), or React component prop type before asking the AI to implement the body. This gives the AI a target shape and gives you a verification anchor.
2. **Provide the constraints.** Tell the AI which 8FA-* standards apply, which patterns to follow (existing service layer, existing hooks, the closest sibling adapter under `integrations/providers/`), and what not to do.
3. **Scope the request.** Ask for one function, one component, or one test at a time — not "implement the entire feature." Smaller requests produce more predictable output.

## Golden-file checks

For critical code paths (auth, tenant isolation, data mutations, billing):

1. **Write the test first** with expected inputs and outputs (golden file or inline assertions).
2. **Generate the implementation** with AI.
3. **Run the test.** If it passes, review the implementation for correctness, style, and security. If it fails, the AI output is wrong — do not adjust the test to match the AI output.

This ensures the AI is meeting your specification, not the other way around.

## Slop prevention checklist

Before committing AI-generated code, the Engineer must verify:

| # | Check | What to look for |
|---|-------|-----------------|
| 1 | **No stale comments** | AI often generates comments that narrate what the code does ("// Get the user") rather than explaining why. Remove these per project style (8FA-QS-05). |
| 2 | **No hallucinated imports** | AI may import modules, functions, or classes that do not exist in the codebase. Verify every import resolves. |
| 3 | **No duplicate logic** | AI may reimplement something that already exists in a service, utility, or composable. Search the codebase for existing implementations before accepting. |
| 4 | **No gratuitous abstractions** | AI tends to over-abstract (unnecessary base classes, generic interfaces for a single implementation, factory patterns for two cases). Apply 8FA-SA-01 scrutiny. |
| 5 | **No hardcoded values** | AI may hardcode URLs, API keys, tenant IDs, or configuration that should come from the typed env loader / `AppContext` (per 8FA-NODE-04, 8FA-ARCH-04, 8FA-SEC-08). |
| 6 | **No swallowed errors** | AI frequently generates empty catch blocks or logs-and-continues for errors that should propagate as domain errors (per 8FA-NODE-03). |
| 7 | **No missing tenant scoping** | AI-generated queries may omit `agencyId` / `clientId` filtering, creating cross-tenant data leakage (per 8FA-SEC-02). LLM-fronting code may pass cross-tenant data to a model without filtering — see 8FA-LLM-01 rule 11. |
| 8 | **Consistent patterns** | The generated code follows the existing patterns in the file/module, not a different convention the AI prefers. |

## Review escalation

AI-generated code that touches the following areas MUST receive explicit human review regardless of AI confidence or test passage:

| Area | Why | Reviewer |
|------|-----|----------|
| Auth or session handling | Token/credential mishandling is subtle and high-impact | Security persona |
| Tenant isolation (`agencyId` / `clientId` scoping in Drizzle queries, tRPC procedures, and LLM context) | Cross-tenant data leakage is a critical severity | Architect + Security |
| Data schema changes | Migrations are irreversible in production | Architect |
| Payment/billing flows | Financial impact, Stripe API misuse | Architect + manual verification |
| New API endpoints (public) | Attack surface expansion | Security persona |

## 8figure-specific guidance

- **Drizzle queries:** AI-generated Drizzle queries frequently omit `agencyId` / `clientId` predicates, use `db.select()` (selecting all columns), or place SQL in a service rather than a `*.repo.ts` file. Always verify against 8FA-DRIZZLE-01 + 8FA-DATA-04 + 8FA-SEC-02.
- **tRPC procedures:** AI may generate procedures that contain SQL or business logic in the router body, or invent base procedures that don't exist. Verify against 8FA-TRPC-01 (router ≤ 200 LOC, body delegates to service).
- **Ports & adapters:** AI may add an `if (slug === 'foo')` branch to existing glue code instead of writing a new adapter against the existing port. Verify against 8FA-ARCH-02 (the "second adapter" rule).
- **LLM call sites:** AI may emit `JSON.parse(completion.content)` without a Zod schema, or concatenate user text into the system prompt without delimiters. Verify against 8FA-LLM-01 rules 1–3 every time.
- **Outbound HTTP:** AI may emit raw `fetch(externalUrl, ...)` without a timeout, retry policy, or allowlist. Verify against 8FA-INTEGRATIONS-01 rule 5.
- **React 19 vs React 18:** AI may generate `React.FC<Props>`, `useEffect`-based data fetching, or class components instead of the patterns in 8FA-FE-03 / 8FA-FE-04.

## Companions

- **8FA-QS-05** — AI-assisted code review expectations (reviewer perspective)
- **8FA-SA-01** — Simplicity audit (catching over-architecture in AI output)
- **8FA-SOLID-01** — SOLID principles (validating AI structural decisions)
- **8FA-ARCH-02** — Ports & adapters (catches the "if/else branch instead of new adapter" failure)
- **8FA-TRPC-01** — tRPC procedure / router shape
- **8FA-DRIZZLE-01** — Drizzle repo discipline
- **8FA-LLM-01** — LLM-specific output validation, prompt assembly, tooling allowlists
- **8FA-INTEGRATIONS-01** — outbound HTTP + webhook discipline
- **8FA-FE-01** — React 19 + Vite 7 vertical-slice layout
