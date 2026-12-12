# 8FA-TEST-01 — Contract and integration testing

**Applies to:** API boundaries between the React client and the tRPC server, between server modules, and between 8figure and external integrations (Stripe, Meta, Google, LLM providers, AWS, etc.). Any change that modifies request/response shapes or integration contracts.

## Intent

8FA-QS-02 covers integration testing broadly and 8FA-NODE-05 / 8FA-FE-07 cover stack-specific test strategies. This shard fills the remaining gap: **contract testing** — verifying that producers and consumers of an API agree on the shape of the data exchanged.

In 8figure the contract is unusually well-defined because tRPC + Zod produce a typed router whose input and output schemas are the contract. This shard codifies how to keep that contract honest under change.

## API contract enforcement (tRPC)

### Source of truth

Each tRPC procedure declares `.input(zSchema)` and `.output(zSchema)` per 8FA-TRPC-01. **Those schemas are the contract.** The generated `AppRouter` type is the consumer-facing surface; the React client uses it via `@trpc/react-query` so any shape break is a TypeScript error.

### Contract validation rules

1. **Output shape changes are breaking changes.** Removing a field, narrowing a type, or changing a discriminator requires a versioned procedure (`procedure.v2`) or a feature flag (8FA-DEPLOY-01).
2. **Additive changes are safe** when the new field is optional and the existing client handles `undefined`. Add it to the Zod schema first, then ship the consumer.
3. **Input validation is strict.** Reject unknown / extra keys at the schema level (`z.object({...}).strict()` where appropriate). Do not "tolerate" extra fields silently.
4. **Errors are part of the contract.** Use the typed error mapping from 8FA-TRPC-01; do not introduce new ad-hoc error shapes inside procedure bodies.

## Consumer-driven contracts

### React client expectations of the server

The client expectations are encoded in the `AppRouter` type itself — there is no separate "frontend interface" file to keep in sync. To keep the contract honest:

1. **Type-check the client against the server** as a CI gate (`pnpm typecheck` runs across the workspace). A breaking server change surfaces as a failing client typecheck.
2. **Hooks (8FA-FE-04)** consume procedures via `trpc.<router>.<procedure>.useQuery / useMutation`. Tests for hooks pin both the input shape passed in and the output shape they assert on.
3. **No stringly-typed wrappers** that erase the contract (e.g. wrapping every result in `{ data: any, error: any }` defeats the typed router).

### External integration contracts

For Stripe, Meta, Google, LLM providers, AWS, and other outbound integrations (8FA-INTEGRATIONS-01):

1. **Webhook payloads:** Validate the payload at the handler entry with a Zod schema **after** signature verification. Reject or quarantine unexpected shapes; do not silently process partial data.
2. **API responses:** Pin the provider API version in the adapter (e.g. Stripe `apiVersion`, Meta Graph API version). Record the pinned version in `integrations/providers/<name>/README.md` or equivalent.
3. **Mock fixtures:** Integration tests use recorded fixtures (snapshots of real provider responses) rather than calling live APIs. Update fixtures when the pinned version changes; commit the diff to make the contract change reviewable.
4. **LLM contracts:** LLM responses are also untyped network payloads — validate every model output with Zod per 8FA-LLM-01 R1, R6 and treat the schema as part of the contract surface.

## Contract test patterns

### Snapshot / golden-file comparison

1. Record the current procedure output (or webhook handler output) as a JSON snapshot.
2. In Vitest, call the procedure (or handler) and compare the response shape (field names and types, not values) against the snapshot.
3. When the shape intentionally changes, update the snapshot and document the change in the PR.

### Schema validation

1. The Zod schema on `.output(...)` IS the schema. In tests, parse actual responses through `procedure.def.output.parse(...)` (or call via the typed client) — a parse failure is a contract failure.
2. For external providers, define a Zod schema in the adapter and assert that recorded fixtures parse cleanly. When a fixture stops parsing, the provider changed the contract.
3. Schema changes require explicit approval — they are contract changes.

### Integration test boundaries

| Scenario | Test approach |
|----------|--------------|
| tRPC procedure + Drizzle/MySQL | Integration test with real MySQL (per 8FA-QS-02 + 8FA-DRIZZLE-01); use the typed caller |
| React client → tRPC server | Type-check is the primary contract gate; hook tests assert on output shape via the typed client |
| Server → external provider (Stripe, Meta, Google, AWS) | Mock fixture test: recorded responses parsed through the adapter's Zod schema; cover success / error / timeout / 429 |
| Server → LLM provider | Mock the `LLMProvider` port (8FA-LLM-01); assert tool-call shape and Zod-parse the model's structured output |
| Inbound webhook | Integration test of the handler against signed fixture payloads (good signature, bad signature, replay) per 8FA-INTEGRATIONS-01 |

### When to mock vs integrate

- **Mock** when the dependency is an external network service (Stripe, Meta, Google, LLM providers, AWS APIs) or slow/expensive to set up.
- **Integrate** when the dependency is internal (MySQL via Drizzle, Redis if used in CI) and the test environment supports it.
- **Never mock** the database for integration tests — that defeats the purpose (per 8FA-QS-02 + 8FA-DRIZZLE-01).

## Verification

- Every changed tRPC procedure has its `.input` / `.output` schema covered by at least one Vitest case.
- A breaking change to an `.output` schema is detected by a failing client typecheck OR a failing snapshot test before merge.
- External integration tests use versioned recorded fixtures, not live API calls.
- Webhook handlers validate signatures (8FA-INTEGRATIONS-01 R7) AND payload shape at entry.
- LLM-fronting code validates model output via Zod (8FA-LLM-01 R1).

## Companions

- **8FA-QS-02** — Integration testing and data isolation (test infrastructure)
- **8FA-TRPC-01** — tRPC procedure / router shape; `.input` / `.output` Zod schemas as the contract
- **8FA-DRIZZLE-01** — Drizzle repo testing patterns (real MySQL in CI)
- **8FA-FE-04** — React data fetching (typed-client consumer side)
- **8FA-NODE-05** — Vitest patterns and integration test scaffolding
- **8FA-FE-07** — React client testing strategy (component / hook / E2E)
- **8FA-INTEGRATIONS-01** — webhook signature verification + payload validation
- **8FA-LLM-01** — LLM output validation as a contract surface
- **8FA-DEPLOY-01** — feature flags and versioned procedures for breaking changes
