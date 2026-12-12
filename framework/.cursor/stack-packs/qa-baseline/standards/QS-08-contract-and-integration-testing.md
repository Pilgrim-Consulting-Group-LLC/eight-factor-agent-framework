# QS-08 — Contract and integration testing

**Applies to:** API boundaries between frontend and backend, between backend services, and between the project and third-party integrations. Any change that modifies request / response shapes or integration contracts.
**Enforcement:** `peer-review` (QA + Architect) + `automated:contract-test|schema-validation` (project's contract test command — Pact, OpenAPI validators, JSON Schema, etc.).
**Tier alignment:** required when API contracts exist (`tier: standard` and above); optional but recommended for `tier: minimal`.

## Intent

[QS-02](QS-02-integration-testing-and-data-isolation.md) covers integration testing broadly. This shard fills the **contract testing** gap — verifying that producers and consumers of an API agree on the shape of data exchanged.

## API contract enforcement

### Source of truth

- When an **OpenAPI / GraphQL / gRPC schema** exists, it is authoritative.
- When no schema exists, the **actual response shapes documented in controller / route tests** serve as the implicit contract.

### Contract validation rules

1. **Response shape changes are breaking changes.** Removing a field, changing a field type, or altering the envelope structure requires a versioned migration path or a feature flag.
2. **Additive changes are safe.** Adding new optional fields to a response does not break consumers, **provided the consumer ignores unknown fields** (which TypeScript / dataclass / record-style consumers enforce by default).
3. **Request validation is strict.** The backend must validate incoming request shapes and return clear error responses for malformed requests.

## Consumer-driven contracts

### Frontend → backend

The frontend documents what fields it depends on for each API endpoint it consumes:

1. **TypeScript interfaces** (or stack equivalent) in the frontend define the expected response shape. These are the **consumer contracts**.
2. **Backend tests** must verify that the actual response matches the shape the frontend expects. If a backend change would break a frontend interface, **the test fails before merge**.
3. **Shared types** (when both stacks share a code-generated client / type definition): that definition is the contract.

### Third-party integration contracts

1. **Webhook payloads:** document the expected shape of incoming webhooks. Validate the shape at the handler entry point — reject or log unexpected shapes rather than silently processing partial data.
2. **API responses:** **pin the API version** used (e.g. `Stripe-Version: 2024-04-10`); document the pinned version in the integration config.
3. **Mock fixtures:** integration tests use **recorded fixtures** (snapshots of real API responses) rather than calling live APIs. Update fixtures when the pinned API version changes.

## Contract test patterns

### Snapshot / golden-file comparison

1. Record the current API response as a **golden file** (JSON snapshot).
2. In the test suite, call the endpoint and compare the **shape** (field names + types, not values) against the golden file.
3. When the shape intentionally changes, update the golden file and document the change.

### Schema validation

1. Define the response schema (JSON Schema, TypeScript type, OpenAPI definition, Pact contract).
2. In tests, validate actual responses against the schema.
3. Schema changes require **explicit approval** — they are contract changes.

### Consumer-driven contracts (Pact-style)

1. The consumer (frontend / downstream service) declares its expectation as a Pact / contract file.
2. The producer (backend) runs a verification step in CI that exercises every endpoint against every published contract.
3. A producer change that breaks any consumer contract fails the producer's CI **before** the breaking change merges.

### Integration test boundaries

| Scenario | Test approach |
|----------|---------------|
| Backend endpoint + database | Integration test with real DB (per [QS-02](QS-02-integration-testing-and-data-isolation.md)) |
| Frontend → backend API | Contract test: frontend expects shape X, backend test verifies shape X is produced |
| Backend → third-party API | Mock fixture test: use recorded responses, validate handling of success / error / timeout |
| Backend → analytics DB / OLAP | Integration test with real OLAP store (per [QS-02](QS-02-integration-testing-and-data-isolation.md)); verify query output shape |

### When to mock vs integrate

- **Mock** when the dependency is external (third-party APIs) or slow / expensive to set up.
- **Integrate** when the dependency is internal (your own DB / cache / search index / queue) and the test environment supports it.
- **Never mock the database for integration tests** — that defeats the purpose (per [QS-02](QS-02-integration-testing-and-data-isolation.md)).

## Verification checklist

- [ ] API response shapes are covered by tests (snapshot, schema, or explicit assertion).
- [ ] Breaking response changes are flagged by failing tests before merge.
- [ ] Third-party integration tests use versioned fixtures, not live API calls.
- [ ] Webhook handlers validate incoming payload shape at entry point.

## Companions

- [QS-02](QS-02-integration-testing-and-data-isolation.md) — integration testing and data isolation
- [QS-04](QS-04-ci-gates-and-flake-discipline.md) — flake discipline for contract test suites
- **`security-baseline-web/SEC-05`** — input validation (request-side enforcement)
