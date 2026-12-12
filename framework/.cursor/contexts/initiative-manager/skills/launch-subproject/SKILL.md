# Skill: launch-subproject

**Layer:** Agnostic  
**Trigger:** "start SP-NN" / "launch subproject SP-NN" / "work on {slug}" / "next subproject" / called internally by `autonomous-run`

---

## Purpose

Launch a PM subagent to run inception and implementation for one subproject. This skill is the bridge between the Initiative Manager's orchestration layer and the PM's project lifecycle. It handles HITL gating, subagent construction, completion processing, and register updates.

---

## Pre-conditions (validate before doing anything)

1. The target subproject exists in `master-register.json`.
2. All entries in `depends_on[]` have `status == "complete"`. If not, halt and surface the blocker.
3. The subproject `status` is `not_started` (or `blocked` if the user is forcing a retry).

---

## Steps

### Step 1 — HITL checkpoint (skip in autonomous mode)

**HITL only:**
> I'm about to spawn a PM subagent to run **full inception and implementation** for:
> 
> **{id} — {title}** (`{type}`)  
> Folder: `docs/features/{initiative-slug}/{folder}/`  
> Source spec: `{folder}/source.md`
> 
> This will:
> 1. Run the PM project inception lifecycle (phases 1–9) for this subproject.
> 2. Decompose the work into units.
> 3. Implement each unit.
> 4. File completion evidence.
> 
> **Shall I proceed? (yes / no / I have questions)**

If the user says "I have questions", surface answers and re-confirm before proceeding.

### Step 2 — Update master-register.json (status → in_inception)

```json
{
  "subprojects[i].status": "in_inception",
  "subprojects[i].inception_status": "pending",
  "last_updated": "YYYY-MM-DD"
}
```

### Step 3 — Determine subagent models

Apply the defaults from `CONTEXT.md § Default subagent models` unless the user has specified an override (check `autonomous_decisions[]` for a `model_override` entry for this `subproject_id`):

| Subagent | Default model | Override key |
|---|---|---|
| PM (inception + sprint planning) | `claude-4.6-sonnet-medium-thinking` | `inception_model` |
| Engineer + QA (implementation) | `composer-2-fast` | `implementation_model` |

### Step 4 — Build the PM subagent prompt

Construct the subagent prompt using the template from `CONTEXT.md § Subagent orchestration protocol`.

Key fields to populate:
- `{SP-NN}` and `{title}` — from master-register
- `{initiative-slug}` — the parent initiative folder
- `{folder}` — subproject folder name
- `{operating_mode}` — HITL or AUTONOMOUS
- `{decision_record}` — JSON of any `autonomous_decisions[]` entries relevant to this subproject (filter by `subproject_id`), or "none"

**Full prompt template:**

```
You are acting as the Studio Commander Senior PM persona.

Read in order:
1. .cursor/rules/senior-pm.mdc
2. .cursor/contexts/senior-pm/CONTEXT.md
3. .cursor/contexts/senior-pm/SKILLS.md

Active subproject: {id} — {title}
Type: {type}
Initiative: {initiative-slug}
Initiative folder: docs/features/{initiative-slug}/
Subproject folder: docs/features/{initiative-slug}/{folder}/
Source spec: docs/features/{initiative-slug}/{folder}/source.md
Per-subproject register stub: docs/features/{initiative-slug}/{folder}/project-register.json

Operating mode: {HITL | AUTONOMOUS}

Decision record (pre-made decisions to apply without asking):
{decision_record | "none"}

## Your task

1. Run the full PM project inception lifecycle for this subproject:
   - Phase 1: Project background
   - Phase 3: Project plan
   - Phase 4.5: Architect implementation plan
   - Phase 5: Security plan
   - Phase 6: Quality plan
   - Phase 7: Risk management plan
   - Phase 8: Unit decomposition (rolling-wave, first sprint only)
   - Phase 9: Reviews (Architect + QA + Security)

2. Run the implementation readiness audit. If GO: proceed to implementation.

3. For each unit of work in the first (and subsequent) sprint(s):
   a. Spawn an Engineer subagent with the unit brief.
   b. Spawn a QA subagent to verify the unit.
   c. Update the per-subproject register.

4. When all units across all sprints are complete, file a completion signal:
   - Return JSON: { "status": "complete" | "blocked", "wu_ids": [...], "amendments": [...] }

{IF AUTONOMOUS}
## Autonomous mode instructions
- Skip all HITL checkpoints. Do not pause for user approval at any phase boundary.
- Apply best judgement to any open questions. Log each decision with one-line rationale.
- Proceed through all phases and all sprints without stopping.
{/IF AUTONOMOUS}

{IF HITL}
## HITL mode instructions
- Follow the standard PM lifecycle with user approval gates at each phase boundary.
- Surface clarification batches to the user and wait for responses before proceeding.
{/IF HITL}
```

### Step 5 — Spawn the PM subagent

Use the `Task` tool:
```
subagent_type: "generalPurpose"
model: "claude-4.6-sonnet-medium-thinking"    ← inception model (or override from autonomous_decisions[])
description: "PM inception + implementation: {id} — {title}"
prompt: {constructed prompt from Step 4}
run_in_background: false  (HITL) | true  (AUTONOMOUS, so other work can continue if needed)
```

The PM subagent prompt MUST instruct the PM to use `composer-2-fast` when it in turn spawns Engineer and QA subagents for implementation.

Wait for the subagent to return its completion JSON.

### Step 6 — Process completion signal

Parse the returned JSON `{ "status", "wu_ids", "amendments" }`.

**If status == "complete":**
- Update `master-register.json`:
  ```json
  {
    "subprojects[i].status": "complete",
    "subprojects[i].inception_status": "complete",
    "subprojects[i].notes": "Completed {DATE}. WUs: {wu_ids}",
    "last_updated": "YYYY-MM-DD"
  }
  ```
- In HITL: surface completion summary. Ask user: "SP-NN is complete. The next eligible subproject is SP-MM. Shall I proceed?"
- In Autonomous: log completion, re-invoke `orient` to find next eligible, continue automatically.

**If status == "blocked":**
- Update `master-register.json`:
  ```json
  {
    "subprojects[i].status": "blocked",
    "subprojects[i].notes": "Blocked: {reason from amendments}",
    "last_updated": "YYYY-MM-DD"
  }
  ```
- Surface the blocker in HITL. In Autonomous: log to `autonomous_decisions[]` with the blocker reason and skip to next eligible subproject.

### Step 7 — Check initiative completion

If all subprojects in `master-register.json` are `complete`:
- Set top-level `status = "complete"`.
- In HITL: announce initiative completion.
- In Autonomous: trigger the QA checklist step (see `CONTEXT.md § Spawning a QA subagent`).
