# Skill: External LLM consultation (consult Claude)

> **Layer:** Agnostic (PM-owned wrapper); composes two **global personal skills**.
> **Purpose:** Deterministic interface for the PM (and any persona it orchestrates) to consult an external LLM — currently **Claude via the Anthropic Messages API** — for a focused second opinion on plans, architecture, work units, security or quality concerns.

This skill does **not** duplicate the bundle composer or the API caller. It tells the PM **when** to invoke them, **how** to scope the question, **how** to record the consultation in the Project Register, and **how** to verify the response before acting on it.

It composes two **global personal skills** (already installed under the user's home):

| Global skill | Path | Role |
|--------------|------|------|
| `create-portable-context` | `~/.cursor/skills/create-portable-context/SKILL.md` | Builds a focused, intentional bundle of files for an external LLM. |
| `ask-claude-with-context` | `~/.cursor/skills/ask-claude-with-context/SKILL.md` | Sends the bundle + a question to Claude (Anthropic Messages API) and saves the response. |

Underlying scripts:

- `~/.cursor/skills/create-portable-context/scripts/compose-context.sh`
- `~/.cursor/skills/ask-claude-with-context/scripts/ask-claude.sh`

Both expect `ANTHROPIC_API_KEY` exported in the user's shell (already wired in `~/.zshrc`). Bundle artifacts land in `~/Documents/portable-contexts/`. Responses land in `~/Documents/anthropic-responses/`. Neither path is inside the repo — these artifacts are intentionally kept out of source control.

---

## Activation

The PM invokes this skill when the user says any of:

- "consult Claude on this"
- "ask Claude about X"
- "get a second opinion on Y"
- "external review of Z"
- "create a portable context and ask Claude…"
- "I want a Claude review of the plan / WU / architecture"
- "use the Anthropic API to review …"

The PM **proactively suggests** consultation (without being asked) when:

1. A plan critique pass is needed and no other context is mid-flight (Claude can serve as one of the 2–3 required critiques in implementation-readiness audit).
2. The Architect's review surfaces a **contested** architectural choice and the PM wants an outside review before committing.
3. A WU has been attempted and stalled (e.g. two implementation rounds failed acceptance criteria) — a fresh perspective is cheaper than a third attempt.
4. End-of-sprint reflection ([`../sprint-reflection/SKILL.md`](../sprint-reflection/SKILL.md)) reveals a quality, security, or architectural concern the in-Cursor personas cannot resolve confidently.
5. The user has framed an open-ended "is this right?" question about a non-trivial code surface (multi-file, subtle logic, security, concurrency).

The PM does **NOT** invoke this skill when:

- The question is answerable by reading 1–3 files in the active context.
- The question is purely about Cursor / framework configuration (use the `cursor-guide` subagent or `.cursor/HOW-THE-FRAMEWORK-WORKS.md`).
- Sensitive or restricted data is in scope and the user has not approved third-party transmission.
- A cheaper signal (Grep, SemanticSearch, running the test suite, reading a single file) hasn't been tried yet.

---

## Non-negotiables (Hard Rules)

1. **Always confirm intent before sending to the API.** Show the user the planned bundle (file index + total size) and the planned question. Wait for approval unless the user explicitly said "just do it" or "yes-opus" / "send it".
2. **No silent dispatch of sensitive data.** If the bundle would include secrets, credentials, customer PII, unreleased financials, or anything covered by 8FA-SEC-04 (logging/PII) or 8FA-SEC-08 (secrets), the PM **stops** and asks the user to confirm or to redact. Default position is "do not send".
3. **One consultation, one register entry.** Every external consultation is logged in `project-register.json.external_consultations[]` with the bundle path, response path, model, question summary, and outcome. Mirrored to `project-register.md` under an "External Consultations" section.
4. **Verify before acting.** Claude's reply is a recommendation, not a commitment. The PM verifies cited snippets against the actual code before proposing changes or creating WUs from Claude's findings.
5. **Cost-awareness + frontier-when-warranted.** Default to **Sonnet 4.6** (`claude-sonnet-4-6`). Escalate to **Opus 4.7** (`claude-opus-4-7`, via the `--opus` flag) when the problem genuinely warrants frontier reasoning. Always note Opus usage and the rationale in the register entry.
6. **Bundles live outside the repo.** Bundles go to `~/Documents/portable-contexts/`. Responses go to `~/Documents/anthropic-responses/`. The register stores the **paths**; the artifacts themselves do not enter version control.
7. **Bundle is focused, not a folder dump.** Aim for 5–25 files. If the candidate set is >30 files, narrow the question first.
8. **Honour explicit model requests.** If the user says "use Opus 4.7" / "use the latest model" / "use the best model" / "use the most capable model", do so and log the rationale.
9. **Register bumps in lockstep.** Adding an `external_consultations[]` entry is a register write: bump `register_version` and `last_updated`; if the consultation changes `next_action`, roll up to the global aggregator too.

---

## Decision matrix — when to use, when to skip

| Situation | Use this skill? | Notes |
|-----------|:---:|------|
| Single-file question, answer obvious from a Read | No | Just answer in context. |
| "Is `agencyId` / `clientId` scoping complete in this Drizzle / tRPC path?" (multi-file, tenant-isolation, 8FA-SEC-02-relevant) | **Yes** | Multi-file + security-sensitive — Claude review is high-value. |
| "Is the new Drizzle / MySQL aggregate query plan acceptable?" (`EXPLAIN ANALYZE` review) | **Yes** | Subtle, performance-relevant; benefits from outside review. |
| "Does this LLM call site validate output, cap cost, and stay tenant-scoped?" (8FA-LLM-01) | **Yes** | LLM safety is high-impact; outside review catches missing Zod parse / token caps. |
| Plan critique step (implementation-readiness audit) | **Yes** | Consultation = 1 of 2–3 critiques. |
| WU stalled after 2 implementation attempts | **Yes** | Fresh perspective beats brute-force retry. |
| Architect proposes 2 contested approaches | **Yes** | Use Claude as tiebreaker; PM still owns the decision. |
| Sprint reflection finds a quality concern QA can't resolve | **Yes** | Pair Claude review with QA replan. |
| Routine WU implementation, in-flow | No | Engineer + QA in-context is sufficient. |
| Code contains secrets, customer PII, unreleased pricing, or other 8FA-SEC-04/08 surfaces | **Confirm first** | Get explicit user approval; redact if possible. |
| Cursor / framework config issue | No | Use the `cursor-guide` subagent or `.cursor/HOW-THE-FRAMEWORK-WORKS.md`. |
| User says "use the latest model" / "use Opus" | **Yes — with `--opus`** | Honour the request; log the rationale. |

### Model selection

| Model | API id | Context | When to use |
|-------|--------|---------|-------------|
| **Sonnet 4.6** (default) | `claude-sonnet-4-6` | ~200K | Bundle ≤ ~150 KB, focused single-concern question, plan critiques on small/medium plans, routine second opinions. |
| **Opus 4.7** | `claude-opus-4-7` (via `--opus`) | **1M** | (a) bundle is **large** (> ~200 KB / dozens of files / want the 1M-token window); (b) reasoning is **deep** (subtle concurrency, distributed-systems correctness, multi-layer security, contested architecture across BE/FE/data); (c) **high blast radius** (production data correctness, billing/Stripe, auth/authz redesign, tenant-isolation review) and a wrong second-opinion costs more than the model premium; (d) the user explicitly requests Opus / "the latest model" / "the best model". |
| Haiku 4.5 | `claude-haiku-4-5` | ~200K | Trivial extraction or yes/no classification only — rare for this skill. |

**Rule of thumb:** if you'd ask a staff/principal engineer to spend half a day reviewing this, use Opus 4.7. If you'd ask a strong senior engineer to spend an hour, Sonnet 4.6 is correct.

When the user says **"use the latest model"**, **"use Opus 4.7"**, **"use the best model"**, or **"use the most capable model"**, the PM:

1. Acknowledges and uses `--opus` on the `ask-claude.sh` invocation.
2. Records `"model": "claude-opus-4-7"` and `"model_rationale": "<why>"` in the register entry.
3. Notes the larger token budget Opus enables (1M context window, 32k default `max_tokens` via `--opus`).

---

## Inputs

- The active conversation context (Grep, Glob, SemanticSearch, recent edits) used to identify the candidate file set.
- The per-project register (`docs/features/{slug}/project-register.{md,json}`) — read to understand current state and `next_action`.
- The user's stated question or the proactive trigger that fired.
- `ANTHROPIC_API_KEY` exported in the shell. If missing, **stop** and tell the user to add it to `~/.zshrc` and reload (`source ~/.zshrc`) before retrying.

## Outputs

| # | Artifact | Path |
|---|----------|------|
| O1 | Portable context bundle | `~/Documents/portable-contexts/{slug}-{UTC-timestamp}.md` |
| O2 | Anthropic response (markdown) | `~/Documents/anthropic-responses/{bundle}.response.{UTC-timestamp}.md` |
| O3 | Anthropic raw JSON (audit) | `~/Documents/anthropic-responses/{bundle}.response.{UTC-timestamp}.raw.json` |
| O4 | Register entry | `external_consultations[]` in `docs/features/{slug}/project-register.json` |
| O5 | Register MD mirror row | "External Consultations" section in `docs/features/{slug}/project-register.md` |
| O6 (optional) | New `decisions[]` entry | If consultation produced a decision, in the register, with `source_consultation: "EC-NNN"`. |
| O7 (optional) | New WU(s) for next sprint | Routed via [`../rolling-wave-decomposition/SKILL.md`](../rolling-wave-decomposition/SKILL.md). |
| O8 (optional) | Updated `next_action` | If consultation outcome unblocks or redirects work; rolled up to the global aggregator. |

---

## Steps

### Step 1 — Frame the question

Before composing anything, the PM writes (in chat) a one-sentence draft of:

- **The question** Claude must answer.
- **What "good" looks like** (e.g. "list each tenant-isolation gap with `file:line` and a one-paragraph fix").
- **What's out of scope** (so Claude doesn't wander).

If the user has not given enough to write that one sentence, ask **one** clarifying question (do **not** open a full clarification batch — that is reserved for milestone gates per [`../scope-clarification/SKILL.md`](../scope-clarification/SKILL.md)).

### Step 2 — Select the file set

Use the active context (Grep, Glob, SemanticSearch, recent edits) to identify the **minimum sufficient** file set. Aim for 5–25 files.

For 8figure, typical bundles look like:

| Question type | Likely include |
|---------------|----------------|
| Server (Express + tRPC + Drizzle) review | The router, the service(s) it delegates to, the repo(s) it calls, the Drizzle schema for affected tables, the relevant Vitest tests, the migration if schema-relevant, and any 8FA-NODE-*/8FA-ARCH-*/8FA-TRPC-*/8FA-DRIZZLE-* shards cited. |
| Client (React 19 + TanStack Query + Wouter) review | The component, its hooks, the tRPC `react-query` client wiring, the Vitest test, and the route entry if relevant. |
| Tenant-isolation / `agencyId` / `clientId` review | Every Drizzle query touching the affected tables; the tRPC base procedure / middleware that scopes the request; the relevant 8FA-SEC-02 / 8FA-DRIZZLE-01 shards. |
| LLM call-site review | The `LLMProvider` port and its adapter(s); the call site; the prompt template; the Zod output schema; the relevant 8FA-LLM-01 shard. |
| Outbound integration / webhook review | The shared HTTP client; the integration adapter; the webhook handler (if applicable); the idempotency / retry helpers; the relevant 8FA-INTEGRATIONS-01 shard. |
| Drizzle / MySQL data-path review | The Drizzle schema, the repo / query file(s), the migration, the EXPLAIN evidence, the QS-* regression target if one exists; the 8FA-DATA-02 / 8FA-DATA-04 shards. |

Present the candidate file list to the user as:

```
Planned bundle for Claude consultation:
  - src/server/saved-layouts/router.ts                       (target — tRPC procedures)
  - src/server/saved-layouts/services/saved-layouts.service.ts (target)
  - src/server/saved-layouts/repos/saved-layouts.repo.ts     (target — Drizzle queries)
  - src/server/db/schema/savedLayouts.ts                     (Drizzle schema)
  - src/server/_core/trpc/baseProcedures.ts                  (tenant scoping middleware)
  - src/server/saved-layouts/router.test.ts                  (tests)
  - docs/features/saved-layouts/security-plan.md             (threat model)
  Total: 7 files, ~42 KB
Question: "Identify any tenant-isolation gaps in src/server/saved-layouts per 8FA-SEC-02 + 8FA-DRIZZLE-01. Cite file:line for each finding and propose a minimal fix."
Recommended model: claude-sonnet-4-6 (bundle small, single concern)
                  | OR claude-opus-4-7 (--opus) if you want frontier reasoning
Send to Claude? (yes / yes-opus / no / edit list / edit question / change model)
```

### Step 3 — Compose the bundle

Invoke the `create-portable-context` global skill via its script. Use a slug rooted in the project, the WU/sprint, or the focus topic.

```bash
SLUG="<project-slug>-<focus-area>"
TS="$(date -u +%Y%m%dT%H%M%SZ)"
BUNDLE="$HOME/Documents/portable-contexts/${SLUG}-${TS}.md"

bash ~/.cursor/skills/create-portable-context/scripts/compose-context.sh \
  --output  "$BUNDLE" \
  --title   "<short focus area title>" \
  --purpose "<one-line question>" \
  --repo-root "$(git rev-parse --show-toplevel)" \
  <file1> <file2> <file3> ...
```

Verify the bundle was written and report its byte size to the user. If it exceeds ~250 KB and the user has not opted into Opus, suggest tightening scope.

### Step 4 — Send to Claude

Invoke the `ask-claude-with-context` global skill via its script.

```bash
QUESTION_FILE="$(mktemp).md"
cat > "$QUESTION_FILE" <<'EOF'
<the question from Step 1, in full>
EOF

bash ~/.cursor/skills/ask-claude-with-context/scripts/ask-claude.sh \
  --context       "$BUNDLE" \
  --question-file "$QUESTION_FILE" \
  [--opus]                        # use claude-opus-4-7 + 32k max_tokens
                                  # for large bundles, deep reasoning,
                                  # or when the user asked for Opus / latest / best
  [--model claude-opus-4-7]       # explicit equivalent
  [--max-tokens 16384]
```

The script saves:

- The formatted reply to `~/Documents/anthropic-responses/{bundle}.response.{UTC-timestamp}.md`.
- The raw JSON next to it for audit.
- And prints the reply to stdout (unless `--quiet`).

If the script exits non-zero:

| Symptom | Recovery |
|---------|----------|
| `ANTHROPIC_API_KEY is not set` | Tell user to add to `~/.zshrc` and reload (`source ~/.zshrc`); do not retry until done. |
| HTTP 401 | API key invalid/expired — escalate to user to rotate. |
| HTTP 400 with `model not found` | Set `ANTHROPIC_MODEL` env var or pass `--model` with a current model name. |
| HTTP 429 | Rate-limited — wait & retry, or shrink the bundle. |
| `stop_reason: max_tokens` | Reply was truncated — re-run with higher `--max-tokens`. |
| Reply asks for missing files | Extend bundle via Step 3 with the requested files; re-invoke. |

### Step 5 — Read, verify, summarize

The PM:

1. **Reads the response file** (the source of truth, not the chat scrollback echo).
2. **Verifies cited claims** by reading the referenced `file:line` in the repo. Mark each finding `verified` / `rejected` / `unverifiable`.
3. **Summarizes** for the user in 5–10 lines:
   - What Claude found.
   - Which findings hold up under verification.
   - Any findings that don't (and why).
   - Any files Claude said were missing from the bundle.
4. **Proposes next steps** — typically one of:
   - Open a new WU for the next sprint (route to [`../rolling-wave-decomposition/SKILL.md`](../rolling-wave-decomposition/SKILL.md)).
   - Amend a foundational artifact and log a `decisions[]` and/or `amendments[]` entry (route to [`../sprint-reflection/SKILL.md`](../sprint-reflection/SKILL.md) or do directly if mid-sprint emergency).
   - Extend the bundle with the missing files Claude requested and re-ask (loop back to Step 3).
   - Accept Claude's "no concerns" verdict and close the consultation.

### Step 6 — Log the consultation in the Project Register

Append an `external_consultations[]` entry to `project-register.json`:

```jsonc
{
  "id": "EC-001",
  "timestamp": "2026-04-21T19:42:11Z",
  "trigger": "user_requested",
  // one of: user_requested | pm_proactive | plan_critique | stalled_wu | sprint_reflection | architect_tiebreaker | security_review
  "model": "claude-sonnet-4-6",
  // or "claude-opus-4-7" / "claude-haiku-4-5"
  "model_rationale": "Sonnet sufficient for focused 5-file question",
  // for Opus: "Opus 4.7 chosen: large bundle (38 files / 280KB) + tenant-isolation reasoning across BE+SEC"
  "bundle_path": "~/Documents/portable-contexts/saved-layouts-tenant-isolation-20260421T194002Z.md",
  "response_path": "~/Documents/anthropic-responses/saved-layouts-tenant-isolation-20260421T194002Z.response.20260421T194211Z.md",
  "raw_json_path": "~/Documents/anthropic-responses/saved-layouts-tenant-isolation-20260421T194002Z.response.20260421T194211Z.raw.json",
  "question_summary": "Identify tenant-isolation gaps in SavedLayoutsController per 8FA-SEC",
  "outcome": "verified_findings",
  // one of: verified_findings | rejected_findings | no_concerns | needs_more_context | partial
  "linked_artifacts": ["units-of-work/BE-07-saved-layouts-tenant-fix.md", "decisions[D-014]"],
  "files_in_bundle": 5,
  "tokens": { "input": 18432, "output": 1247 },
  "sensitive_data_review": "passed: no PII / secrets / credentials in bundle"
}
```

Mirror a one-line summary in `project-register.md` under a section named **External Consultations**:

```markdown
## External Consultations

| ID | Date | Trigger | Model | Outcome | Linked artifacts |
|----|------|---------|-------|---------|------------------|
| EC-001 | 2026-04-21 | user_requested | sonnet-4-6 | verified_findings | BE-07, D-014 |
```

If the consultation produced a decision (e.g. accepting an architectural recommendation), also append a `decisions[]` entry that references the consultation's ID:

```jsonc
{
  "id": "D-014",
  "date": "2026-04-21",
  "summary": "Adopt query-builder rewrite proposed by Claude EC-001",
  "source_consultation": "EC-001",
  "affected_artifacts": ["project-plan.md", "units-of-work/BE-07-*.md"],
  "recorded_by": "PM"
}
```

Bump `register_version` and `last_updated`. If `next_action` changed, roll up to `.cursor/registers/projects.{md,json}` per [`../project-register/SKILL.md`](../project-register/SKILL.md).

### Step 7 — Confirm

Tell the user:

- Bundle written at `{bundle_path}` ({N} files, {KB}).
- Response saved at `{response_path}`; tokens in/out: {x}/{y}; stop reason: {z}.
- Verified findings: {count}; rejected: {count}; gaps Claude flagged: {count}.
- Register entry `EC-NNN` filed; `register_version` bumped to {N+1}.
- Next action: {derived from outcome — e.g. "Plan WU BE-07 in next sprint" or "No action needed; consultation closed."}.

---

## Acceptance criteria

- [ ] User saw and approved the bundle file list and the question before the API call (unless explicit "just do it" / "yes-opus" was given).
- [ ] Bundle was composed via `compose-context.sh` (NOT a blanket folder dump).
- [ ] No 8FA-SEC-04 / 8FA-SEC-08 sensitive content in the bundle without explicit user approval.
- [ ] Response file exists and was read by the PM.
- [ ] PM summarized findings with explicit verification status (verified / rejected / unverifiable) for each.
- [ ] An `external_consultations[]` entry exists in `project-register.json` and is mirrored in `project-register.md`.
- [ ] If Claude's recommendations are accepted, the resulting WUs / decisions reference the consultation ID via `source_consultation`.
- [ ] `register_version` bumped; global aggregator rolled up if `next_action` changed.

---

## Anti-patterns

- ❌ Sending the entire repo "just in case" — the bundle must be focused.
- ❌ Asking an open-ended "what do you think?" — narrow the question first.
- ❌ Treating Claude's reply as authoritative without verification.
- ❌ Dispatching consultations silently without the user seeing the planned bundle and question.
- ❌ Skipping the register entry — without it, the consultation cannot be cited later (and a future audit cannot reconstruct why a decision was made).
- ❌ Using Opus 4.7 for routine reviews — pay Opus prices only for Opus-grade problems.
- ❌ Defaulting to Sonnet when the user explicitly asked for "the latest model" or "Opus 4.7" — honour the request and log the rationale.
- ❌ Repeating the same consultation because the response wasn't read carefully.
- ❌ Putting bundle artifacts inside the repo — they belong in `~/Documents/portable-contexts/` (out of source control).
- ❌ Sending PII, secrets, customer credentials, or unreleased financials without explicit user approval per 8FA-SEC-04 / 8FA-SEC-08.

---

## Cross-references

- Global skill: `~/.cursor/skills/create-portable-context/SKILL.md`
- Global skill: `~/.cursor/skills/ask-claude-with-context/SKILL.md`
- [`../project-register/SKILL.md`](../project-register/SKILL.md) — owns the `external_consultations[]` array.
- [`../scope-clarification/SKILL.md`](../scope-clarification/SKILL.md) — different mechanism (project-internal Q&A); not a substitute for external consultation.
- [`../implementation-readiness-audit/SKILL.md`](../implementation-readiness-audit/SKILL.md) — may trigger a consultation as one of its critique inputs.
- [`../sprint-reflection/SKILL.md`](../sprint-reflection/SKILL.md) — may trigger a consultation when a foundational artifact concern can't be resolved in-Cursor.
- [`../rolling-wave-decomposition/SKILL.md`](../rolling-wave-decomposition/SKILL.md) — receives WUs that come out of consultation findings.
- 8FA-SEC-04 (logging / PII) and 8FA-SEC-08 (secrets / config) — must be respected when assembling bundles.

---

## 8figure-specific guidance

- For server questions, **always include the relevant 8FA-NODE-* / 8FA-ARCH-* / 8FA-TRPC-* / 8FA-DRIZZLE-* / 8FA-LLM-01 / 8FA-INTEGRATIONS-01 shard text** in the bundle (paste the shard markdown), so Claude can reason in our standards' terms rather than guessing.
- For tenant-isolation questions, include the auth filter / middleware **and** at least one negative-test fixture so Claude can see what "wrong" already looks like.
- For Drizzle / MySQL data-path review, include the Drizzle schema file(s), the migration, the repo / query file, the EXPLAIN evidence for the candidate plan, and the QS-* regression target if one exists.
- For React client questions involving data fetching, include the component, the hooks it imports, the tRPC `react-query` wiring, and the relevant `vite.config.ts` excerpt where it matters.
- When the bundle would touch tenant scoping (`agencyId` / `clientId`), billing/Stripe, Meta / Google ads OAuth or ad-account access, LLM prompts that may carry per-tenant context, or any webhook handler, default to **getting explicit user approval first** even if no PII is literally embedded — the surface area is sensitive enough to warrant the extra checkpoint.
