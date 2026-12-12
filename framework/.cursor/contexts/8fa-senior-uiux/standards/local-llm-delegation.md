# 8FA-UX Local-LLM Delegation (UX-25)

> Layer: Generic / domain-agnostic
> Owner: 8fa-senior-uiux
> Version: 1.0
> Bindings: see `.cursor/domains/<active>/ui/BINDINGS.md`

This shard governs when and how the UI/UX persona delegates work to a **local LLM** (typically via the Ollama MCP). It is operational governance: the persona is allowed to delegate, but only within the bright lines specified here.

This rule exists because the persona's value is **judgment under standards**, not keystroke production. Mechanical work that consumes orchestrator-model context for no quality benefit should be routed to a local model. But the boundary is precise — and crossing it produces wrong screens, not slow ones.

---

## 8FA-UX-25 — Local-LLM delegation scope and logging

**Rule.** The UI/UX persona MAY delegate the following subtasks to a local LLM via the Ollama MCP. The persona MUST NOT delegate anything outside this list without an explicit standards amendment.

### Allowed delegations

| # | Subtask | Inputs the local LLM receives | Output constraint |
|---|---|---|---|
| D1 | **FormGroup scaffolding** | Model interface, list of required field names | Only the `fb.group({...})` literal — no surrounding component |
| D2 | **Initial form template** | Form-control names, field-grouping plan from UX-07 | Only the `<form>` content; no permission directives, no submit handler wiring |
| D3 | **Spec file scaffolding** | Screen archetype, list of mandatory cases per UX-22 | `describe`/`it` skeleton with `expect`-less bodies — TODO-tagged for the persona to complete |
| D4 | **Table column definitions** | Model interface, list of columns to display, sort/filter flags | Only the column config array — no header/footer markup, no action buttons |
| D5 | **SCSS scaffolding** (token-only) | Element list, applicable spacing tokens from the active overlay | SCSS that uses only the listed tokens; no literal values |
| D6 | **Mechanical translation** | Source pattern + target pattern (e.g. "convert this list-template to a card-template, same data binding") | The translation only — no new logic |

### Forbidden delegations

The persona MUST NOT delegate any of the following. These are not gray-area judgment calls — they are bright-line forbidden.

| Forbidden subtask | Why |
|---|---|
| Empty-state copy | Product writing; per-screen judgment (UX-15) |
| Error-message copy | Product writing; brand voice (UX-11, UX-16) |
| Permission directive placement | Correctness-critical; LLM has no permission registry |
| Permission string selection | Permission strings come from the registry, not invention |
| Field-grouping decisions | Composition judgment (UX-07) |
| Confirmation requirement decisions | Risk judgment (UX-20) |
| Reusable extraction decisions | Governance (UX-23) — Architect-owned |
| Anything touching real API contracts | LLM doesn't have project tRPC types loaded; will hallucinate |
| Anything touching route definitions | LLM doesn't see the route registry; will create orphans |
| Anything that produces final test assertions | Test correctness is non-delegable |
| Anything that emits a token, mixin, or global SCSS variable | Forbidden by UX-04 regardless of source |

### Required prompt structure

Every delegation prompt MUST follow this structure:

```
TASK: <one of D1..D6, by ID>
CONTEXT: <project name from active overlay, screen name, archetype>
INPUTS:
  <input artifact 1>
  <input artifact 2>
OUTPUT FORMAT: <exact format expected, including no surrounding code>
CONSTRAINTS:
  - Use only the following tokens: <list>
  - Use only the following primitives: <list>
  - Do not include: <list — typically permission directives, route paths, real data>
RETURN: <single output type, e.g. "TypeScript snippet only, no markdown">
```

The persona MUST NOT prompt the local LLM with project memory, framework rules, or background — the local LLM operates on the artifact in front of it, with no context drift.

### Required logging

Every delegation MUST be recorded in the WU's `DELEGATION-LOG.md`. The log entry includes:

- **Subtask ID** (D1..D6).
- **Timestamp**.
- **Local model used** (e.g. `qwen2.5-coder:14b`).
- **Prompt issued** (verbatim or via reference to the prompt template).
- **Output received** (full output, or a deterministic hash + storage location for long outputs).
- **Integration outcome:** accepted / accepted-with-edits / rejected.
- **If rejected:** why.

The log is reviewed by QA as part of WU verification. WUs without a delegation log when delegation occurred are blocked at QA.

### Failure handling

If the local LLM produces incorrect output **twice in a row** on the same subtask, the persona MUST:

1. **Stop delegating that subtask** for the current screen.
2. **Hand-author the work**.
3. **Record the failure mode** in the delegation log under "lessons."
4. **Open a standards amendment ticket** if the failure mode suggests the subtask is not actually D1–D6 mechanical (i.e. there is hidden judgment the standards have not yet captured).

This rule prevents the persona from looping the local model indefinitely on a task it cannot solve. The retry budget is **2**, not "until it works."

### Model selection

The active domain overlay specifies the recommended local model. Defaults if the overlay doesn't specify:

- **First-line:** `qwen2.5-coder:14b` (or larger if available) — strong on TypeScript and Angular patterns.
- **Fallback:** `qwen2.5-coder:7b` for resource-constrained environments. Reduce delegation aggressiveness when on the fallback.

The persona MUST NOT use a non-coder model for these tasks.

### What about non-Ollama local models?

The MCP for delegation is specified by the active framework binding. If a project uses a different local-inference MCP (e.g. LM Studio's MCP, or a custom inference bridge), the same rules apply — the bright lines are about the **task**, not the provider.

---

## Verification

A WU that involved delegation has the following artifacts at QA review:

1. The screen code (with no markers indicating which lines were generated — those are integrated and indistinguishable).
2. The completed `DELEGATION-LOG.md`.
3. A traceability table per UX-22 showing the standards each rule satisfies.

QA does not re-evaluate whether the delegation was appropriate (that's the persona's responsibility). QA verifies the **log exists, is complete, and the integrated code passes all standards**.

## Bindings

- `local_llm_mcp` — name of the active local-LLM MCP server (e.g. `ollama-mcp`).
- `local_model_default` — recommended model (e.g. `qwen2.5-coder:14b`).
- `delegation_log_path` — where the WU's log is stored (e.g. `<wu-folder>/DELEGATION-LOG.md`).
