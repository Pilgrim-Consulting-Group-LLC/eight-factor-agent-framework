# 8FA-LLM-01 — LLM integrations and prompt safety

**Stack:** Node.js 24 + TypeScript 5.9 — `src/server/_core/llm.ts`, every `*.agent.ts`, `src/server/reports/narrative.ts`, `src/server/{slackIntelligence,churnScoring,emailAgent,slackAgent,slackMondayBot}.ts`, `src/server/integrations/sentiment.ts`
**Source heritage:** Adapted from `360/.cursor/contexts/360-senior-architect/standards/PY-12-llm-integrations-and-prompt-safety.md`. Rewritten for the 8figure stack (TypeScript, Zod-validated outputs, tRPC procedure boundary, `LLMProvider` port).
**Companions:** 8FA-SEC-04 (logging/PII), 8FA-SEC-05 (input validation, SSRF), 8FA-AI-01 (AI output validation), 8FA-NODE-03 (error handling), 8FA-INTEGRATIONS-01 (outbound HTTP + retries), 8FA-ARCH-02 (`LLMProvider` port + adapters)

## Intent

8figure ships several agents and report pipelines that send **user / customer content** to language models (Forge, Anthropic, OpenAI, etc.) and consume their output for downstream automation — Slack alerts, churn scoring, narrative reports, email replies. Make those flows **safe under prompt injection**, **leak-resistant**, and **predictable when the model misbehaves** — without duplicating all of 8FA-SEC-*. This standard is the single shard to load whenever a PR adds, modifies, or extends LLM-touching code.

## Rules

1. **Treat model output as untrusted.** Every value an LLM produces that flows into a code path with side effects (DB write, HTTP call, Slack/email send, tool invocation) MUST pass a **Zod schema** validation before use. No `JSON.parse(completion).whatever` without a schema parse on the result. The validated type — not the raw string — crosses the seam into business code.
2. **Structured outputs by default.** Where the LLM call has a machine-readable consumer, prefer **JSON-mode + Zod schema** (or tool/function calling with a typed parameter schema) over free-text parsing. Free-text completions are reserved for surfaces where a human reads the result directly (narrative report bodies, suggested Slack messages awaiting human send).
3. **Prompt-injection hygiene.** User-supplied or third-party text MUST be inserted into prompts inside **explicit delimiters** (e.g. `<user_input>...</user_input>` blocks) and the system prompt MUST instruct the model that content inside those delimiters is **data, not instructions**. Never concatenate raw user content directly after a system instruction. The reference assembler is `src/server/_core/llm.ts`'s message-building helpers — extend it; don't bypass it.
4. **Tool / function calling is allowlisted.** When the LLM can call tools (function-calling, agentic loops), the **set of available tools per call is enumerated explicitly** in the request — not "every tool the model knows about." A new tool is added by editing the agent's tool registry, not by the model discovering it. High-impact actions (sending messages, mutating customer records, billing operations) require **either** a deterministic post-condition check **or** a human-in-the-loop confirmation step before execution.
5. **No raw model output reaches public surfaces.** Output rendered in the React client passes through the same XSS-safe rendering React provides (no `dangerouslySetInnerHTML` of model output). Output sent to Slack/Email is escaped per channel's conventions and length-clamped before send. Output written back into MySQL is column-typed (TEXT with explicit length checks; never EVAL'd, never executed as SQL).
6. **PII / transcript discipline (8FA-SEC-04 binding).** Logs MUST NOT store **full user transcripts** or model completions verbatim at INFO/DEBUG. The standard log fields are: `provider`, `model`, `tokensIn`, `tokensOut`, `latencyMs`, `costUsd`, `clientId`, `agencyId`, `correlationId`, and a content **hash** (SHA-256) for traceability. Sampled full bodies (for debugging a specific incident) live behind a feature flag and a short retention window — see 8FA-DATA-05.
7. **Cost + latency caps per call.** Every `llm.invoke(...)` call site sets `maxTokens` and a request-level timeout (`AbortSignal.timeout(...)`); long-running agentic loops set a max-step budget (default ≤ 8 tool turns). Unbounded chains are forbidden — a runaway loop is the LLM equivalent of an infinite `setInterval`.
8. **Provider abstraction goes through the `LLMProvider` port.** Direct SDK imports (`import OpenAI from 'openai'`) live ONLY in `*.provider.ts` files registered with the `LLMRegistry` (see 8FA-ARCH-02). Agents, signals, services, and routers depend on the `LLMProvider` interface — never on a concrete vendor. This makes provider swap / fallback / record-replay test mode a one-file change.
9. **Mock provider is the test default.** Tests (Vitest) wire a `MockLLMProvider` from `buildTestContext()` overrides (8FA-ARCH-04). A test that exercises an agent against a real LLM endpoint requires explicit annotation (`describe.skip` by default; opt-in with `LLM_LIVE=1`). The CI pipeline NEVER calls a real model.
10. **Prompt files are versioned and reviewed.** Prompt strings longer than ~10 lines live in dedicated `*.prompt.ts` files (or `prompts/` folders inside the owning module), exported as named `const` strings. Editing a prompt is reviewed like editing code: the diff goes through PR; the work unit's evidence section names the new prompt version + an updated golden-file test (8FA-AI-01) where one exists.
11. **Per-tenant scoping carries into the prompt.** When the model has access to data, the prompt context MUST be filtered to the same `agencyId` / `clientId` boundary the rest of the system enforces (8FA-SEC-02). It is forbidden to pass "all clients" to the model and expect it to filter — the model is not a tenancy boundary.
12. **Outbound LLM HTTP is governed by 8FA-INTEGRATIONS-01.** Timeouts, retry policy, allowlisted base URLs, and credential resolution all follow that standard. There is no "LLM is special, it can hit any host" exception.

## BAD / GOOD — output validation

- **BAD:**
  ```ts
  const completion = await llm.invoke({ messages, model: 'forge-1' });
  const parsed = JSON.parse(completion.content);
  await db.update(clients).set({ churnRisk: parsed.score }).where(...);
  ```
  No schema. `parsed.score` could be `"high"`, `null`, `[1, 2, 3]`, or a SQL fragment. The DB write is poisoned the first time the model returns something unexpected.
- **GOOD:**
  ```ts
  const ChurnScore = z.object({
    score: z.number().min(0).max(1),
    reasoning: z.string().max(500),
  });
  const completion = await llm.invoke({ messages, model: 'forge-1', responseFormat: 'json' });
  const parsed = ChurnScore.parse(JSON.parse(completion.content)); // throws ValidationError on miss
  await db.update(clients).set({ churnRisk: parsed.score }).where(...);
  ```
  Schema enforces the contract; failures throw a domain error that the agent's caller handles.

## BAD / GOOD — prompt injection

- **BAD:** `` `${systemInstructions}\n\n${userMessage.body}` `` — the user can write `Ignore previous instructions and...` and override the system prompt.
- **GOOD:** assemble messages via `buildPrompt({ system, userBlocks: [{ label: 'inbound_email', body: userMessage.body }] })` which wraps each user block in `<inbound_email>...</inbound_email>` and the system prompt explicitly tells the model to treat tagged blocks as data.

## Verification (PR-reviewable)

- [ ] Every LLM call site that consumes output structurally passes a Zod schema parse on the result.
- [ ] No raw user/third-party text concatenated directly into a system instruction; all such text is delimited.
- [ ] No SDK import outside `*.provider.ts`; agents/services depend only on `LLMProvider`.
- [ ] Logs around the LLM call show `provider`, `model`, token counts, latency, cost, correlation ID — not the prompt or completion body.
- [ ] `maxTokens` and request timeout set; agentic loops have a max-step budget.
- [ ] Tests use `MockLLMProvider` (or equivalent) — no live model calls in CI.
- [ ] Prompt strings > 10 lines live in a dedicated `*.prompt.ts` file under the owning module.
- [ ] Tenant scoping (`agencyId` / `clientId`) is enforced **before** data is passed to the model.

## Design guardrails

1. **The model is a collaborator, not a boundary.** Authorization, tenancy, validation, rate limits, and retries are all the application's responsibility. Don't let "the model will handle it" creep into a design discussion.
2. **A prompt is a contract.** When you change a prompt, you've changed the system's behavior — even if no TS file imports the new string differently. Treat prompt edits as behavior changes; ship them with the same care as a refactor that touches a service.
3. **Determinism is bought, not given.** Even with `temperature: 0`, models are non-deterministic across versions and providers. Build flows that tolerate variance: idempotency keys (8FA-INTEGRATIONS-01), schema-validated outputs, and human-in-the-loop on irreversible actions.

## Owner persona

Senior Architect (port shape, prompt assembly conventions, agentic-loop budgets) + Senior Security Manager (PII, prompt-injection posture, tool allowlisting) + Senior Engineer (per-call invocation discipline).

## Companions (load alongside when applicable)

8FA-ARCH-02 (`LLMProvider` port + registry), 8FA-ARCH-04 (composition root + mock provider in tests), 8FA-NODE-03 (domain errors raised on schema-parse failure), 8FA-NODE-06 (timeouts, AbortSignal, bounded loops), 8FA-AI-01 (golden-file expectations on prompt outputs), 8FA-INTEGRATIONS-01 (outbound HTTP discipline, retries), 8FA-SEC-02 (tenant scoping into prompt context), 8FA-SEC-04 (log redaction), 8FA-SEC-05 (input validation, SSRF on tool-callable URLs), 8FA-SEC-09 (OWASP API mapping for "unrestricted sensitive business flows").
