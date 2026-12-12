# 8FA-NODE-03 — Error handling, observability, and structured logging

**Stack:** Node.js 24 + TypeScript — Express + tRPC server, scripts, agent / cron runners, integration workers  
**Evidence:** Logger usage and error patterns under `src/server/`

## Intent

Ensure Node.js code handles errors predictably, logs with structure for search and alerting, and provides enough observability to diagnose production issues without reproducing them locally.

## Rules

1. **Typed error classes.** Define domain-specific error classes extending `Error` with a `code` property (e.g., `ValidationError`, `NotFoundError`, `ExternalServiceError`). Use `instanceof` checks rather than string-matching error messages.
2. **Error boundaries at entry points.** Express middleware, the tRPC error formatter, CLI scripts, agent/cron runners, and integration worker top-level loops should have a top-level try/catch that logs the error and returns a safe response (or, for jobs, marks the run as failed). Interior code should let errors propagate as domain errors.
3. **Structured JSON logging.** Log as JSON objects with consistent fields: `{ level, message, timestamp, correlationId, ...context }`. Avoid `console.log('something happened ' + variable)` — use a logger that outputs structured JSON.
4. **Correlation IDs.** For request-driven code, propagate a correlation/request ID through the call chain so all log entries for one operation can be grouped. Use `AsyncLocalStorage` from `node:async_hooks` to carry the ID through async boundaries without manual parameter threading.
5. **Log levels.** `error` for failures needing attention; `warn` for degraded states; `info` for significant business events; `debug` for development (disabled in production or behind a flag).
6. **No swallowed errors.** Every `catch` block must either log, rethrow, or return a meaningful failure. Empty catches are forbidden.
7. **Async error handling.** Always `await` promises or attach `.catch()`. Unhandled promise rejections crash Node.js — they must be caught at the boundary.
8. **Sensitive data exclusion.** Never log tokens, passwords, PII, or full request/response bodies. Log identifiers and metadata only (see **8FA-SEC-04**).
9. **Health checks and metrics.** The Express server must expose a `/healthz` (or equivalent) endpoint and emit key metrics (request count, error rate, latency, LLM call success rate, integration sync success rate) per 8FA-OBS-01. Agent / cron runners must emit per-run start, success, failure, and duration events.

## Design guardrails

1. **Single Responsibility (S):** Error translation (domain error → HTTP response) belongs at the boundary, not in business logic.
2. **Open/Closed (O):** New error types are added as new classes without modifying the error handler — the handler dispatches by type.
3. **Dependency Inversion (D):** Business logic depends on a logger interface, not a concrete logging library. Swap implementations for testing.

## Verification

- Custom error classes exist for distinct failure modes.
- Entry points have top-level error boundaries.
- Log output is structured JSON with consistent fields.
- No empty catch blocks.
- No PII or secrets in log statements.

## Companions

- **8FA-NODE-01** — project structure (where error classes live).
- **8FA-OBS-01** — observability and correlation (correlation ID propagation, log schema, dashboards).
- **8FA-SEC-04** — PII and logging hygiene.
- **8FA-TRPC-01** — tRPC error formatter (where domain errors are mapped to wire errors).
- **8FA-INTEGRATIONS-01** — outbound HTTP and webhook error handling.
- **8FA-LLM-01** — LLM call error handling and retry semantics.
