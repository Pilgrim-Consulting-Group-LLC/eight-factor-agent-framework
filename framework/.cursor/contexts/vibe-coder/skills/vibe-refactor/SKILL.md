# Skill: Vibe refactor

> Take a completed vibe session and make it production-clean: SOLID, architecture-aligned, fully tested, and standards-compliant.

## Activation

- "refactor vibe {slug}" / "refactor vibe {slug}.{HHMM}" / "clean up vibe {slug}"
- "Load vibe refactor" / "vibe refactor {path to vibe doc}"
- Implicit: the vibe doc's `How to trigger the refactor pass` block contains the exact phrase

---

## Non-negotiables

1. **Read the vibe doc first.** Every decision in this skill flows from what the vibe doc recorded. Don't infer intent from the code alone — trust the doc's "Rephrased intent" and "Known shortcuts / vibe debt" sections.
2. **Functional equivalence is the primary constraint.** The refactored code must behave identically to the vibe implementation from the outside (same API surface, same UI behaviour, same DB state transitions). If the refactor changes observable behaviour, that is a bug in the refactor, not a feature.
3. **Spawn subagents for SOLID audit and testing — don't do it inline.** The Architect subagent owns the SOLID + architecture verdict; the Engineer subagent applies refactoring changes; the QA verification is explicit. This skill orchestrates; it does not implement.
4. **Write the test plan before writing the refactored code.** Functional equivalence tests are the guard-rail; write them first so they can catch regressions during the refactor.
5. **Update the vibe doc at the end.** Append a `## Refactor pass` section so the doc remains the single source of truth for the feature's history.

---

## Phases

```
Phase A           Phase B                  Phase C                Phase D              Phase E
Read the    ──▶  Write the        ──▶  Architect       ──▶  Engineer       ──▶  Update vibe doc
vibe doc         functional-equiv         SOLID audit           applies             with refactor
                 test plan                + arch review         refactored           summary
                                                                 code; tests pass
```

---

### Phase A — Read the vibe doc

1. **Locate the vibe doc.** The user's phrase contains either a slug (`export-invoices-button`), a full filename (`export-invoices-button.1449.md`), or a full path. Glob under `docs/vibing/` to find it.

   ```
   docs/vibing/MMDD/{slug}*.md
   ```

   If multiple docs match the slug (multiple sessions), list them and ask the user which one to refactor — do not guess.

2. **Read the full vibe doc.** Extract:
   - **Rephrased intent** — what the feature is supposed to do
   - **Scope / Will touch** — the files that were changed
   - **Known shortcuts / vibe debt** — the explicit list of things to clean up
   - **Post-implementation summary / Files changed** — the actual changeset
   - **Status** — must be `✅ done` or `⚠️ partial` to proceed. A `❌ blocked` vibe doc cannot be refactored; surface the blocker to the user and stop.

3. **Read the changed files** listed in the vibe doc's Files changed table. Build a mental model of the current (vibe) implementation.

---

### Phase B — Write the functional-equivalence test plan

Before any code is refactored, document the observable behaviour of the vibe implementation that must survive the refactor.

Write the test plan as a subsection of the vibe doc (append it **before** starting Phase C — it becomes the spec for Phase D):

```markdown
## Refactor pass — test plan

**Written by:** Vibe Refactor skill (Phase B)
**Date:** {ISO-8601}

### Behaviour inventory

| # | Observable behaviour | How to verify (automated or manual) | Vitest test ID (if automated) |
|---|----------------------|--------------------------------------|-------------------------------|
| B-01 | {e.g. GET /api/invoices/export returns a CSV blob} | `pnpm test -- --grep "B-01"` | `B-01` |
| B-02 | {e.g. Only agency-owned invoices appear in the export} | `pnpm test -- --grep "B-02"` | `B-02` |
| B-03 | {e.g. Export button is disabled while loading} | Manual: load the Invoices page and click Export | — |

### Regression guard

Before the refactor starts, run:
```bash
pnpm test
```
Capture the passing test count as the baseline. After the refactor, the passing count must be ≥ baseline AND all B-NN tests must pass.
```

**Test authoring guidance:**

- Prefer Vitest unit or integration tests. Use Testcontainers for tests that require real DB state.
- Each automated `B-NN` test should be a small, focused `describe / it` block tagged with the `B-NN` label so `--grep` can target it.
- For UI behaviour (React), prefer Testing Library assertions over Playwright unless the behaviour requires a full browser.
- Manual-only behaviours (styling, loading states) go in the table with `—` in the Vitest column. They will be verified by the user after the refactor.

**Write the automated tests first** (as new test files or additions to existing ones), run them against the vibe implementation to confirm they pass as a baseline, then proceed to Phase C.

---

### Phase C — Architect SOLID + architecture audit

Spawn an Architect subagent to perform the SOLID + architecture review of the vibe implementation:

```text
description: SOLID + architecture audit for vibe refactor of {slug}
subagent_type: explore
readonly: true
prompt: |
  Perform a SOLID-principles and architecture audit of the vibe-coded implementation below.
  This is a READ-ONLY audit — do not suggest line-by-line edits; produce a verdict and a
  prioritised finding list only.

  Vibe doc: {vibe_doc_path}
  Files changed by the vibe session (read each one):
    {files_changed_list}

  8figure architecture contract (read these):
    - docs/framework/ARCHITECTURE-BOUNDARIES.md
    - .cursor/contexts/8fa-senior-architect/standards/8FA-ARCH-01-vertical-slice.md
    - .cursor/contexts/8fa-senior-architect/standards/8FA-ARCH-02-ports-and-adapters.md
    - .cursor/contexts/8fa-senior-architect/standards/8FA-SOLID-01-solid-principles.md

  Produce:
  1. Verdict: Clean / Minor issues / Needs refactor / Out of scope (can't fix in a refactor pass).
  2. Finding list (prioritised: P1 = blocks merge, P2 = should fix in refactor, P3 = nice-to-have):
     For each finding: file:line, principle violated, one-sentence description, suggested fix.
  3. Slice boundary assessment: does the vibe code cross any slice boundary illegally?
  4. Any 8FA-SEC-* concerns introduced (hardcoded secrets, missing tenant predicate,
     missing auth middleware, missing Zod validation) — these are P1 automatically.
```

**Interpret the verdict:**

| Verdict | Action |
|---------|--------|
| `Clean` | Skip Phase D engineer subagent for SOLID; go straight to running the test plan |
| `Minor issues` | Engineer subagent applies P1 + P2 fixes |
| `Needs refactor` | Engineer subagent applies P1 + P2 fixes; P3 items are logged as follow-up vibe debt |
| `Out of scope` | Surface to user: "The vibe implementation has architectural issues that cannot be fixed in a refactor pass (e.g. wrong DB table, wrong service boundary). This needs a new design." — Stop the refactor; update the vibe doc with the finding. |

---

### Phase D — Engineer applies the refactored code

For `Minor issues` or `Needs refactor` verdicts, spawn an Engineer subagent:

```text
description: Apply refactor for vibe session {slug}
subagent_type: generalPurpose
readonly: false
prompt: |
  Apply the refactoring changes listed below to clean up the vibe-coded implementation
  of "{slug}". This is a functional-equivalence refactor — the observable behaviour
  must not change.

  Vibe doc: {vibe_doc_path}
  Architect audit findings (apply P1 first, then P2, skip P3):
    {architect_findings_list}

  Functional-equivalence tests (MUST pass before and after):
    Test files: {test_file_paths}
    Run command: pnpm test -- --grep "B-0"
    Baseline passing count: {baseline_count}

  Standards to align with (read these shards before touching the relevant files):
    {shard_list — derived from the files touched: e.g. 8FA-TRPC-01 for tRPC procedures,
     8FA-DRIZZLE-01 for Drizzle queries, 8FA-FE-01 for React components, 8FA-SEC-01 always}

  Constraints:
  - Do NOT change any behaviour that a B-NN test covers.
  - Do NOT refactor files NOT listed in the vibe doc's "Will touch" scope unless a P1
    finding requires it (in that case, note the extra file in your deliverables).
  - Run pnpm lint && pnpm typecheck && pnpm test -- --grep "B-0" after every significant change.
    All must exit 0.

  Deliverables:
  1. List of files changed (path + one-line rationale).
  2. Which Architect findings were applied (P1, P2) and which were deferred as P3.
  3. pnpm lint + typecheck + test output (last 10–20 lines each). All must be green.
  4. Any NEW vibe debt introduced during the refactor (honest, like the vibe pass).
```

After the Engineer subagent reports done:

1. Run `pnpm test -- --grep "B-0"` yourself to independently confirm.
2. Check that `pnpm lint && pnpm typecheck` both exit 0.
3. If tests fail, spawn the Engineer subagent once more with the specific failure output. If a second pass still fails, stop and surface the failure to the user rather than iterating blindly.

---

### Phase E — Update the vibe doc

Append a `## Refactor pass` section to the original vibe doc:

```markdown
## Refactor pass

**Date:** {ISO-8601}
**Refactor skill:** `vibe-refactor`
**Architect audit verdict:** {Clean / Minor issues / Needs refactor}
**Overall refactor outcome:** ✅ complete / ⚠️ partial / ❌ blocked

### Standards applied

| Standard | Why | Files touched |
|----------|-----|---------------|
| 8FA-TRPC-01 | Added missing `.output` Zod schema | `src/server/modules/invoices/router.ts` |
| 8FA-DRIZZLE-01 | Moved inline query to `invoices.repo.ts` | `src/server/modules/invoices/invoices.repo.ts` |
| … | | |

### Architect findings resolved

| Finding ID | Priority | Description | Resolved? |
|-----------|----------|-------------|-----------|
| F-01 | P1 | Missing auth middleware | ✅ applied |
| F-02 | P2 | Inline Zod schema should be in shared/ | ✅ applied |
| F-03 | P3 | Extracted helper could be a shared util | ⏭ deferred |

### Remaining vibe debt (after refactor)

{Any P3 items or new items that were not addressed. "None." if clean.}

### Test results

| Test | Result |
|------|--------|
| B-01 | ✅ pass |
| B-02 | ✅ pass |
| B-03 | manual — verified by user |

### What changed from the vibe implementation

{1–3 sentences describing the structural changes (e.g. "Moved the query from the tRPC
handler into an invoices.repo.ts repository function. Added a Zod output schema for the
CSV payload. Extracted the CSV serialiser into a shared utility.").}
```

Finally, update the status badge at the top of the vibe doc:
- `✅ refactored` — all P1 + P2 findings applied, all B-NN tests pass
- `⚠️ refactored with debt` — some P3 items deferred; note the debt
- `❌ blocked` — Out-of-scope verdict or test failures not resolvable in two passes

---

## Scope of the refactor pass

The refactor pass **will** clean up:
- SOLID violations (SRP, OCP, LSP, ISP, DIP) flagged by the Architect
- Slice boundary violations (cross-slice imports → ports.ts or tRPC)
- Missing/inline Zod schemas → moved to `src/shared/`
- Inline queries → moved to `*.repo.ts`
- Missing auth middleware or tenant predicates (8FA-SEC-01, 8FA-SEC-02)
- `console.log` / `console.error` → `LoggerPort` (8FA-OBS-01)
- Direct `process.env` access → `AppContext` / typed env loader (8FA-ARCH-03)
- Test coverage for the feature's core behaviour

The refactor pass **will not** change:
- The feature's external API contract (routes, tRPC procedure names, DB column names)
- UI copy or visual design
- Unrelated code that happens to be in the same file
- Anything that would require a new DB migration (that's a new vibe session or WU)

---

## See also

- [`../vibe-code/SKILL.md`](../vibe-code/SKILL.md) — the vibe coding pass that creates the doc this skill reads
- [`../../CONTEXT.md`](../../CONTEXT.md) — the hard stops and repo map
- [`../../../8fa-senior-architect/standards/8FA-SOLID-01-solid-principles.md`](../../../8fa-senior-architect/standards/8FA-SOLID-01-solid-principles.md) — what the Architect subagent audits against
- [`../../../8fa-senior-qa/skills/autonomous-wu-verification/SKILL.md`](../../../8fa-senior-qa/skills/autonomous-wu-verification/SKILL.md) — if the refactored feature is significant enough to warrant full QA, hand off with this phrase after the refactor: `"QA verify {vibe-slug-as-WU-id}"`
