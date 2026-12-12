# Skill: Project register

> **Layer:** Agnostic
> The single source of truth for "what's next?" on every active project. Read first on every PM session.

The register is a paired pair of files per project plus one global aggregator. The JSON is schema-validated and authoritative for agents; the MD is the human-readable mirror. Both files are bumped in lockstep with `register_version`.

## Activation

- "what's next?" / "what's the next action?" / "where are we?" / "load register"
- "bump register" / "update register" / "register-first"
- Implicit: every PM activation reads the register before doing anything else (per `8fa-senior-pm.mdc`).

---

## Non-negotiables (Hard Rules)

1. **JSON is the single source of truth.** `project-register.json` is authoritative; `project-register.md` is a **view** of it. Per Claude's April 2026 framework critique: "two files, one source of truth … will drift in practice." When the MD and JSON disagree, the JSON always wins, and the MD is rebuilt from the JSON; the human edit is discarded. The only edits to MD that survive are those that round-trip through a JSON edit + MD regeneration.
2. **JSON-first edit ordering.** Always edit `project-register.json` first; validate against [`../../templates/project-register.schema.json`](../../templates/project-register.schema.json); then update the MD mirror to match. Never edit the MD first.
3. **Validate every write.** Run [`../../../../scripts/validate-project-register.sh docs/features/{slug}/`](../../../../scripts/validate-project-register.sh) after each register edit. The script checks (a) JSON validity, (b) JSON-against-schema, (c) MD/JSON drift on load-bearing fields (`register_version`, `status`, `project_slug`, `mode`). Non-zero exit means stop and rebuild MD from JSON before continuing.
4. **Atomic write.** Write to `project-register.json.tmp`, validate, then `mv` to `project-register.json`. Never leave a half-written register on disk.
5. **Bump `register_version` on every meaningful change.** Cosmetic edits (typo fixes in MD that don't change semantic content) don't bump; status, next_action, sprint, batch, decision, amendment, mode, and external-consultation changes do.
6. **Never invent `next_action`.** Derive it from current sprint state, open clarification batches, or audit findings. If nothing in the project state implies a next action, mark `status: blocked` and explain in `next_action.why_now`.
7. **Roll up to global.** Every change to `next_action` or top-level `status` MUST also update [`.cursor/registers/PROJECT-REGISTER.md`](../../../../registers/PROJECT-REGISTER.md) + [`projects.json`](../../../../registers/projects.json) (validated against [`projects.schema.json`](../../../../registers/projects.schema.json)).
8. **Decisions and amendments are append-only.** Never edit a `DEC-*` or `AMD-*` row to change history; add a new entry that supersedes it and reference the prior ID.
9. **Every persona-owned `next_action` carries a verbatim `activation_phrase`.** When `next_action.owner` is `PM`, `Architect`, `Engineer`, `QA`, `Security`, or `Standards`, the JSON `next_action.activation_phrase` MUST be populated with a phrase that **exactly matches an Activation trigger** in the corresponding `.cursor/rules/{persona}.mdc` file (see [Activation phrase mapping](#activation-phrase-mapping) below). When the PM surfaces `next_action` to the user, it MUST end with a literal "**To proceed, paste:** `{activation_phrase}`" line so the user can hand off to the next persona without knowing the framework's persona names. `activation_phrase` is `null` only when `owner` is `Stakeholder` or `Customer`; in that case the surfacing reads "**Awaiting {who}** — no persona to activate" instead.

> **Aspirational target (post first sprint of adoption):** the MD should be **mechanically generated** from the JSON via a small renderer (`render-project-register.sh` — not yet shipped). Until that exists, this skill enforces the "JSON wins" discipline manually plus the validator script. Track this in the framework-improvements backlog.

---

## Files

| File | Path | Owner |
|------|------|-------|
| Per-project JSON (source of truth) | `docs/features/{project-slug}/project-register.json` | PM |
| Per-project MD (human mirror) | `docs/features/{project-slug}/project-register.md` | PM |
| Per-project JSON Schema | [`../../templates/project-register.schema.json`](../../templates/project-register.schema.json) | PM |
| Per-project MD template | [`../../templates/project-register.template.md`](../../templates/project-register.template.md) | PM |
| Global aggregator JSON | [`../../../../registers/projects.json`](../../../../registers/projects.json) | PM |
| Global aggregator MD | [`../../../../registers/PROJECT-REGISTER.md`](../../../../registers/PROJECT-REGISTER.md) | PM |
| Global aggregator JSON Schema | [`../../../../registers/projects.schema.json`](../../../../registers/projects.schema.json) | PM |

---

## Session bootstrap (register-first)

When the PM activates:

1. **If a project slug is in scope** (the user mentions one, the working directory is inside `docs/features/{slug}/`, or recent context references it), read `docs/features/{slug}/project-register.json` first.
2. **Otherwise**, read [`.cursor/registers/projects.json`](../../../../registers/projects.json) to see all active projects and their `next_action` rolled up.
3. **Validate** the JSON against its schema. If invalid, stop and report the validation error before doing anything else.
4. **Surface `next_action`** to the user before improvising. The surfacing MUST follow this shape (Hard Rule #9):

   ```text
   **Next action ({next_action.id}, owner: {owner}):** {instruction}
   _Why now:_ {why_now}
   _How to start:_ {how_to_start}

   **To proceed, paste:** `{activation_phrase}`
   ```

   When `owner` is `Stakeholder` or `Customer`, replace the last line with `**Awaiting {who}** — no persona to activate.`. If the user wants to do something different, that's a new decision worth logging in `decisions[]`.

---

## Activation phrase mapping

Source of truth: the `## Activation` (or `## Activation triggers`) block in each persona's `.cursor/rules/{persona}.mdc`. The PM picks one trigger per persona (the shortest unambiguous one) and uses it verbatim. If a persona's activation block changes, this table is updated in the same edit.

| `next_action.owner` | Canonical `activation_phrase` | Source |
|---------------------|-------------------------------|--------|
| `PM` | `Load PM` (or `what's next?` to refresh the register) | [`.cursor/rules/8fa-senior-pm.mdc`](../../../../rules/8fa-senior-pm.mdc) |
| `Architect` | `Load architect` | [`.cursor/rules/8fa-senior-architect.mdc`](../../../../rules/8fa-senior-architect.mdc) |
| `Engineer` | `Load engineer and implement {WU-id}` | [`.cursor/rules/8fa-senior-engineer.mdc`](../../../../rules/8fa-senior-engineer.mdc) |
| `QA` | `Load qa` (or `QA audit unit {WU-id}` for pre-impl audit; `Load qa and verify {WU-id}` for autonomous post-impl verification of a single WU; `Load qa and verify {S-NN}` for autonomous sprint verification) | [`.cursor/rules/8fa-senior-qa.mdc`](../../../../rules/8fa-senior-qa.mdc) |
| `Security` | `Load security` (or `security audit unit {WU-id}` for pre-impl audit; `Load security and review {WU-id}` for autonomous post-impl review of a single WU; `Load security and review sprint {S-NN}` for autonomous sprint review) | [`.cursor/rules/8fa-senior-security-manager.mdc`](../../../../rules/8fa-senior-security-manager.mdc) |
| `Standards` | `Load standards engineer` | [`.cursor/rules/8fa-senior-standards-process-engineer.mdc`](../../../../rules/8fa-senior-standards-process-engineer.mdc) |
| `Stakeholder` | `null` (surface as "Awaiting stakeholder") | n/a |
| `Customer` | `null` (surface as "Awaiting customer") | n/a |

**Embedding identifiers in the phrase.** When the next action targets a specific WU, sprint, or audit, embed the identifier so the activated persona can self-route without re-asking the PM. Examples:

- Engineer next-up: `Load engineer and implement BE-07`
- QA verification of a finished WU (autonomous): `Load qa and verify BE-07` — routes to [`autonomous-wu-verification`](../../../8fa-senior-qa/skills/autonomous-wu-verification/SKILL.md)
- QA verification of a finished sprint (autonomous): `Load qa and verify S-02` — routes to [`autonomous-sprint-verification`](../../../8fa-senior-qa/skills/autonomous-sprint-verification/SKILL.md)
- Security review of a WU (autonomous; runs for **every** WU after QA): `Load security and review BE-07` — routes to [`autonomous-wu-security-review`](../../../8fa-senior-security-manager/skills/autonomous-wu-security-review/SKILL.md)
- Security review of a finished sprint (autonomous): `Load security and review sprint S-02` — routes to [`autonomous-sprint-security-review`](../../../8fa-senior-security-manager/skills/autonomous-sprint-security-review/SKILL.md)
- Architect decomposition of the next sprint: `Load architect and decompose S-02`

The PM populates these on each `next_action` write. Validators (`validate-project-register.sh`) check presence (Hard Rule #9 + schema `if/then`); they do **not** verify the embedded identifier exists — that's the PM's responsibility at write time.

---

## Event → register update matrix

Every event listed below MUST trigger the corresponding update with `register_version` bump and global rollup if `next_action` or `status` changes. **Whenever `next_action` is rewritten, also rewrite `next_action.activation_phrase` from the [Activation phrase mapping](#activation-phrase-mapping) — the two fields move together.**

| Event | Update in per-project register | Update in global register |
|-------|--------------------------------|---------------------------|
| Project inception starts | Create register; status=`inception`; artifacts.* status=`missing` or `draft` | Add project entry; status=`inception` |
| Project background drafted | `artifacts.project_background.status=draft\|complete`; `next_action` advances to scope-clarification or plan | Update `next_action` rollup |
| Clarification batch opened | Append to `clarification_batches[]` with status=`open` | If `next_action` changed, update rollup |
| User answers a batch | Update batch question `answered=true` | — |
| Default applied for unanswered must-answer | Append to `decisions[]` with `source_batch`; close batch with `status=defaults_applied` | — |
| Plan / security / quality / risk plan complete | `artifacts.{name}.status=complete`; `next_action` advances | If next_action changed, update rollup |
| Architect / QA / Security audit filed | `artifacts.{audit_name}.status=complete`; `next_action` may advance to readiness audit or sprint planning | Same |
| Readiness audit verdict GO | `artifacts.readiness_audit.status=complete`; status=`in_progress`; next_action=first sprint S-01 | Update status + rollup |
| Sprint planned (rolling wave) | Append to `sprints[]`; status=`planned`; `work_units[]` only for the next sprint | — |
| Sprint started | Sprint status=`in_progress` | Update next_action rollup |
| WU status change | `sprints[].work_units[].status` updated | If sprint status changed, update rollup |
| Sprint reflection filed | Sprint `status=complete` and `reflection_file` set; append `amendments[]` if foundational artifacts were amended | Update rollup |
| Project blocked | Top-level status=`blocked`; `next_action.owner=Stakeholder`; `next_action.blocking[]` populated | Update status + rollup |
| Project complete | Top-level status=`complete`; `next_action.instruction="Project complete"` | Move to completed projects in global; remove from active list |
| External LLM consultation conducted | Append to `external_consultations[]` with bundle/response paths, model, outcome; if a decision was driven, append `decisions[]` with `source_consultation`; if an artifact was amended, append `amendments[]` with `source_consultation` | If `next_action` changed (e.g. now planning a WU based on findings), update rollup |
| **Autonomous QA verification of a WU** ([`autonomous-wu-verification`](../../../8fa-senior-qa/skills/autonomous-wu-verification/SKILL.md)) | QA writes (within bounded authority): append `evidence_artifacts[]` rows (one per AC × verification_method, plus one row pointing at the QA verification report); advance `sprints[].work_units[].status` via the legal QA-owned transitions in [`../../../../state-machine/wu-lifecycle.yml`](../../../../state-machine/wu-lifecycle.yml) (`qa_review → complete`, `qa_review → security_review`, `qa_review → in_progress`); append `sprints[].work_units[].evidence_ids[]`; append `state_transitions[]` (`scope: "work_unit"`, `actor: "QA"`, `evidence_id` populated where the state machine requires it); re-derive `next_action` per the activation-phrase mapping; optionally append `decisions[]` (`recorded_by: "QA (autonomous verification synthesis)"`) when Phase A/B drove a non-trivial decision. **Out of bounds for QA:** `artifacts.*`, `amendments[]`, sprint roster, scope, mode, the Engineer's `completion_report_path`. | Update `next_action` rollup if it changed |
| **Autonomous QA verification of a sprint** ([`autonomous-sprint-verification`](../../../8fa-senior-qa/skills/autonomous-sprint-verification/SKILL.md)) | All per-WU writes above (already applied by the per-WU skill); plus a single sprint-level `next_action` re-derive that supersedes the last per-WU `next_action`; optionally append `decisions[]` for cross-WU regressions surfaced by the sprint-level integration re-run. **Sprint-roster `status` and sprint-scope `state_transitions[]` stay PM-owned** — the loop signals "ready for reflection" via `next_action.owner: "PM"`; PM applies the `active → reflection → closed` transitions via `sprint-reflection`. Note: the QA loop's success transition is now always `qa_review → security_review` — every WU runs through Security, regardless of whether `8FA-SEC-*` shards are cited. | Update `next_action` rollup |
| **Autonomous Security review of a WU** ([`autonomous-wu-security-review`](../../../8fa-senior-security-manager/skills/autonomous-wu-security-review/SKILL.md)) | Security writes (within bounded authority): append `evidence_artifacts[]` rows (one row per Critical fix verified by re-scan, one per re-run verifier_command, one pointing at the security review report); advance `sprints[].work_units[].status` via the legal Security-owned transitions in [`../../../../state-machine/wu-lifecycle.yml`](../../../../state-machine/wu-lifecycle.yml) (`security_review → complete`, `security_review → in_progress`); append `sprints[].work_units[].evidence_ids[]`; append `state_transitions[]` (`scope: "work_unit"`, `actor: "Security"`, `evidence_id` populated); re-derive `next_action` per the activation-phrase mapping; optionally append `decisions[]` (`recorded_by: "Security (autonomous review synthesis)"`) for `must_not_touch_paths[]` PM escalations and for user-chosen Medium / Low dispositions (`defer_to_backlog` / `accept_residual` / `false_positive`). **Out of bounds for per-WU Security:** `artifacts.*` (including `artifacts.security_audit.*`), `amendments[]`, sprint roster, scope, mode, and the Engineer's `completion_report_path`. | Update `next_action` rollup if it changed |
| **Autonomous Security review of a sprint** ([`autonomous-sprint-security-review`](../../../8fa-senior-security-manager/skills/autonomous-sprint-security-review/SKILL.md)) | All per-WU writes above (already applied by the per-WU skill); plus sprint-level evidence rows for the cross-WU Semgrep + posture sweep; plus the **only Security-owned `artifacts.*` field**: `artifacts.security_audit.{status, path, last_updated, verdict, blocking_items, conditions_resolved}` (this skill is the canonical writer; per-WU reviews must not touch it); optionally append `decisions[]` for sprint-level user-triage decisions; re-derive `next_action` (typically `PM` for `sprint-reflection` once every WU is `complete` and the sprint-level scan is clean, or `Engineer` if the cross-WU scan bumped a WU back to `in_progress`). **Sprint-roster `status` and sprint-scope `state_transitions[]` stay PM-owned** — this skill signals "ready for reflection" via `next_action.owner: "PM"`; PM applies `active → reflection → closed` via `sprint-reflection`. | Update `next_action` rollup; if `artifacts.security_audit.verdict` materially changed, mirror to global rollup |

---

## Validation

Validate the per-project register before every write:

```bash
# From the project root
npx ajv-cli validate \
  -s .cursor/contexts/8fa-senior-pm/templates/project-register.schema.json \
  -d docs/features/{project-slug}/project-register.json
```

Validate the global aggregator:

```bash
npx ajv-cli validate \
  -s .cursor/registers/projects.schema.json \
  -d .cursor/registers/projects.json
```

If `ajv-cli` is not available, the PM may use any JSON Schema 2020-12 validator. The schemas are pure JSON Schema; no 8figure-specific dependencies.

---

## Atomic write recipe

```bash
# from docs/features/{project-slug}/
cp project-register.json project-register.json.tmp
# edit project-register.json.tmp …
npx ajv-cli validate \
  -s ../../../.cursor/contexts/8fa-senior-pm/templates/project-register.schema.json \
  -d project-register.json.tmp
mv project-register.json.tmp project-register.json
# regenerate or hand-edit project-register.md to mirror
```

---

## 8figure-specific guidance

- The default `next_action.owner` after Phase 1 of inception is `PM` (continue with scope-clarification or skip to plan).
- For projects touching `agencyId` / `clientId` / tenant boundaries, `artifacts.security_plan.included` must be `true`. The register reflects that decision once Phase 5 of inception runs.
- For projects where Architect's over-architecture check (`SA-01` / `SA-02`) flags ≥ 3 issues, `next_action` advances to "revise brief" with `owner: Architect` before any sprint is planned.
- Backend-only projects can leave `artifacts.security_audit.included=false` for low-risk single-layer work; the register MUST record `rationale` when included is false.

---

## Optional patterns (R7 + R8 — deep-research feedback; document-only, NOT enabled by default)

8figure's PM is single-mutator by design and the team is small (≤ 4 engineers in lightweight mode; modest in standard). The two patterns below are **not enabled** by the framework — they're documented here so a team that grows beyond the single-mutator assumption (e.g. multiple PMs collaborating, or autonomous sub-agents proposing register changes) can adopt them deliberately rather than reinventing them.

### Optional pattern: proposal-file mutation (R7)

> Status: **OFFER-AS-OPTIONAL — not enabled.** Adopt only when the team has > 1 register mutator OR autonomous agents propose register changes without human review.

Instead of editing `project-register.json` in place, would-be mutators write a **proposal file** that the canonical PM reviews and merges. Example layout:

```
docs/features/{slug}/
  project-register.json                 # canonical
  project-register.proposals/
    PROP-NNN-{slug}-{author}.json       # diff or full register; status=proposed
    PROP-NNN-{slug}-{author}.md         # rationale + intended change in prose
```

A proposal carries `proposer`, `target_register_version`, `change_summary`, `rationale`, and either a JSON Patch (RFC 6902) or a full superseding register. The PM reviews, accepts (`mv` into canonical + bump `register_version`), rejects (move to `project-register.proposals/rejected/`), or amends. Validation runs against the schema before merge. Audit trail is preserved by keeping accepted proposals in `project-register.proposals/accepted/` indefinitely.

**Why not on by default:** adds round-trip latency on every register edit and assumes ≥ 2 mutators. For 8figure's single-PM-per-project posture, the cost outweighs the benefit. For autonomous-agent fleets, the safety win is large.

### Optional pattern: extended trajectory observability (R8)

> Status: **OFFER-AS-OPTIONAL — not enabled.** Adopt when the team needs forensic replay of agent decisions or when training/evaluating agent behavior over time.

The register already logs the highest-leverage trajectory class — external LLM consultations as `external_consultations[]` (`EC-NNN`). The optional extensions below add finer-grained logging at the cost of write volume:

1. **Per-state-transition logging** — append a row to `state_transitions[]` whenever `status`, `next_action`, or `mode` changes. Each row carries `from`, `to`, `trigger` (event name), `actor` (PM | Engineer | Architect | …), `timestamp`, and an optional `notes` field.
2. **Per-WU-decision logging** — append to `wu_decisions[]` for every meaningful in-WU decision (e.g. "chose to compute report aggregates in MySQL via Drizzle vs in-memory", "swapped LLM model from GPT-4o to Claude 3.5 for narrative generation", "deferred error-boundary refactor to S-04"). Carries `wu_id`, `decision_type`, `chosen`, `alternatives_considered`, `rationale`, `timestamp`.
3. **Per-clarification-batch transcript** — append the full Q-A transcript (already on disk in `clarification-batches/`) as a `transcripts[]` array referenced by `batch_id` for projects that want a single-file replay surface.

**Why not on by default:** storage and surface-area cost is real (a typical Tier-2 8figure project would emit hundreds of state-transition rows per sprint), most adopters won't query the data, and the existing `clarification_batches[]` + `decisions[]` + `external_consultations[]` already cover the questions that come up in practice (which decision drove this sprint? when did mode change? which Claude consultation triggered the rework?).

If a project does enable these, **add the new arrays to a project-local schema extension under** `docs/features/{slug}/project-register.schema.local.json` rather than the framework-shared schema, until enough projects use them to justify upstreaming. The validator script ([`../../../../scripts/validate-project-register.sh`](../../../../scripts/validate-project-register.sh)) accepts a `--schema` override for this case.

---

## See also

- [`../../templates/project-register.template.md`](../../templates/project-register.template.md) — MD template for new projects.
- [`../../templates/project-register.schema.json`](../../templates/project-register.schema.json) — JSON Schema source of truth.
- [`../rolling-wave-decomposition/SKILL.md`](../rolling-wave-decomposition/SKILL.md) — Adds new sprint entries to the register.
- [`../sprint-reflection/SKILL.md`](../sprint-reflection/SKILL.md) — Closes sprints and writes `amendments[]`.
- [`../scope-clarification/SKILL.md`](../scope-clarification/SKILL.md) — Authors batches and writes `decisions[]` when defaults are applied.
- [`../implementation-readiness-audit/SKILL.md`](../implementation-readiness-audit/SKILL.md) — Reads register for status; writes `artifacts.readiness_audit`.
- [`../external-llm-consultation/SKILL.md`](../external-llm-consultation/SKILL.md) — Owns the `external_consultations[]` array; produces `decisions[]` / `amendments[]` entries with `source_consultation`.
