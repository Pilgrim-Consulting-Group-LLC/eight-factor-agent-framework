# Skill: Semgrep scan and triage

> **Layer:** 8figure
> Reusable building block: run Semgrep against a defined scope (changed files for a WU, the union diff for a sprint, or the whole repo), parse the JSON output, classify each finding by severity, and return a structured triage table. Called by the autonomous Security review skills; can also be invoked directly when the user asks for a posture sweep.

## Activation

- "run semgrep on {WU-id}" / "run semgrep on sprint {S-NN}"
- "semgrep scan changed files" / "semgrep posture sweep"
- Implicit: invoked by [`../autonomous-wu-security-review/SKILL.md`](../autonomous-wu-security-review/SKILL.md) and [`../autonomous-sprint-security-review/SKILL.md`](../autonomous-sprint-security-review/SKILL.md) as a sub-step.

---

## Non-negotiables

1. **Use the canonical entry point.** Always invoke `bash .cursor/standards-checks/run.sh` (per [`../../../../standards-checks/README.md`](../../../../standards-checks/README.md)). Never invoke `semgrep` directly — `run.sh` is the contract that ties severity, fixtures, and CI behaviour together.
2. **Capture machine-readable output.** Re-invoke Semgrep with `--json` to get the structured findings list (the canonical `run.sh` returns only an exit code + summary text). The JSON capture is the input to triage; the text capture is what lands in the report.
3. **Classify every finding.** Every Semgrep finding gets exactly one severity bucket from the [§ Severity classification table](#severity-classification-table) below — no "needs more info" stalling. Ambiguous findings go to the **higher** bucket (defensive default).
4. **Pin findings to files + lines.** Every triage row carries `file_path` + `line_start` + `line_end` so the Engineer subagent (when spawned) can fix it without re-discovering the location.
5. **Honour the WU's `must_not_touch_paths[]` when proposing fixes.** A finding inside a `must_not_touch_paths[]` is not "ignore" — it becomes a Critical-severity routing problem (the rule shouldn't have run there, OR the WU is touching forbidden code; either way, surface it to PM).
6. **Never auto-fix in this skill.** This skill *only* runs and triages. Fixes are handled by the parent autonomous-review skill (which spawns an Engineer subagent per its own contract).

---

## Inputs

| Input | Source |
|-------|--------|
| Scope | One of: `wu` (single WU; uses the WU's diff), `sprint` (sprint-level union diff), `repo` (whole repo per `--all`), or `paths` (explicit file list) |
| `{WU-id}` | When `scope=wu`, used to load the WU's `must_not_touch_paths[]` and to label the triage report |
| `{S-NN}` | When `scope=sprint`, used to label the triage report |
| Changed-files list | `git diff --name-only <merge-base>..HEAD` for `wu`/`sprint` scope; ignored for `repo`/`paths` |
| Rulesets | Default: all (`8fa-arch`, `8fa-obs`, `8fa-sec`). Optional `--ruleset 8fa-sec` to scope. Security autonomous skills always include at minimum `8fa-sec`. |

---

## Outputs

1. **Triage table** (markdown) — one row per finding with severity, classification rationale, and proposed disposition. Used by parent skills.
2. **Raw JSON capture** at `docs/features/{slug}/security-review/{WU-id-or-S-NN}-semgrep.json` — the verbatim Semgrep output (audit trail).
3. **Counts summary** — `{critical, high, medium, low, info}` integers plus the rule IDs that fired.

---

## Steps

### Step 1 — Determine the scan scope

| Scope | What to scan |
|-------|-------------|
| `wu` | The intersection of (changed files in `git diff --name-only <merge-base>..HEAD`) and (the WU's `§13.4 Files to touch` allowlist). Files outside the WU's allowlist that appear in the diff are still scanned but are flagged as out-of-scope changes. |
| `sprint` | All changed files across every `complete` WU in the sprint (the union diff). |
| `repo` | The whole repo, via `bash .cursor/standards-checks/run.sh --all`. Use only when the user explicitly asks for a posture sweep — not the autonomous default. |
| `paths` | The explicit file list provided. |

If `git` is not available or the diff is empty, stop and surface the empty-diff case (no findings to triage).

### Step 2 — Run Semgrep via the canonical entry point

Two invocations: one for the human-readable run record, one for machine parsing. Run from the repo root.

```bash
# Human-readable record (lands in the report's §A "Semgrep run" block)
bash .cursor/standards-checks/run.sh --changed 2>&1 | tee /tmp/semgrep-{WU-id}-text.log

# Machine-readable JSON capture (drives triage)
mkdir -p docs/features/{slug}/security-review
semgrep \
  --config .cursor/standards-checks/semgrep/rulesets \
  --json \
  --quiet \
  $changed_files \
  > docs/features/{slug}/security-review/{WU-id-or-S-NN}-semgrep.json
```

Notes:
- The `--changed` mode of `run.sh` already filters by file extension (`.ts`/`.tsx`/`.js`/`.jsx`/`.mjs`/`.cjs`/`.sql`/`.yml`/`.yaml`); when invoking `semgrep` directly for the JSON capture, pass the same filtered file list (the parent skill builds it).
- For `--ruleset 8fa-sec`, append `--ruleset 8fa-sec` to the `run.sh` call and replace the `--config` path in the JSON call with `.cursor/standards-checks/semgrep/rulesets/8fa-sec`.
- If Semgrep is not installed, `run.sh` exits 2 with install instructions; this skill stops with a clear error to the parent (do not silently proceed with a partial scan).
- If only placeholder rules exist, `run.sh` exits 0 with a banner; this skill emits an empty triage table and a `placeholder_only: true` flag in the counts summary so the parent can decide whether to proceed (autonomous Security skills proceed but document the gap).

### Step 3 — Parse the JSON

Each Semgrep finding has:
- `check_id` — the rule ID (e.g. `8fa-sec-08-no-hardcoded-secrets-ts`).
- `path` — repo-relative file path.
- `start.line` / `end.line` — the matched range.
- `extra.severity` — `ERROR` (gates build) / `WARNING` / `INFO`.
- `extra.message` — the rule's human-readable message.
- `extra.metadata` (when present) — author-supplied metadata; may include `cwe`, `owasp`, `confidence`.

Reduce the JSON into a normalised list of records:

```json
{
  "rule_id": "8fa-sec-08-no-hardcoded-secrets-ts",
  "file_path": "src/server/modules/foo/bar.ts",
  "line_start": 42,
  "line_end": 42,
  "semgrep_severity": "ERROR",
  "message": "...",
  "snippet": "const apiKey = \"sk_live_...\";",
  "in_must_not_touch": false,
  "shard_id": "8FA-SEC-08"
}
```

`shard_id` is derived from the `check_id` prefix (`8fa-sec-08-...` → `8FA-SEC-08`). When the prefix is non-standard, leave `shard_id` empty and flag the rule as a misnamed rule (a Standards Process Engineer concern; surfaced in the triage report's footnotes).

### Step 4 — Classify by severity

Apply the table below in order. The first matching row wins.

#### Severity classification table

| Severity | Classification rule (first match wins) | Rationale |
|----------|----------------------------------------|-----------|
| **Critical** | Semgrep `ERROR` AND (`shard_id` is `8FA-SEC-*` OR `shard_id` is `8FA-LLM-*` OR `shard_id` is `8FA-INTEGRATIONS-*` OR rule message contains `secret` / `auth` / `tenant` / `SSRF` / `prompt injection`) | Direct breach of a security shard; deserves an immediate fix. |
| **Critical** | Finding inside any path listed in the WU's `must_not_touch_paths[]` | Either the rule shouldn't have fired here OR the WU is touching forbidden code; PM-routing required regardless of which. |
| **High** | Semgrep `ERROR` AND `shard_id` is `8FA-ARCH-*` OR `8FA-DATA-*` OR `8FA-OBS-*` AND the file is touched by the WU's diff | Architectural / data / observability boundary breach in WU scope. Likely fixable in scope. |
| **High** | Semgrep `WARNING` AND `shard_id` is `8FA-SEC-*` AND the file is touched by the WU's diff AND the rule's `metadata.confidence` is `high` (when present) | Likely security issue but not auto-blocking; promote to High when confidence is high. |
| **Medium** | Semgrep `WARNING` AND `shard_id` is any `8FA-*` AND the file is touched by the WU's diff | Code-smell with security implications but lower-confidence; user judgment required. |
| **Medium** | Semgrep `ERROR` AND the file is **not** touched by the WU's diff (a pre-existing finding the rule surfaced because the file is in scan scope) | Pre-existing technical debt; do not auto-fix in this WU; route to user / PM. |
| **Low** | Semgrep `WARNING` AND the file is **not** touched by the WU's diff | Pre-existing low-impact debt. |
| **Low** | Semgrep `INFO` (any) | Informational; surface but do not gate. |

Ambiguous cases (no `shard_id`, missing metadata): default to **Medium** for a touched file, **Low** for an untouched file. Defensive bias.

### Step 5 — Build the triage table

```markdown
| ID | Severity | Rule | File:Line | Message | In must_not_touch? | Proposed disposition |
|----|----------|------|-----------|---------|---------------------|----------------------|
| F-01 | Critical | 8fa-sec-08-no-hardcoded-secrets-ts | src/server/modules/foo/bar.ts:42 | hardcoded secret detected … | no | Auto-fix (Engineer subagent) |
| F-02 | Medium | 8fa-arch-02-r1-no-cross-slice-imports | src/server/modules/foo/baz.ts:11 | … | no | Ask user (fix / defer / accept) |
```

`Proposed disposition` is one of:
- `Auto-fix (Engineer subagent)` — Critical (the parent skill will spawn the subagent).
- `Auto-fix (Engineer subagent) + escalate to PM` — Critical inside `must_not_touch_paths[]`.
- `Ask user` — Medium / Low (the parent skill will use `AskQuestion`).
- `Surface only` — Low / Info inside files outside the WU's diff (no action expected).

### Step 6 — Emit the counts summary

```json
{
  "scope": "wu",
  "subject_id": "{WU-id}",
  "rulesets_run": ["8fa-arch", "8fa-obs", "8fa-sec"],
  "placeholder_only": false,
  "counts": {"critical": 1, "high": 0, "medium": 2, "low": 1, "info": 0},
  "rules_fired": ["8fa-sec-08-no-hardcoded-secrets-ts", "8fa-arch-02-r1-no-cross-slice-imports"],
  "json_capture_path": "docs/features/{slug}/security-review/{WU-id}-semgrep.json"
}
```

The parent skill consumes this summary directly to drive its Phase D / E logic.

---

## Failure modes

| Symptom | What this skill does |
|---------|---------------------|
| Semgrep not installed (`run.sh` exits 2) | Stop. Return `{"error": "semgrep_not_installed", "install_hint": "..."}` so the parent can route to PM with `next_action.owner: "PM"`. |
| Only placeholder rules present (`run.sh` exits 0 with banner) | Return an empty triage table + `placeholder_only: true`. The parent decides whether to proceed (autonomous Security skills proceed but flag the gap in the report's "Coverage limitations" section). |
| Semgrep configuration error (`run.sh` exits 2 for non-install reason) | Stop. Capture the stderr in the JSON capture path's sibling `.error.txt` and surface it to the parent. |
| Empty diff for `wu` / `sprint` scope | Return empty triage; flag `empty_diff: true`. |
| JSON parse failure | Stop. Surface the parse error and the raw output path to the parent. |

---

## See also

- [`../../../../standards-checks/README.md`](../../../../standards-checks/README.md) — the canonical contract for `run.sh`, severity, and fixtures.
- [`../autonomous-wu-security-review/SKILL.md`](../autonomous-wu-security-review/SKILL.md) — the per-WU autonomous review that calls this skill.
- [`../autonomous-sprint-security-review/SKILL.md`](../autonomous-sprint-security-review/SKILL.md) — the sprint-level wrapper.
- [`../../../8fa-senior-standards-process-engineer/skills/author-a-standards-rule/SKILL.md`](../../../8fa-senior-standards-process-engineer/skills/author-a-standards-rule/SKILL.md) — when a needed rule is missing entirely (Standards Process Engineer concern, not Security's).
