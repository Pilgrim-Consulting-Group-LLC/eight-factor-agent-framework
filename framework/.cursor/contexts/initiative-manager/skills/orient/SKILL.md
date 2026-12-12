# Skill: orient

**Layer:** Agnostic  
**Trigger:** Every Initiative Manager activation, "where are we?", "status", "what's next?"

---

## Purpose

Read `master-register.json` and surface a clear, actionable status snapshot. Orient the user (or the autonomous run loop) on what has been done, what can start now, and what is blocked.

---

## Steps

### Step 1 — Read the master register

Read `docs/features/{initiative-slug}/master-register.json`.

Parse:
- `project`, `title`, `status`
- `subprojects[]` — id, title, type, status, depends_on, inception_status, notes
- `suggested_sequencing` — wave definitions
- `autonomous_decisions[]` — any prior autonomous choices

### Step 2 — Classify each subproject

For each subproject, compute its **readiness**:

| Classification | Condition |
|---|---|
| `complete` | `status == "complete"` |
| `in_progress` | `status IN ["in_inception", "in_progress", "in_review"]` |
| `ready` | `status == "not_started"` AND all entries in `depends_on` have `status == "complete"` |
| `blocked_by_deps` | `status == "not_started"` AND one or more `depends_on` entries are NOT `complete` |
| `blocked_hard` | `status == "blocked"` |

### Step 3 — Render orientation output

Output the following:

```
## Initiative: {title}
Overall status: {status} | Last updated: {last_updated}

### Subproject status

| # | Subproject | Type | Status | Readiness |
|---|---|---|---|---|
| SP-00 | People Polymorphism Foundation | foundation | not_started | ✅ ready |
| SP-01 | Pipeline Stages Entity | foundation | not_started | 🔒 blocked (needs SP-00) |
...

### Next eligible subprojects
These are ready to start (all dependencies complete):
- SP-00 — People Polymorphism Foundation

### Blocked subprojects
- SP-01 — waiting on: SP-00

### Autonomous decisions on record
{list from autonomous_decisions[], or "None yet"}
```

### Step 4 — Surface the recommended next action

**HITL mode:**
> The next subproject to start is **{id} — {title}**. Its dependencies are all complete.  
> To proceed: say **"start SP-NN"** or **"launch subproject SP-NN"**.  
> To run all remaining subprojects autonomously: say **"go autonomous"**.

**Autonomous mode:**
> Next eligible subproject is **{id} — {title}**. Proceeding to `launch-subproject` skill.  
> (No user response required — advancing automatically.)

### Step 5 — Handle edge cases

| Condition | Action |
|---|---|
| All subprojects `complete` | Declare initiative complete. In autonomous mode, trigger QA checklist step. |
| No subproject `ready` (all blocked or in-progress) | Surface the dependency chain preventing progress. Ask user (HITL) or log decision (autonomous) on how to unblock. |
| One or more subprojects `blocked_hard` | Surface the blocker notes from `master-register.json`. Set initiative `status = "blocked"`. |
| `master-register.json` missing | Halt and ask user for the initiative slug / register path. |
