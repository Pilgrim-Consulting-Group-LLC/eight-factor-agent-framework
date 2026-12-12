# Skill: Vibe code

> Shoot from the hip. Ask what you need to know, write the vibe doc, implement, update the doc.

## Activation

- "I want to vibe code {task}"
- "vibe code {task}" / "let's vibe {task}" / "vibing: {task}"

---

## Non-negotiables

1. **Always write the vibe doc first** — before a single line of production code is written. The doc is the contract; without it the session is anonymous and un-refactorable.
2. **Ask ≤ 5 clarifying questions** — use `AskQuestion`. Only ask about things that would meaningfully change *what* you build or *where* you build it. Skip questions whose answers are obvious from the codebase.
3. **Respect the five hard stops** from [`CONTEXT.md`](../../CONTEXT.md). Everything else is fair game.
4. **Always update the vibe doc** with a post-implementation summary before declaring done. The summary is what enables the refactor pass later.
5. **`pnpm lint && pnpm typecheck` must pass** before you write the summary. If they don't, fix the errors first.

---

## Phases

```
Phase 1          Phase 2           Phase 3          Phase 4
Parse the  ──▶  Ask ≤5      ──▶  Write the  ──▶  Implement  ──▶  Phase 5
request         clarifying        vibe doc              Update vibe doc
                questions                               with summary
```

---

### Phase 1 — Parse the request

Extract from the user's message:

- **Task intent** — what they want to happen (the "what")
- **Likely touch points** — which layer(s) the change lives in (`src/server/`, `src/client/`, `drizzle/`, etc.)
- **Ambiguities** — anything that would change the implementation approach: data shape, auth scope, whether a new route vs. an existing one, UI or API only, etc.
- **Urgency / constraints** stated by the user ("just a quick hack", "needs to work by end of day", "keep it simple", etc.)

Derive the vibe doc filename from the task:

```
slug      = kebab-case short description of the task (≤5 words, no stopwords)
date      = today as MMDD  (e.g. 0424 for April 24)
time      = current local time as HHMM  (e.g. 1449)
doc_path  = docs/vibing/{date}/{slug}.{time}.md
```

Example: "I want to vibe code a quick export button for invoices" → `docs/vibing/0424/export-invoices-button.1449.md`

---

### Phase 2 — Ask ≤ 5 clarifying questions

Evaluate the ambiguities from Phase 1. Generate questions only for ambiguities that would meaningfully change *scope*, *location*, *data shape*, or *auth* requirements. Skip cosmetic questions.

Use `AskQuestion` with all questions in a single call (batch them). Maximum 5 questions total. Each question must be answerable in ≤ 2 selections or a short free-text reply.

**Question selection heuristic:**

| Ambiguity type | Worth asking? | Example question |
|----------------|---------------|-----------------|
| Which DB table / Drizzle model to touch | Yes — wrong table = wrong implementation | "Which entity does this relate to: Invoice, Client, or Agency?" |
| New API route vs. extend existing | Yes — changes server touch points | "Should this be a new tRPC procedure or added to an existing one?" |
| Who can see / trigger this | Yes — changes auth scope | "Is this available to all agency users, or only admin roles?" |
| Exact UI position / styling | Usually no — implement sensibly | Skip |
| Whether to add a loading state | No — always yes | Skip |
| Edge cases for data that doesn't exist yet | Yes if it changes the schema | "Should we handle the case where no invoices exist yet?" |

If zero meaningful questions exist (the request is self-contained), skip to Phase 3 immediately and note "No clarifying questions needed" in the vibe doc.

---

### Phase 3 — Write the vibe doc

Create `docs/vibing/{date}/{slug}.{time}.md` using the template below. Fill every section **before writing any code**.

```markdown
# Vibe session: {short task description}

**Date/time:** {YYYY-MM-DD HH:MM local}
**Vibe doc path:** `docs/vibing/{MMDD}/{slug}.{HHMM}.md`
**Status:** 🔨 in progress

---

## Original request

> {verbatim quote of what the user asked for}

## Clarifying questions and answers

| # | Question | Answer |
|---|----------|--------|
| 1 | {question} | {answer} |
…

*(If no questions were asked, write: "Request was self-contained — no questions needed.")*

## Rephrased intent

{2–4 sentences rephrasing the user's goal with the clarification context folded in.
Be specific: name the files/routes/components that will change, what new behaviour results,
and what explicitly will NOT be changed in this session.}

## Scope

### Will touch
- {file or area 1} — {what changes}
- {file or area 2} — {what changes}

### Will NOT touch (out of scope for this vibe session)
- {anything the user might expect but that is explicitly out of scope}

## Guardrail notes

{Any of the five hard stops that are relevant to this task, restated concisely.
For example: "New tRPC procedure — auth middleware must be on the router, not inside the handler."
or "New env var needed — must go through the typed env loader."
Skip this section entirely if none of the five hard stops apply.}

## Implementation plan

{Numbered list of the concrete steps the vibe coder will take.
1–7 steps is the right range. Each step should be ≤ 1 line.}

1. {step}
2. {step}
…

---

## Post-implementation summary

> **Status:** ✅ done / ❌ blocked  *(filled in after coding)*

### What was built

{2–4 sentences describing what was actually implemented. Be honest about any divergence from
the plan above. If the implementation differed from the plan, say why.}

### Files changed

| File | Change type | Notes |
|------|-------------|-------|
| {path} | created / modified / deleted | {one-line rationale} |

### Known shortcuts / vibe debt

{Honest list of anything that works but is not clean. This is the input list for
the refactor pass. Be specific: "No unit tests", "Zod schema is inline instead of
in shared/", "Error handling is a console.log", etc.
If the implementation is already clean, write "None identified."} 

### How to verify it works

{1–3 manual steps the user can take right now to confirm the feature works.}

### How to trigger the refactor pass

```
refactor vibe {slug}.{HHMM}
```

*(Paste this into the chat when you're ready to clean this up properly.)*
```

---

### Phase 4 — Implement

Build the feature. Follow the implementation plan in the vibe doc. Respect the five hard stops. Keep the change focused — scope creep during a vibe session defeats the point.

After every meaningful file change, run:

```bash
pnpm lint && pnpm typecheck
```

If either fails, fix it before continuing. Do not defer lint/typecheck failures to the post-implementation summary.

**Style of implementation during vibing:**

- Write the simplest thing that works. Inline what would normally be abstracted — the refactor pass will extract it.
- Prefer modifying an existing file over creating a new one if the change fits naturally.
- Skip writing tests during the vibe pass. Add a `## Known shortcuts / vibe debt` note for "No tests written" instead.
- If you hit a blocker (e.g. the DB schema needs a migration, or the auth setup is more complex than expected), note it in the vibe doc's `Known shortcuts` section and implement a stub/TODO rather than derailing the session.

---

### Phase 5 — Update the vibe doc with the post-implementation summary

Fill in the `## Post-implementation summary` section. Be honest. A vibe doc with an accurate "Known shortcuts / vibe debt" section is worth ten times more than one that says "None identified" when the code has three inline hacks.

Set the status badge at the top of the doc:
- `✅ done` — code works, lint/typecheck pass, vibe doc is complete
- `⚠️ partial` — feature works for the happy path but has known gaps noted in vibe debt
- `❌ blocked` — hit a blocker, implementation is incomplete; describe the blocker

---

## Vibe doc conventions

| Convention | Detail |
|------------|--------|
| Path | `docs/vibing/MMDD/slug.HHMM.md` (one doc per session) |
| Multiple sessions on the same task | New doc with a new timestamp — don't overwrite the old one |
| Referencing from the refactor pass | The refactor skill reads the vibe doc by slug or full path |
| Archival | Vibe docs are permanent. They become the "why we did this" record for the eventual clean implementation. |

---

## See also

- [`../vibe-refactor/SKILL.md`](../vibe-refactor/SKILL.md) — the refactor pass that takes a completed vibe doc and makes it production-clean
- [`../../CONTEXT.md`](../../CONTEXT.md) — the five hard stops and the repo map
