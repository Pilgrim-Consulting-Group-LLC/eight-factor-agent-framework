# PM — Skills registry (8figure)

| Skill | Layer | Directory | When |
|-------|-------|-----------|------|
| **Project register** | Agnostic | `skills/project-register` | Read first on every session; emits `project-register.{md,json}` and rolls up to global aggregator |
| **Project inception** | 8figure-specific | `skills/project-inception` | Orchestrate a multi-phase project from background through decomposed, review-ready units of work |
| **Scope clarification** | Agnostic | `skills/scope-clarification` | Author 3–5 question batches with must-answer + default; log defaults to register `decisions[]` |
| **Rolling-wave decomposition** | Agnostic | `skills/rolling-wave-decomposition` | Decompose only the next sprint into 0.5–2 day work units; reflection-precondition gated |
| **Sprint reflection** | Agnostic | `skills/sprint-reflection` | Mandatory 6-artifact review at sprint close; emits `reassess-after-sprint-NN.md` and `amendments[]` |
| **Sprint-close architect review** | Agnostic | `skills/sprint-close-architect-review` | Optional post-sprint extension: Architect subagent drift analysis (§1) + gap detection (§2) + risk register reconciliation (§3) + risk-mitigation WU stubs (§4). Runs AFTER sprint-reflection; output consumed by rolling-wave-decomposition Step 2. |
| **Implementation readiness audit** | 8figure-specific | `skills/implementation-readiness-audit` | Audit a project folder to verify all artifacts exist, units are complete, and issue GO / NO-GO |
| **Unit handoff** | 8figure-specific | `skills/unit-handoff` | Describe the next unit or generate a self-contained implementation prompt for it |
| **Unit brief authoring** | 8figure-specific | `skills/unit-brief-authoring` | Turn a single-unit request into a scoped, testable brief with 8FA-* suggestions |
| **External LLM consultation** | Agnostic | `skills/external-llm-consultation` | Consult Claude (Anthropic API) for a focused second opinion. Composes two global skills: `~/.cursor/skills/create-portable-context/` (focused bundle) + `~/.cursor/skills/ask-claude-with-context/` (Messages API). Logs to register `external_consultations[]`. Defaults to Sonnet 4.6; escalates to Opus 4.7 on demand. |
| **General guidance** | Agnostic | `skills/general-guidance` | Fallback PM routing |

## Skill selection

| Situation | Skill |
|-----------|-------|
| Resuming a project — "where are we?" / "what's next?" / "load register" | **Project register** |
| New project or feature ≥ 3 man-days, multiple layers, or complex risk | **Project inception** (which itself uses Project register at the end of Phase 1) |
| Raw feature request or thin background — need to elicit detail before planning | **Scope clarification** |
| Prior sprint closed; ready to plan the next sprint | **Sprint reflection** → **Rolling-wave decomposition** |
| Sprint closed with architectural decisions, new seams, or unresolved risk | **Sprint-close architect review** (after sprint-reflection; before rolling-wave-decomposition) |
| Mid-sprint, ready to plan the next one but reflection has not been filed | **Sprint reflection** first; the rolling-wave skill refuses to run otherwise |
| "is this ready?" / "audit the plan" / "readiness check" / "approve the implementation" | **Implementation readiness audit** |
| "what's the next unit?" / "describe the next unit" / "give me a prompt for the next unit" | **Unit handoff** |
| Single-unit work ≤ 0.5 day, single layer, low risk | **Unit brief authoring** |
| "consult Claude" / "ask Claude" / "second opinion" / "external review" / contested architecture / stalled WU after 2 attempts / sprint-reflection finding QA can't resolve / user says "use Opus" / "use the latest model" | **External LLM consultation** |
| Unclear scope or need to triage | **Scope clarification** → then route to inception or brief |

## Layer convention

- **Layer: Agnostic** skills depend only on the templates in `templates/` and on the project register schema. They could be lifted into a future `pm-core/` package without modification.
- **Layer: 8figure-specific** skills reference 8FA-* shards, `backend/` / `frontend/` paths, the `docs/features/` package layout, the BRIEF-TEMPLATE, or the 8figure orchestration pipelines.
- **Composed global skills.** `external-llm-consultation` does not duplicate the bundle composer or the API caller. It composes two **global personal skills** installed at `~/.cursor/skills/`:
  - `~/.cursor/skills/create-portable-context/` — focused multi-file bundle composer (script: `scripts/compose-context.sh`).
  - `~/.cursor/skills/ask-claude-with-context/` — Anthropic Messages API caller (script: `scripts/ask-claude.sh`; requires `ANTHROPIC_API_KEY`).
  These global skills are user-scoped and reusable across every project. The PM-local skill adds register hygiene, project-aware framing, 8FA-SEC review, and verification policy on top.
- Each `SKILL.md` declares its layer at the top.
