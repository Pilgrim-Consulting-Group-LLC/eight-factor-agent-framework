# 8figure standards-checks

> **Purpose:** convert the **enforcement notes** baked into `8FA-*` shards into automated rules that **fail the build** instead of being aspirational documentation.
>
> **Owner:** Standards Process Engineer (`8fa-senior-standards-process-engineer`).
> **Consumers:** Engineer (runs locally pre-commit), CI, QA (verifies during review).

---

## Why this directory exists

The `8FA-*` standards corpus describes hundreds of rules, but only a fraction can be checked mechanically. Every rule that *can* be auto-enforced lives here. The [`completion-report` skill](../contexts/8fa-senior-engineer/skills/completion-report/SKILL.md) requires running `bash .cursor/standards-checks/run.sh --changed` before a unit can be declared complete, so any rule wired up here automatically gates the engineer's done-criteria.

This is **infrastructure**, not the rules themselves. The rules are populated incrementally by the Standards Process Engineer as part of the [`author-a-standards-rule`](../contexts/8fa-senior-standards-process-engineer/skills/author-a-standards-rule/SKILL.md) workflow.

---

## Layout

```
.cursor/standards-checks/
├── README.md                  ← this file
├── run.sh                     ← one entry point. CI + Engineer use this.
└── semgrep/
    ├── .semgrep.yml           ← top-level config (pulls in rulesets/)
    └── rulesets/
        └── 8fa-sec/           ← rules for 8FA-SEC-* shards
            ├── 8fa-sec-08-no-hardcoded-secrets.yml
            └── fixtures/8fa-sec-08-no-hardcoded-secrets/{pass,fail}/
```

New shard families add a sibling folder (`8fa-fe/`, `8fa-data/`, `8fa-arch/`, …) once their first rule is authored.

---

## Running

| Scope | Command | When |
|-------|---------|------|
| Changed files only (default) | `bash .cursor/standards-checks/run.sh --changed` | Engineer pre-commit-report; included in WU §13.5 |
| Whole repo | `bash .cursor/standards-checks/run.sh --all` | Standards Process Engineer audit; weekly CI |
| Single ruleset | `bash .cursor/standards-checks/run.sh --ruleset 8fa-sec` | Targeted debugging by Architect |

Exit codes:
- `0` — no findings of severity `ERROR`.
- `1` — at least one ERROR finding (build fails).
- `2` — Semgrep / runtime error (build fails).

`WARNING` findings are logged but do not fail the build. They are triaged by the Engineer in the completion report and either fixed or surfaced as Standards feedback.

---

## Author-a-rule workflow (for the Standards Process Engineer)

When a new `8FA-*` shard ships, or when an existing shard's rule proves "aspirational but unenforced":

1. Open (or create) the relevant ruleset folder under `semgrep/rulesets/`.
2. Add a Semgrep rule following the naming convention `<shard-id>-<short-name>` (e.g. `8fa-sec-08-no-hardcoded-secrets`).
3. Set `severity` per the shard:
   - `ERROR` — anti-pattern that should fail the build (e.g. SQL string concatenation, hard-coded secret).
   - `WARNING` — code-smell that warrants reviewer attention but is not auto-blocking.
4. Add a one-liner cross-reference in the originating `8FA-*` shard's `## Enforcement` section pointing back to the rule ID.
5. Update [`STANDARDS-REGISTRY.md`](../contexts/8fa-senior-architect/standards/STANDARDS-REGISTRY.md) — set `enforced: yes` for the rule (or add the column if missing).
6. Run `bash .cursor/standards-checks/run.sh --all` to confirm no false positives across the existing repo.
7. Commit the rule + the shard cross-reference together; reviewer is the Standards Process Engineer.

**Hard rule for new 8FA-* shards:** every new shard must ship with **at least one** mechanically-enforceable rule (Semgrep or grep), or document in the shard's "Enforcement" section why no automated rule is feasible (e.g. requires runtime tracing, or is a process rule rather than a code rule). "We'll add it later" is not an acceptable answer.

---

## Current coverage

| Ruleset | Rule ID | Severity | Scope | What it catches | Pass / fail fixtures |
|---------|---------|----------|-------|-----------------|----------------------|
| `8fa-sec` | `8fa-sec-08-no-hardcoded-secrets-ts` | ERROR | `/src/**` | Long literal strings assigned to secret-named TypeScript variables (`apiKey`, `secret`, `stripeSecret`, etc.) | `semgrep/rulesets/8fa-sec/fixtures/8fa-sec-08-no-hardcoded-secrets/` |
| `8fa-arch` | `8fa-arch-02-r1-no-cross-slice-imports` | ERROR | `/src/server/_modules/**` (new module code only) | TypeScript imports that cross module-slice boundaries — only `ports.ts` is the legal cross-slice surface | `semgrep/rulesets/8fa-arch/fixtures/8fa-arch-02-r1-no-cross-slice-imports/` |
| `8fa-arch` | `8fa-arch-03-r2-no-process-env-in-new-modules` | ERROR | `/src/server/_modules/**`, `/src/server/composition/**` (new code only) | Direct `process.env.X` access bypassing the typed ENV loader | `semgrep/rulesets/8fa-arch/fixtures/8fa-arch-03-r1-loc-ceiling/` |
| `8fa-obs` | `8fa-obs-01-r1-no-console-in-refactor-code` | ERROR | `/src/server/_core/**` (new files only — legacy files excluded), `_modules/**`, `composition/**` | `console.*` calls that bypass `LoggerPort` and `redact.ts` | `semgrep/rulesets/8fa-obs/fixtures/8fa-obs-01-r1-no-console-in-core/` |

**Scope policy:** Rules for `8fa-arch` and `8fa-obs` apply only to code created by the Foundation refactor project (`_modules/`, `composition/`, new `_core/` files). Pre-refactor `_core/` legacy files (16 files) are explicitly excluded until their own migration WU runs. Remove a file from the exclude list in `8fa-obs-01-r1-no-console-in-core.yml` once it has been migrated to use `LoggerPort`.

Each rule ships pass and fail fixtures the framework eval harness (`.cursor/framework-evals/run-evals.sh`) replays on every CI run. New rules MUST follow the same pattern: rule + pass fixture + fail fixture + cross-link from the originating 8FA-* shard.

Track coverage in [`STANDARDS-REGISTRY.md`](../contexts/8fa-senior-architect/standards/STANDARDS-REGISTRY.md) under the `enforced` column.

---

## Failure mode handling

- **Semgrep not installed locally:** `run.sh` detects and prints install instructions; exits `2` (build fails). CI image must have `semgrep` baked in.
- **Only placeholder files present:** `run.sh` exits `0` with a banner reminding the user that no rules are wired up yet. This keeps the skeleton non-blocking until rules are authored.
- **A rule produces unexpected matches:** Engineer files Standards feedback referencing the rule ID; Standards Process Engineer triages within one sprint.
