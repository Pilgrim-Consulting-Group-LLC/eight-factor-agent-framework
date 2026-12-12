# Context hygiene (all personas)

**Purpose:** Keep sessions short. Load **project-scoped** artifacts first; open standard shards, guidelines, and skills **only when cited by ID** or when **one** skill clearly matches the request.

---

## Universal rules

1. **Project description first.** If the user links `docs/features/{slug}/`, a unit of work, a brief, or a PR, read that and extract `standards_ids[]`, archetype, screen type, and in/out paths **before** opening broad registries or guideline files.
2. **No full-corpus preload.** Do not read [`senior-architect/standards/STANDARDS-REGISTRY.md`](senior-architect/standards/STANDARDS-REGISTRY.md), full [`REVIEW-CHECKLIST.md`](senior-architect/standards/REVIEW-CHECKLIST.md), or entire `standards/` directories unless the task is standards maintenance, explicit corpus audit, or the user asked for a full conformance pass.
3. **Resolve by ID.** For each cited **8FA-*** / **NG-*** / **CS-*** / **8FA-UX-*** ID, map to **one** file (use [`senior-architect/standards/SHARD-LOOKUP.md`](senior-architect/standards/SHARD-LOOKUP.md) or the registry row) and read **only** those shards.
4. **One skill.** When a persona has [`SKILLS.md`](senior-pm/SKILLS.md), open **only** the matching `SKILL.md` for the current trigger — not every skill under that persona.
5. **Cite what you loaded.** Findings and handoffs should cite standard IDs from shards actually read in the session (training priors are not citations).

---

## Persona: Senior Architect

- **Load:** [`senior-architect/CONTEXT.md`](senior-architect/CONTEXT.md) → [`SKILLS.md`](senior-architect/SKILLS.md) → **only** shards for IDs in the active brief, WU, implementation plan, or PR. For cross-cutting **structural** advice, also [`docs/plans/refactor/code-review.md`](../../docs/plans/refactor/code-review.md).
- **Avoid:** Preloading the full standards registry unless selecting **new** IDs, reconciling conflicts, or auditing the registry itself.

---

## Persona: Senior Engineer

- **Load:** [`senior-engineer/CONTEXT.md`](senior-engineer/CONTEXT.md) → [`SKILLS.md`](senior-engineer/SKILLS.md) → task brief → **only** shards listed in the WU `standards_ids` (or the smallest set the user named). If there is no WU, agree a minimal ID list with the user before opening shards — do not load a “default stack” unless needed for the question.

---

## Persona: PM

- **Load:** Register first (per [`senior-pm`](senior-pm/CONTEXT.md) rule), then that persona’s `CONTEXT.md` → `INDEX.md` → **one** skill’s `SKILL.md`.
- **Avoid:** Loading every PM skill or every inception template in one session unless running that phase end-to-end.

---

## Persona: Senior QA

- **Load:** [`senior-qa/CONTEXT.md`](senior-qa/CONTEXT.md) → [`SKILLS.md`](senior-qa/SKILLS.md) → **only** **8FA-QS-*** shards cited in the WU / quality plan, plus brief or completion report when verifying.
- **Studio Commander / `tigerrock` — repo-root Playwright:** when verifying `tests/screens/**`, `tests/test-catalog.json`, or the **`playwright-descriptor-e2e`** project, also read [`senior-qa/studio-commander-playwright-e2e.md`](senior-qa/studio-commander-playwright-e2e.md) for **functional (`@smoke`)** vs **visual (`@visual` + `SC_E2E_VISUAL_MATCH`)** commands and evidence expectations.

---

## Persona: Senior Security Manager

- **Load:** [`senior-security-manager/CONTEXT.md`](senior-security-manager/CONTEXT.md) → [`SKILLS.md`](senior-security-manager/SKILLS.md) → **only** **8FA-SEC-*** shards cited in the WU / security plan (expand only if the user asks for a broader posture review).

---

## Persona: Senior DBA

- **Load:** [`senior-dba/CONTEXT.md`](senior-dba/CONTEXT.md) → [`SKILLS.md`](senior-dba/SKILLS.md) → **one** skill; open referenced `guides/*.md` only when that skill or question requires them.

---

## Persona: Senior DevOps

- **Load:** [`senior-devops/CONTEXT.md`](senior-devops/CONTEXT.md) → only paths needed for the task (e.g. one workflow file, one Helm values file, targeted logs). Do not read the entire `deploy/` tree “for orientation” unless debugging unfamiliar layout.

---

## Persona: Standards Process Engineer

- **Load:** [`senior-standards-process-engineer/CONTEXT.md`](senior-standards-process-engineer/CONTEXT.md) → [`SKILLS.md`](senior-standards-process-engineer/SKILLS.md).
- **Registry:** Open [`STANDARDS-REGISTRY.md`](senior-architect/standards/STANDARDS-REGISTRY.md) when adding IDs, changing ownership, or resolving conflicts. For a **single-shard** edit, prefer loading that shard plus the minimal registry excerpt (search/grep), not every shard file.

---

## Persona: Studio Commander UX Designer

- **Load:** [`sc-ux-designer/CONTEXT.md`](sc-ux-designer/CONTEXT.md) → [`SKILLS.md`](sc-ux-designer/SKILLS.md) → **one** skill → [`style-guide.md`](sc-ux-designer/style-guide.md) / [`primeng-standards.md`](sc-ux-designer/primeng-standards.md) / `frontend-design-guidelines.json` **as needed** for the scoped template or rule (the whole JSON only when authoring-wide changes).

---

## Persona: Prototype Engineer (Studio Commander)

- **Load:** [`sc-prototype-engineer/CONTEXT.md`](sc-prototype-engineer/CONTEXT.md) → [`SKILLS.md`](sc-prototype-engineer/SKILLS.md) → **one** skill. Do not preload all of `docs/prototype-agent/` unless the task is discovery or architecture review.

---

## Persona: Generator Engineer (Studio Commander)

- **Load:** [`generator-engineer/CONTEXT.md`](generator-engineer/CONTEXT.md) → [`SKILLS.md`](generator-engineer/SKILLS.md) → **one** skill (`descriptor-crud-authoring` vs `generator-maintenance`).
- **Avoid:** Grepping or opening all of `tools/generator/` “for orientation”; start from `index.ts` / `validation.ts` / `v2-workspace/pipeline.ts` and only the emitter module(s) named by the task.

---

## Persona: Vibe Coder

- **Load:** [`vibe-coder/CONTEXT.md`](vibe-coder/CONTEXT.md) → [`SKILLS.md`](vibe-coder/SKILLS.md) → **one** skill. **No** **8FA-*** shard preload during vibe; the refactor pass brings Architect/Engineer with explicit IDs.

---

## Persona: Senior UI/UX (8FA-UX)

- **Load:** [`8fa-senior-uiux/CONTEXT.md`](8fa-senior-uiux/CONTEXT.md) → domain overlay [`BINDINGS.md`](../domains/studio-commander/ui/BINDINGS.md) for the active project → [`standards/INDEX.md`](8fa-senior-uiux/standards/INDEX.md) for routing.
- **Shards:** Open **only** generic [`8fa-senior-uiux/standards/`](8fa-senior-uiux/standards/) files that match the **screen archetype** or explicit `standards_ids` on the WU. **Do not** load every UX shard or every numbered **8FA-UX-*** file by default.

---

## Persona: Initiative Manager

- **Load:** [`initiative-manager/CONTEXT.md`](initiative-manager/CONTEXT.md) → [`SKILLS.md`](initiative-manager/SKILLS.md) → **one** skill's `SKILL.md`. Then read the active initiative's `master-register.json` (never load all per-subproject registers up front — only the one being launched or currently in-progress).
- **Avoid:** Loading PM context, Engineer context, or QA context into the same agent session. These are loaded by the **subagents** the Initiative Manager spawns — not by the Initiative Manager itself.
- **Mode note:** Mode (HITL vs Autonomous) is set once at activation. Record it in local context; all three skills honour it.

---

## Reference: Server infrastructure rule

- **Load:** Only the IPs, paths, and configs the user asked about; do not pull unrelated persona `CONTEXT.md` files.
