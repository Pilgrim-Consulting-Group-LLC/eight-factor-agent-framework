# Skill: Unit handoff

Prepare the next unit of work for implementation — either by describing it to a human engineer or by generating a ready-to-use implementation prompt.

## Activation

- "give me a prompt to do the next unit of work"
- "describe the next unit of work to me"
- "what's the next unit?"
- "prepare the next unit for implementation"
- "hand off the next unit"

## Non-negotiables (Hard Rules)

1. **Use the canonical handoff protocol.** Mode-B prompts MUST conform to [`../../handoff-protocols/ENGINEER-UNIT-PROMPT.md`](../../handoff-protocols/ENGINEER-UNIT-PROMPT.md). Free-form Engineer prompts are not allowed.
2. **§13 of the WU is the ground truth.** The handoff prompt cites §13 (entry points, files-to-create, files-to-modify, files-NOT-to-touch, commands, decision rules, standards). If §13 is empty or partial, **stop**: route back to `rolling-wave-decomposition` to fill it before handoff.
3. **Dependencies must be `Complete`.** Never hand off a unit whose dependencies are not all `Complete` in the register. If a parallel-eligible unit is selected, all its declared deps must still be met.
4. **Standards are explicit.** The handoff names every 8FA-* shard the Engineer must cite in the PR (per WU §13.7). "Apply best practices" is not a standard.
5. **Update the register.** Handoff is a register event: WU `status: in_progress`, `assignee: Engineer`, `next_action` advances to "Implement {WU} per ENGINEER-UNIT-PROMPT". Bump `register_version`.
6. **No parallel hand-off without explicit confirmation.** If multiple WUs are eligible, present options and require user choice before handing off more than one at a time.
7. **Prompt verification pass — inline rule text, not just IDs.** Per Claude's April 2026 framework critique, "implementation prompts that embed only a compressed gloss of applicable standards lose critical nuances." Mode B prompts MUST include, for each cited 8FA-* shard, the **verbatim text** of the **top 1–3 rules** that this unit will trigger (not just the ID, not just a one-line summary). The PM extracts these from the shard at handoff time. If a shard's rule list is too long to inline meaningfully, cite the shard's section / rule numbers (e.g. "8FA-DRIZZLE-01 §R3, §R4, §R7") and quote those rules' bodies verbatim. The Engineer should be able to satisfy the rules from the prompt alone, without re-loading every shard.
8. **Engineer comprehension confirmation is requested.** The Mode B prompt's tail asks the Engineer to confirm: (a) they have read §13 of the WU, (b) they have read the inlined rules from rule #7, (c) they will run the WU `verifier_command` (the [`completion-report` skill](../../../8fa-senior-engineer/skills/completion-report/SKILL.md) rule #2 / §V row V0) plus the rule #3 stack-mandatory gates before declaring complete. The Engineer's first reply confirms or raises a clarification batch.
9. **Architecture constraints are inlined verbatim** (mechanical-enforcement, deep-research-2 / M5). The Mode B prompt MUST include a dedicated `### Architecture constraints` block that quotes — verbatim — the WU's front-matter `forbidden_dependencies[]`, `architecture_exemplars[]`, `must_not_touch_paths[]`, `fitness_tests_required[]`, `extension_surface`, and `core_contract_touched` values. Citing only the WU file path is insufficient: the Engineer must be able to satisfy these constraints from the prompt alone. If `core_contract_touched: true`, the prompt MUST also pre-route the WU to security review in the handoff section so the Engineer plans for the extra gate from day 1. Empty rows must read `(none)` rather than be omitted, so the Engineer can verify the PM didn't forget to fill them.
10. **Surface the activation phrase on every handoff** (mirrors [`project-register` Hard Rule #9](../project-register/SKILL.md#non-negotiables-hard-rules)). Every Mode A summary and every Mode B prompt MUST be preceded by a one-line "**To proceed, paste:** `{activation_phrase}`" so the user can hand off without knowing the framework's persona names. The phrase is read from the per-project register's `next_action.activation_phrase` (which the PM populates when it sets `next_action.owner = Engineer` in Step 5 of this skill). For Mode B specifically, the activation phrase MUST embed the WU id verbatim (e.g. `Load engineer and implement BE-07`) so the engineer persona self-routes on activation. After the handoff, also update the register's `next_action.activation_phrase` to the next persona in the chain (typically `Load qa and verify {WU-id}` once the engineer signals complete).

## Inputs

- The project's `units-of-work/README.md` — dependency graph, index, sequencing
- All `{PREFIX}-NN-*.md` unit files (to check status and dependencies)
- `project-plan.md` (for milestone context)

## Outputs

Two modes depending on what the user asks for:

### Mode A — "Describe the next unit of work to me"

A human-friendly summary of the next unit that should be implemented. Designed for a stand-up, handoff meeting, or async status update.

### Mode B — "Give me a prompt to do the next unit of work"

A self-contained implementation prompt that an Engineer persona (human or AI) can pick up and execute without needing to read the full project package.

---

## Steps

### 1. Determine the next unit

Read the `units-of-work/README.md` index and each unit file's metadata. Identify the next unit by:

1. **Status** — skip any unit marked `Complete`
2. **Dependencies** — skip any unit whose dependencies are not yet `Complete`
3. **Sequencing** — among eligible units, prefer the one that appears earliest in the dependency graph
4. **Parallel options** — if multiple units are eligible (no dependency conflicts), list all of them and let the user choose

If no units are eligible (all blocked or all complete), say so and explain what's blocking.

### 2. Mode A — Describe

Present a concise summary. The first line MUST be the activation phrase from `next_action.activation_phrase` so the user can act without scrolling (Hard Rule #10):

```markdown
**To proceed, paste:** `Load engineer and implement {PREFIX}-{NN}`

## Next unit: {PREFIX}-{NN} — {Title}

**Status:** {status}
**Estimated effort:** {size}
**Depends on:** {dependency list — all met}
**Milestone:** {parent milestone from project-plan.md}

### What it does

{Paraphrase the "At a glance" section in 3–5 sentences. Use plain language.
Emphasize what will be different when this unit is done.}

### Why it's next

{Explain why this unit is sequenced here — is it on the critical path?
Does it unblock other units? Is it the highest-risk item to tackle early?}

### Key risks

{Pull from the unit's entry criteria, rollback section, or the project risk register.
Name 1–3 specific things that could go wrong or need attention.}

### What's needed before starting

{List the entry criteria. Flag any that aren't yet confirmed.}
```

If multiple units are eligible in parallel, present each one briefly and ask the user which to start.

### 3. Mode B — Generate implementation prompt

Produce a **self-contained prompt** that includes everything an Engineer needs to implement the unit. The prompt should be copy-pasteable into a new conversation with the Engineer persona. The first line above the prompt is the activation phrase the user pastes into a fresh chat (Hard Rule #10); the prompt block itself is what they paste *after* the persona is loaded.

```markdown
**To proceed, paste this in a fresh chat:** `Load engineer and implement {PREFIX}-{NN}`

Then paste the prompt below as the first message after the engineer activates.

---

## Implementation prompt: {PREFIX}-{NN} — {Title}

### Context

You are implementing unit **{PREFIX}-{NN}** for the **{project name}** project.

**Project background:** `{path to project-background.md}`
**Unit of work:** `{path to unit file}`

### What to build

{Copy the "Summary" and "Description of work to be performed" sections from the unit file.}

### Scope boundaries

**In scope:**
{List the files/paths/areas from the unit}

**Out of scope:**
{List anything explicitly excluded}

### Standards to load

Load these 8FA-* shards from the standards registry before implementing:

{List the standards from the coding standards matrix, one per line with the shard file path}

### Inlined rule excerpts (mandatory — Hard Rule #7)

Below is the verbatim text of the **top 1–3 rules** from each shard above that this unit will most directly trigger. Read these before starting; the shard files contain more rules but these are the load-bearing ones for this WU.

> Per the prompt-verification pass: the PM is responsible for extracting these on handoff. If a row is empty, **stop** and route back to the PM to populate it before starting work.

| 8FA-* shard | Rule # | Verbatim text |
|------------|--------|---------------|
| `8FA-XX-NN` | R1 | "<paste rule body here>" |
| `8FA-XX-NN` | R7 | "<paste rule body here>" |
| `8FA-YY-NN` | R3 | "<paste rule body here>" |

### Architecture constraints (mandatory — Hard Rule #9)

> Verbatim copy of the WU front matter `forbidden_dependencies[]`, `architecture_exemplars[]`, `must_not_touch_paths[]`, `fitness_tests_required[]`, `extension_surface`, `core_contract_touched`. The PM extracts these on handoff. Empty rows must read `(none)` — never omit a row.

| Constraint | Value (verbatim from WU front matter) |
|------------|----------------------------------------|
| **Forbidden dependencies** | <one row per `forbidden_dependencies[]` entry; `(none)` if empty> |
| **Architecture exemplars (copy this pattern)** | <one row per `architecture_exemplars[]` entry; `(none)` if empty> |
| **Must-not-touch paths** | <one row per `must_not_touch_paths[]` entry; `(none)` if empty> |
| **Fitness tests (Semgrep) required to pass** | <one row per `fitness_tests_required[]` entry; `(none)` if empty> |
| **Extension surface added?** | true / false (from `extension_surface`) |
| **Core contract touched?** | true / false (from `core_contract_touched`) — **if true, security review is required regardless of 8FA-SEC standards present** |

### Acceptance criteria

{Copy the exit criteria from the unit — each must have a stable AC-NN matching the WU front matter `acceptance_ids[]`. The Engineer's completion report will cite these AC IDs in §V evidence rows AND in the trailing `evidence_artifacts` YAML block.}

### How to verify

{Copy the "How to test the work" table from the unit}

### Entry criteria (confirm before starting)

{Copy entry criteria — flag any that may need verification}

### Rollback

{Copy the rollback section}

### References

{Copy the references section}

---

**Comprehension confirmation (reply with these before starting):**

1. I have read §13 of the WU file (entry points, files to create / modify, files NOT to touch, commands, decision rules) AND §13.4a Architecture constraints.
2. I have read the inlined rule excerpts above and will satisfy them while implementing.
3. I will respect the **Architecture constraints** block above — no edits to `must_not_touch_paths`, dependencies stay within `forbidden_dependencies` rules, and every Semgrep rule listed in `fitness_tests_required` will be green before I declare complete.
4. I will run the WU `verifier_command` (rule #2 / §V row V0) AND the stack-mandatory gates from `.cursor/contexts/8fa-senior-engineer/skills/completion-report/SKILL.md` rule #3 (`pnpm lint` + `pnpm typecheck` + Vitest server suites for server work; Vitest client suites + `pnpm build` for client work; `pnpm db:migrate:dry-run` + targeted Drizzle integration tests for schema/migration work; LLM call-site Vitest with mocked provider for `8FA-LLM-01` work; outbound integration / webhook fixture tests for `8FA-INTEGRATIONS-01` work; standards-check; `pnpm audit` when SEC-touched) and capture evidence in §V of the completion report before declaring complete.
5. I will fill the `evidence_artifacts` YAML block at the end of the completion report so every WU `acceptance_ids[]` value has at least one entry with `verdict: pass` (mechanical-enforcement, M1).
6. If any of those rules are missing context, ambiguous, or seem wrong, I will raise a clarification batch via the PM rather than guess.

**After implementation:** Write a completion report per `prompts/templates/completion-report.template.md` and run the verification commands from `contexts/8fa-delivery-workflows/REPO-COMMANDS.md`.
```

### 4. Confirm and hand off

After presenting either mode, ask:
- Mode A: "Want me to generate the implementation prompt for this unit?"
- Mode B: "Ready to hand this to the Engineer? Or should I adjust scope?"

---

## Multiple eligible units

When the dependency graph allows parallel work, present the options:

```markdown
## Eligible units (no blocking dependencies)

| Unit | Title | Effort | Why it's eligible |
|------|-------|--------|-------------------|
| {PREFIX}-03 | {title} | M | {PREFIX}-01 and {PREFIX}-02 are complete |
| {PREFIX}-04 | {title} | S | Only depends on {PREFIX}-01 (complete) |

Which unit should we prepare? Or should I prepare prompts for both (parallel work)?
```

## 8figure-specific guidance

- When generating implementation prompts, reference the correct stack:
  - Server units: "Load 8FA-NODE-*, 8FA-ARCH-*, 8FA-TRPC-*, 8FA-DRIZZLE-* shards; follow Express + tRPC + Drizzle patterns in `src/server/<module>/`"
  - Client units: "Load 8FA-FE-* shards; follow React 19 + Vite 7 + TanStack Query + Wouter + Radix + Tailwind v4 patterns in `src/client/`"
  - LLM units: also load 8FA-LLM-01 (prompt safety, `LLMProvider` port, Zod output validation, cost/latency caps)
  - Integration / webhook units: also load 8FA-INTEGRATIONS-01 (idempotency, retries, signature verification, shared HTTP client)
- Always include the repo commands reference so the engineer knows how to lint/typecheck/test (`pnpm lint`, `pnpm typecheck`, `pnpm test`)
- If the unit touches auth or tenant-scoped data (`agencyId` / `clientId`), add a reminder to load 8FA-SEC-* companions (especially 8FA-SEC-02)
