# Skill: Snyk scan and triage

> **Layer:** 8figure
> Reusable building block for dependency and supply-chain vulnerability scanning. Runs `snyk test --json` against the project's dependency tree, parses the resulting CVE/vulnerability list, classifies each finding by severity, and returns a structured triage table. Consumed by the per-WU security review (when `package.json` or `pnpm-lock.yaml` is in the WU's diff) and by the sprint-level security review (always, as a full SCA sweep at sprint close).

## Activation

- "run snyk on {WU-id}" / "snyk scan sprint {S-NN}" / "snyk dependency scan"
- Implicit: invoked by [`../autonomous-wu-security-review/SKILL.md`](../autonomous-wu-security-review/SKILL.md) Phase B when `package.json` / `pnpm-lock.yaml` are in the WU diff.
- Implicit: invoked by [`../autonomous-sprint-security-review/SKILL.md`](../autonomous-sprint-security-review/SKILL.md) Phase 3.5 as a mandatory sprint-close gate.

---

## Non-negotiables

1. **`snyk` is installed or CI bakes it in.** When `snyk` is not on `PATH`, stop and surface install instructions (see [§ Failure modes](#failure-modes)). Never silently proceed with an empty result.
2. **Always use `--json` for machine-readable output.** The human-readable `snyk test` output also runs for the report, but the JSON file drives triage.
3. **Authenticate before scanning.** `snyk test` requires either `snyk auth` (interactive) or `SNYK_TOKEN` in the environment. If neither is present, surface the auth requirement rather than failing silently.
4. **Classify every vulnerability.** Every Snyk finding gets exactly one severity bucket from the [§ Severity classification table](#severity-classification-table). Ambiguous or missing metadata defaults to the **higher** bucket (defensive default).
5. **Separate new-in-sprint from pre-existing.** The diff tells us which packages were added or upgraded this sprint. Findings in new/upgraded packages are `introduced_in_sprint: true`; findings in packages that were unchanged are `introduced_in_sprint: false`. This drives the `proposed_disposition` — new-in-sprint vulnerabilities get auto-fix routing; pre-existing ones surface to the user for backlog-or-accept decisions.
6. **Never auto-fix in this skill.** This skill only runs, parses, and triages. Remediation (dependency upgrades, removals, or resolution overrides) is handled by the parent skill via Engineer subagent.

---

## Inputs

| Input | Source |
|-------|--------|
| Scope | `wu` (per-WU, triggered by dep changes) or `sprint` (end-of-sprint full sweep) |
| `{WU-id}` / `{S-NN}` | For labelling the triage report |
| Changed packages | From the WU diff: `git diff --name-only <merge-base>..HEAD` filtering to `package.json` and `pnpm-lock.yaml`; resolved to a `Set<packageName@version>` of added/upgraded entries |
| `SNYK_TOKEN` | From the environment (`.env` or CI). If missing, surface auth instructions. |
| Snyk project name (optional) | Defaults to the `name` field in `package.json`. |

---

## Outputs

1. **Triage table** (markdown) — one row per vulnerability with severity, CVE/CWE IDs, package, fix availability, and proposed disposition.
2. **Raw JSON capture** at `docs/features/{slug}/security-review/{WU-id-or-S-NN}-snyk.json` — the verbatim `snyk test --json` output (audit trail).
3. **Counts summary** — `{critical, high, medium, low}` integers, split by `introduced_in_sprint` flag.
4. **`pnpm-lock.yaml` diff excerpt** — the packages added/upgraded this sprint (used to set `introduced_in_sprint`).

---

## Steps

### Step 1 — Verify prerequisites

```bash
# Check Snyk is installed
if ! command -v snyk >/dev/null 2>&1; then
  echo "[snyk-scan] snyk not found — see Failure modes" >&2
  exit 127
fi

# Check auth
if ! snyk whoami >/dev/null 2>&1; then
  echo "[snyk-scan] not authenticated — run: snyk auth  or set SNYK_TOKEN" >&2
  exit 1
fi
```

If either check fails, stop immediately. Return `{"error": "snyk_not_installed | snyk_not_authenticated", "install_hint": "..."}` to the parent skill.

### Step 2 — Identify changed packages

Parse `git diff <merge-base>..HEAD -- package.json pnpm-lock.yaml` to build the set of packages that were **added** or **upgraded** this sprint:

```bash
# Extract package name@version pairs from the diff's + lines in pnpm-lock.yaml
git diff <merge-base>..HEAD -- pnpm-lock.yaml \
  | grep '^+' \
  | grep -E '^[+]{1,1}[a-z@]' \
  | sed 's/^+//' \
  > /tmp/snyk-new-packages.txt
```

For `scope: sprint`, union the changed-packages lists from every `complete` WU in the sprint (read their per-WU security review reports' §Snyk section if already run, or re-derive from the sprint-tip diff).

If `pnpm-lock.yaml` is unchanged (no new packages), the `introduced_in_sprint` set is empty — every finding is pre-existing. The Snyk scan still runs (to establish the sprint baseline), but dispositions shift toward `surface_only` / `defer_to_backlog`.

### Step 3 — Run Snyk

```bash
# Run from the repo root
mkdir -p docs/features/{slug}/security-review

# Human-readable record
snyk test --all-projects 2>&1 \
  | tee /tmp/snyk-{WU-id-or-S-NN}-text.log

# Machine-readable JSON capture
snyk test --all-projects --json \
  > docs/features/{slug}/security-review/{WU-id-or-S-NN}-snyk.json 2>&1
```

Notes:
- `--all-projects` picks up all `package.json` manifests in a monorepo. For a single-package repo, `--all-projects` is equivalent to no flag. 8figure is currently a monorepo-style workspace so always use `--all-projects`.
- For sprint scope, add `--severity-threshold=low` to ensure every severity class appears in the JSON (do not use `--severity-threshold=critical` — that silently drops lower findings that the user needs to triage).
- Snyk exit codes: `0` = no vulnerabilities; `1` = vulnerabilities found; `2` = Snyk error; `3` = unsupported project. All are expected and handled (do not use `set -e` — capture the exit code explicitly and continue to parse).

### Step 4 — Parse the JSON

Each Snyk vulnerability record (`vulnerabilities[]` under each tested project) contains:

```jsonc
{
  "id": "SNYK-JS-LODASH-1234567",         // Snyk ID
  "title": "Prototype Pollution",
  "CVSSv3": "7.2",
  "severity": "high",                      // critical | high | medium | low
  "packageName": "lodash",
  "version": "4.17.15",
  "fixedIn": ["4.17.21"],                  // when upgradePath is available
  "isUpgradable": true,
  "isPatchable": false,
  "isIgnored": false,
  "identifiers": { "CVE": ["CVE-2019-10744"], "CWE": ["CWE-400"] },
  "from": ["app@1.0.0", "some-dep@2.0.0", "lodash@4.17.15"],  // dependency chain
  "upgradePath": [false, "some-dep@2.1.0", "lodash@4.17.21"]
}
```

Normalise into:

```json
{
  "snyk_id": "SNYK-JS-LODASH-1234567",
  "cve": ["CVE-2019-10744"],
  "cwe": ["CWE-400"],
  "title": "Prototype Pollution",
  "package_name": "lodash",
  "installed_version": "4.17.15",
  "fixed_in": ["4.17.21"],
  "is_upgradable": true,
  "is_patchable": false,
  "dependency_chain": "app → some-dep@2.0.0 → lodash@4.17.15",
  "snyk_severity": "high",
  "cvss_v3": 7.2,
  "introduced_in_sprint": true,
  "proposed_disposition": "auto_fix"
}
```

`introduced_in_sprint` is `true` when `package_name` (at any version) appears in the changed-packages set from Step 2 OR when the top-level dependency that pulls it in (`from[1]`) was added/upgraded this sprint (transitive vulnerability introduced by a sprint dep).

### Step 5 — Classify by severity

Apply the table below. The first matching row wins.

#### Severity classification table

| Severity | Classification rule (first match wins) | Proposed disposition |
|----------|----------------------------------------|----------------------|
| **Critical** | `snyk_severity: "critical"` AND `introduced_in_sprint: true` AND `is_upgradable OR is_patchable` | `auto_fix` — Engineer subagent upgrades the dep |
| **Critical** | `snyk_severity: "critical"` AND `introduced_in_sprint: true` AND NOT `is_upgradable` AND NOT `is_patchable` | `escalate_pm` — no fix available; PM decides (remove dep, replace, accept) |
| **Critical** | `snyk_severity: "critical"` AND `introduced_in_sprint: false` | `ask_user` — pre-existing Critical; strong recommendation to fix, but user owns the policy call (the register will record a `decisions[]` entry regardless of their choice) |
| **High** | `snyk_severity: "high"` AND `introduced_in_sprint: true` AND `is_upgradable OR is_patchable` | `auto_fix` |
| **High** | `snyk_severity: "high"` AND `introduced_in_sprint: true` AND NOT fixable | `ask_user` |
| **High** | `snyk_severity: "high"` AND `introduced_in_sprint: false` | `ask_user` |
| **Medium** | `snyk_severity: "medium"` (any) | `ask_user` |
| **Low** | `snyk_severity: "low"` (any) | `surface_only` (no gate; logged in report) |

**Defensive defaults.** `snyk_severity` missing → treat as `high`. `is_upgradable` missing → treat as `false`. CVSS ≥ 9.0 with `snyk_severity: "high"` → promote to `Critical` (CVSS trumps Snyk's own label when the score is objectively critical).

**`isIgnored: true` findings.** Log them in the triage table with disposition `ignored_by_snyk_policy`. Do not suppress them — they must appear in the report so the user knows the `.snyk` policy file is hiding findings.

### Step 6 — Build the triage table

```markdown
| ID | Severity | Snyk ID | Package | Installed | Fixed in | Dep chain | New in sprint? | Proposed |
|----|----------|---------|---------|-----------|----------|-----------|----------------|----------|
| V-01 | Critical | SNYK-JS-… | lodash | 4.17.15 | 4.17.21 | app→some-dep→lodash | yes | auto_fix |
| V-02 | Medium | SNYK-JS-… | axios | 0.27.2 | 1.6.0 | app→axios | no | ask_user |
```

### Step 7 — Emit the counts summary

```json
{
  "scope": "sprint",
  "subject_id": "{S-NN}",
  "snyk_exit_code": 1,
  "counts": {
    "critical": {"new_in_sprint": 1, "pre_existing": 0},
    "high":     {"new_in_sprint": 0, "pre_existing": 2},
    "medium":   {"new_in_sprint": 1, "pre_existing": 3},
    "low":      {"new_in_sprint": 0, "pre_existing": 4}
  },
  "auto_fix_candidates": ["V-01"],
  "escalate_pm_candidates": [],
  "ask_user_candidates": ["V-02", "V-03", "V-04", "V-05", "V-06"],
  "json_capture_path": "docs/features/{slug}/security-review/{S-NN}-snyk.json"
}
```

---

## Remediation types (for the parent skill's Engineer subagent)

When the parent skill spawns an Engineer subagent to apply `auto_fix` patches, the subagent uses one of these remediation types depending on what Snyk reports:

| Remediation type | When | pnpm command |
|-----------------|------|-------------|
| **Direct upgrade** | `isUpgradable: true` AND the vulnerable package is a direct dependency | `pnpm update {package_name}@{fixed_in[0]}` |
| **Transitive-only upgrade** | `isUpgradable: true` AND the vulnerable package is a transitive dep (the `upgradePath` names a different direct dep to upgrade) | `pnpm update {upgradePath[1]}` |
| **Patch** | `isPatchable: true` AND `isUpgradable: false` | `snyk protect` (Snyk patches) |
| **Replace** | Neither upgradable nor patchable | Engineer subagent must propose an alternative package. Requires PM sign-off before applying (`escalate_pm`). |

After any dependency change the Engineer subagent MUST:
1. `pnpm install` (rebuild the lockfile)
2. `pnpm lint && pnpm typecheck`
3. Re-run the WU's / sprint's `verifier_command`
4. Re-run `snyk test --json` to confirm the CVE count dropped

---

## Failure modes

| Symptom | What this skill does |
|---------|---------------------|
| `snyk` not found on PATH | Stop. Return `{"error": "snyk_not_installed", "install_hint": "brew install snyk  # macOS  ||  npm install -g snyk  # cross-platform  ||  bake into CI image"}`. Parent routes `next_action.owner: "PM"` for a sprint-setup task. |
| Not authenticated (`snyk whoami` fails) | Stop. Return `{"error": "snyk_not_authenticated", "auth_hint": "snyk auth  # interactive  ||  export SNYK_TOKEN=<token>  # CI/env-based"}`. |
| Snyk error exit code 2 | Stop. Capture stderr in a `.error.txt` sibling of the JSON capture path. |
| Snyk `--all-projects` unsupported (exit code 3) | Retry without `--all-projects`; log the fallback in the report. |
| Empty changed-packages set (no `pnpm-lock.yaml` diff) | All findings are pre-existing. Return the scan results with every record marked `introduced_in_sprint: false`. Parent skill proceeds to `ask_user` flow only. |
| JSON parse failure | Stop. Surface the raw log at `/tmp/snyk-{id}-text.log` and the parse error to the parent. |
| `.snyk` policy file present and hiding findings | Log hidden finding count in the report's "Coverage limitations" section. Do not treat the policy file as authoritative — surface the hidden finding count to the user so they can review the ignore rationale. |

---

## See also

- [`../autonomous-wu-security-review/SKILL.md`](../autonomous-wu-security-review/SKILL.md) — calls this skill when `package.json` / `pnpm-lock.yaml` is in the WU diff.
- [`../autonomous-sprint-security-review/SKILL.md`](../autonomous-sprint-security-review/SKILL.md) — calls this skill as Phase 3.5 at every sprint close.
- [`../semgrep-scan-and-triage/SKILL.md`](../semgrep-scan-and-triage/SKILL.md) — the SAST counterpart (custom-rule code scanning, not dependency CVEs).
- [`../dependency-review/SKILL.md`](../dependency-review/SKILL.md) — the lightweight manual review skill; Snyk is its automated complement.
- Snyk CLI docs: <https://docs.snyk.io/snyk-cli/>
