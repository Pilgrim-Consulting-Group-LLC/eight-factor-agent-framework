# 8FA-NODE-06 — Async patterns, streams, and concurrency safety

**Stack:** Node.js 24 + TypeScript — Express + tRPC server, scripts, agent / cron runners, integration workers  
**Evidence:** `async/await` usage, stream processing, concurrent outbound API calls

## Intent

Ensure Node.js code handles asynchronous operations correctly, avoids common concurrency pitfalls, and uses streams/batching for large data processing.

## Rules

1. **`async/await` over raw promises.** Use `async/await` for clarity. Chain `.then()` only when composing independent promise pipelines.
2. **Always handle rejections.** Every `await` should be in a try/catch or the calling function should propagate the rejection. Every `.then()` chain must end with `.catch()`. Unhandled rejections crash the process.
3. **`Promise.all` for independent concurrent work.** When multiple async operations are independent, run them concurrently with `Promise.all` or `Promise.allSettled`. Do not `await` them sequentially.
4. **`Promise.allSettled` when partial failure is acceptable.** Use when you need results from all operations regardless of individual failures (e.g., sending notifications to multiple channels).
5. **Bounded concurrency for bulk operations.** When processing hundreds of items, use a concurrency limiter (e.g., `p-limit`, batched loops) rather than `Promise.all` on the entire array. Unbounded concurrency exhausts connections, memory, or rate limits.
6. **Streams for large data.** Use Node.js streams (readable/writable/transform) for file processing, data pipelines, and large HTTP responses. Do not load entire files into memory.
7. **Backpressure handling.** When piping streams, respect backpressure signals. Use `pipeline()` from `stream/promises` rather than manual `.pipe()` to get automatic cleanup and error propagation.
8. **No fire-and-forget in request handlers.** Do not call an async function without awaiting it inside a tRPC procedure or Express handler — the response may complete before the operation finishes, and errors are lost. If you need post-response work, enqueue it as a background job (8FA-INTEGRATIONS-01) rather than detaching a promise.
9. **Timeouts for external calls.** Every HTTP request, Drizzle query against an external/long-running source, LLM call, or SDK call to an external service must have an explicit timeout. Do not rely on default (often infinite) timeouts. Outbound HTTP timeouts must be enforced via the shared HTTP client (8FA-INTEGRATIONS-01); LLM call timeouts via `LLMProvider` (8FA-LLM-01).
10. **Graceful shutdown.** The Express server and any long-running worker (agent runner, cron daemon, integration worker) must handle `SIGTERM`/`SIGINT` to stop accepting new work, drain in-flight requests/jobs, close DB and HTTP pool connections, and exit cleanly. Scripts have their own one-shot lifecycle and are exempt.
11. **`AbortController` for cancellation and timeouts.** Use `AbortController` / `AbortSignal` as the standard cancellation mechanism for fetch requests, stream operations, and SDK calls. Prefer `AbortSignal.timeout(ms)` over manual `setTimeout` + cleanup for request-scoped deadlines. Pass signals through the call chain rather than creating independent timers at each layer.

## Rule applicability by deployment context

| Rule | Express+tRPC server | Scripts | Agent/cron/integration worker |
|------|---------------------|---------|-------------------------------|
| 1–4 (async/await, rejections, Promise.all/allSettled) | Yes | Yes | Yes |
| 5 (bounded concurrency) | Yes | Yes | Yes |
| 6–7 (streams, backpressure) | Yes | Yes | Yes |
| 8 (no fire-and-forget) | Yes | N/A | Yes |
| 9 (timeouts) | Yes | Yes | Yes |
| 10 (graceful shutdown) | Yes | No | Yes |
| 11 (AbortController) | Yes | Yes | Yes |

## Design guardrails

1. **Single Responsibility (S):** Async orchestration (parallelism, retries, timeouts) should be separated from business logic. A service method should not mix "what to do" with "how to retry it."
2. **Open/Closed (O):** Retry and timeout policies should be configurable per-operation, not hard-coded.
3. **Dependency Inversion (D):** Accept HTTP/DB clients as dependencies so tests can provide deterministic implementations without real I/O.

## Verification

- No unhandled promise rejections (no `await` without try/catch at a boundary).
- Bulk operations use bounded concurrency, not unbounded `Promise.all`.
- Streams are used for files > 10MB instead of loading into memory.
- External calls have explicit timeouts (preferably via `AbortSignal.timeout()`).
- Long-running services handle SIGTERM gracefully.
- No fire-and-forget async calls inside tRPC procedures, Express handlers, or worker job loops.

## Companions

- **8FA-NODE-03** — error handling (async error boundaries).
- **8FA-NODE-05** — testing async code (deterministic patterns).
- **8FA-INTEGRATIONS-01** — outbound HTTP timeouts, retries, idempotency, background jobs.
- **8FA-LLM-01** — LLM call timeouts and cancellation.
- **8FA-DRIZZLE-01** — query timeouts and pool sizing.
