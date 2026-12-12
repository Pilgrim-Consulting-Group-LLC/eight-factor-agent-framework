# Skill: Standards check (local enforcement)

> **Audience:** Engineer (human or AI) about to file a completion report.
> **Purpose:** run the mechanical enforcement layer for `8FA-*` shards locally before declaring a unit complete.

This skill is the bridge between "the standard says X" and "the workflow detects X failing." It is mandated by [`../completion-report/SKILL.md`](../completion-report/SKILL.md) rule #3 and surfaced as row V7 in the [`completion-report.template.md`](../../../../prompts/templates/completion-report.template.md) §V table.

---

## Activation

- Pre-completion-report self-check.
- "run standards check"
- "verify 8FA-* enforcement"
- Step in WU §13.5 Commands (always present once standards-checks ships any real rule).

---

## Steps

1. From the repo root: `bash .cursor/standards-checks/run.sh --changed`.
2. Read the output:
   - **Exit 0, "No rules wired up yet":** the framework's enforcement layer has no rules in this category yet. Note in the completion report's V7 row: "Pass — gate is currently no-op (no rules)." Continue.
   - **Exit 0, normal output:** Pass — paste the OK line as evidence in V7.
   - **Exit 1, ERROR findings:** **Stop.** Each finding is a hard rule violation — fix the code, do not suppress. If you cannot fix (genuinely false positive), file Standards feedback under the originating `8FA-*` shard ID and request a triage from the Standards Process Engineer; mark Outcome `partial` or `blocked`.
   - **Exit 2, runtime error (semgrep missing, config missing):** install semgrep per the runner's instructions. If you cannot install in your environment, mark V7 N-A with the reason and Outcome `partial`.
3. For WARNING findings (do not fail the build): triage. Either fix in this unit or document in the completion report's `## Risks / follow-ups` section with the rule ID.

---

## Hard rules

1. **Never suppress a Semgrep ERROR finding to make the gate green.** If a finding is wrong, fix the rule (via Standards Process Engineer), not the symptom.
2. **Always paste evidence into V7.** Either the runner's "OK" line, the "no rules wired up" banner, or the ERROR output that you fixed.
3. **WARNING findings are not optional.** They are triaged in the completion report; an unbounded list of WARNINGs accumulating across PRs is a sign the rule is wrong or the standard is outdated — file Standards feedback.

---

## Anti-patterns

- ❌ Adding `# nosemgrep` to silence a rule without raising Standards feedback.
- ❌ Marking V7 "Pass" with no evidence when the gate was never actually run.
- ❌ Skipping the gate "because nothing related to my code" — the runner restricts itself to changed files; if no relevant rules exist, output is honest about that.

---

## See also

- [`../../../standards-checks/README.md`](../../../../standards-checks/README.md) — the runner and ruleset layout.
- [`../completion-report/SKILL.md`](../completion-report/SKILL.md) — completion report rules.
- [`../../../8fa-senior-standards-process-engineer/skills/author-a-standards-rule/SKILL.md`](../../../8fa-senior-standards-process-engineer/skills/author-a-standards-rule/SKILL.md) — how to add a new mechanical rule.
