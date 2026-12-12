# Skill: autonomous-run

**Layer:** Agnostic  
**Trigger:** "go autonomous" / "run the initiative" / "run all" / "run autonomously" / "skip HITL and go"

---

## Purpose

Drive all pending subprojects to completion — inception through implementation — without HITL checkpoints. Collects all open questions upfront in a single batch, applies answers (or best-judgement defaults) once, then executes the dependency-ordered wave sequence. Ends with a mandatory QA checklist authored by the QA subagent.

---

## Steps

### Step 1 — Run `orient` to baseline

Run the `orient` skill. Capture:
- `eligible_now` — subprojects in `ready` state
- `pending` — subprojects in `not_started` with unmet deps
- `already_complete` — subprojects already done
- `blocked_hard` — subprojects in `blocked` state

If no subprojects are `ready` or `pending`, announce "Nothing to do — initiative is already complete or fully blocked." Surface any hard blockers and exit.

### Step 2 — Upfront question batch

Before executing **anything**, surface a single structured question batch that covers every material open question across all pending and eligible subprojects.

**Format:**

```
## Autonomous run — upfront questions

I'm about to run {N} subprojects autonomously in this order:
  Wave 1 (parallel-eligible): SP-00, SP-07, SP-08
  Wave 2: SP-01, SP-06
  Wave 3: SP-02, SP-03, SP-04, SP-05, SP-09, SP-10

Before I start, I need answers to these questions. For any you leave blank,
I'll apply the documented best-judgement default and proceed.

1. [MUST ANSWER] {question} — default if skipped: {default}
2. [OPTIONAL]    {question} — default if skipped: {default}
...
```

Questions to always ask (unless already answered in `autonomous_decisions[]`):
1. **Target branch/environment for implementation commits** — default: `development`
2. **Parallel subproject execution allowed?** (two SP subagents at once for wave members with no shared deps) — default: `no, sequential`
3. **What to do if a subproject is blocked** (skip + continue vs stop the run) — default: `log the block and continue to next eligible`
4. **External LLM consultation permitted** during inception (for contested architecture decisions) — default: `yes, Sonnet 4.6`
5. **Model overrides** — default: inception uses `claude-4.6-sonnet-medium-thinking`; implementation uses `composer-2-fast`. Ask once: "Would you like to use different models for any subproject?"
6. Any initiative-specific questions surfaced from reading each `source.md` (scan for explicit "open questions" or "TBD" sections)

### Step 3 — Apply answers and build decision record

For each question:
- If the user answered: record `{ question, decision: user_answer, rationale: "user specified" }`.
- If the user left blank: record `{ question, decision: default, rationale: "user did not answer; best-judgement default applied" }`.

Write the complete `autonomous_decisions[]` array to `master-register.json` before proceeding.

### Step 4 — Execute wave sequence

```
while True:
    eligible = [sp for sp in subprojects if sp.status == "not_started"
                and all(dep.status == "complete" for dep in sp.depends_on)]

    if not eligible:
        if all(sp.status in ["complete", "blocked"] for sp in subprojects):
            break  # done (or fully blocked)
        else:
            # Some subprojects still in_progress (shouldn't happen in sequential mode)
            wait for current subagent to return
            continue

    next_sp = eligible[0]  # lowest SP-NN id first
    invoke launch-subproject(next_sp, mode=AUTONOMOUS)
    # launch-subproject handles master-register.json updates
```

**If `parallel: yes` was approved in the decision record:**
Group subprojects within the same wave that share no direct dependency. Launch them as concurrent subagents. Wait for all to complete before moving to the next wave.

**If a subproject returns `blocked`:**
Per the decision record:
- `stop`: halt the run, surface the blocker, await user input.
- `continue` (default): log to `autonomous_decisions[]` with the blocker reason, mark `status = "blocked"`, and move to the next eligible subproject.

### Step 5 — Emit run summary

After the wave loop exits:

```
## Autonomous run complete

Completed:
  ✅ SP-00 — People Polymorphism Foundation
  ✅ SP-07 — Notes & Documents Components
  ...

Blocked (skipped):
  ❌ SP-03 — Pipeline Screen — blocked: {reason}

Decisions applied during run:
  - SP-00: chose PostgreSQL UUID extension for people.id (best-judgement; ASP.NET Zero default)
  - ...
```

### Step 6 — QA checklist (mandatory)

Spawn the QA subagent using the template from `CONTEXT.md § Spawning a QA subagent`.
Use `model: "composer-2-fast"` (implementation model; see `CONTEXT.md § Default subagent models`).

The subagent prompt MUST reference:
- Every **completed** subproject's `folder/project-register.json`
- The initiative `source.md` files for user-facing acceptance criteria
- Output path: `docs/features/{initiative-slug}/qa/end-user-qa-checklist.md`

Wait for the QA subagent to return. Confirm the file was written. Surface the checklist path to the user:

```
## QA Checklist ready

The end-user QA checklist for this initiative has been written to:
  docs/features/{initiative-slug}/qa/end-user-qa-checklist.md

Share this with your QA team or use it yourself to validate the delivered work.
```

### Step 7 — Final master-register.json update

```json
{
  "status": "complete" | "blocked",
  "last_updated": "YYYY-MM-DD"
}
```

If any subprojects are `blocked`, `status` stays `blocked` and the blocked subproject IDs are listed in a top-level `blockers[]` field.
