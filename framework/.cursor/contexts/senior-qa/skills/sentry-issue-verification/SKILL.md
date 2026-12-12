# Skill: Sentry Issue Verification

> **Layer:** 8figure  
> **Owner:** QA persona  
> **Trigger:** After any WU or sprint merges to main, or on-demand investigation.

This skill gives QA a programmatic feedback loop into Sentry: fetch recent issues and events via the Sentry REST API, compare against a pre-merge baseline, identify new regressions, and include Sentry evidence rows in the verification report.

---

## Activation

- "QA check Sentry for {WU-id}" / "QA Sentry diff for {WU-id}"  
- "Pull Sentry logs for sprint {S-NN}"  
- Implicit: called from `autonomous-wu-verification` Phase C step V-SENTRY when `sentry_check_required: true`  
- On-demand: whenever a failing `verifier_command` run produces no useful output locally but the WU touches `src/client/src/`

---

## Required environment variables

| Var | Where | Description |
|-----|-------|-------------|
| `SENTRY_AUTH_TOKEN` | `.env` (never committed) | Personal or CI integration token with `project:read` and `event:read` scopes |
| `SENTRY_ORG` | `.env` | Organization slug (e.g. `8figure`) |
| `SENTRY_PROJECT_CLIENT` | `.env` | Client project slug (e.g. `8figure-portal-client`) |
| `SENTRY_PROJECT_SERVER` | `.env` | Server project slug (e.g. `8figure-portal-server`) |

If any of these are absent, skip this skill and note `sentry_check: skipped (no credentials)` in the verification report §C.

---

## Phase 1 — Record baseline

Before any WU implementation begins (or, if missed, use `dateCreated > {merge-commit timestamp}` as a proxy):

```bash
# Fetch most-recent 25 unresolved issues as baseline
curl -s "https://sentry.io/api/0/projects/${SENTRY_ORG}/${SENTRY_PROJECT_CLIENT}/issues/?query=is:unresolved&sort=date&limit=25" \
  -H "Authorization: Bearer ${SENTRY_AUTH_TOKEN}" \
  | jq '[.[] | {id, title, culprit, firstSeen, lastSeen, count}]' \
  > /tmp/sentry-baseline.json
echo "Baseline captured: $(jq length /tmp/sentry-baseline.json) issues"
```

If the WU touches server-side code, run the same command with `$SENTRY_PROJECT_SERVER`.

---

## Phase 2 — Post-merge fetch

After the WU branch merges and the app has run at least one meaningful session (dev server restarted, or a smoke-test run completed):

```bash
# Fetch issues created or updated after a specific timestamp
SINCE=$(git log --format="%cI" -1)   # merge-commit ISO timestamp

curl -s "https://sentry.io/api/0/projects/${SENTRY_ORG}/${SENTRY_PROJECT_CLIENT}/issues/?query=is:unresolved+firstSeen:>${SINCE}&sort=date&limit=25" \
  -H "Authorization: Bearer ${SENTRY_AUTH_TOKEN}" \
  | jq '[.[] | {id, title, culprit, firstSeen, lastSeen, count, level}]' \
  > /tmp/sentry-post-merge.json
echo "Post-merge issues: $(jq length /tmp/sentry-post-merge.json)"
```

---

## Phase 3 — Diff and classify

```bash
# Find issues in post-merge that are NOT in baseline (new fingerprints)
jq --slurpfile baseline /tmp/sentry-baseline.json \
  '[.[] | select(.id as $id | [$baseline[] | .[] | .id] | index($id) == null)]' \
  /tmp/sentry-post-merge.json \
  > /tmp/sentry-new-issues.json

NEW_COUNT=$(jq length /tmp/sentry-new-issues.json)
echo "New issues introduced by this WU: $NEW_COUNT"
jq '.[] | "\(.level) | \(.title) | \(.culprit)"' /tmp/sentry-new-issues.json
```

**Classification:**

| New issue level | Action |
|----------------|--------|
| `fatal` or `error` — culprit points to files touched by this WU | **Blocking** — bounce WU to `in_progress`; include issue URL in verification report §F |
| `error` — culprit in pre-existing code | **Advisory** — note in §F but do not block |
| `warning` or `info` | Note in §F; no blocking action |
| 0 new issues | Record `sentry_check: clean` in §C |

---

## Phase 4 — Fetch event detail (when blocking)

When a blocking issue is found, fetch the most recent event to get the full stack trace:

```bash
ISSUE_ID=$(jq -r '.[0].id' /tmp/sentry-new-issues.json)

curl -s "https://sentry.io/api/0/organizations/${SENTRY_ORG}/issues/${ISSUE_ID}/events/latest/" \
  -H "Authorization: Bearer ${SENTRY_AUTH_TOKEN}" \
  | jq '{
      id: .id,
      title: .title,
      culprit: .culprit,
      platform: .platform,
      stacktrace: .entries[] | select(.type == "exception") | .data.values[0].stacktrace.frames[-5:]
    }' \
  > /tmp/sentry-event-detail.json

cat /tmp/sentry-event-detail.json
```

Include the last 5 stack frames in the verification report §F and in the `decisions[]` entry (if the block results in a register update).

---

## Phase 5 — Include evidence in verification report

Add a `V-SENTRY` row to the verification report `§C — Quality-plan execution`:

```markdown
| V-SENTRY | Sentry regression check | — | sentry-issue-verification skill | 0 new fatal/error issues | [Sentry link if any] | pass / BLOCKING |
```

If the check was skipped: `| V-SENTRY | Sentry regression check | — | skipped (no credentials) | — | — | skipped |`

---

## Integration with `autonomous-wu-verification`

Phase C of `autonomous-wu-verification` should run this skill after V9 (standards-check) when:
- `src/client/src/` files appear in the WU diff, OR
- The WU's `acceptance_ids[]` include any QO-07 objective

The call is:

```
Load skill: .cursor/contexts/8fa-senior-qa/skills/sentry-issue-verification/SKILL.md
Context: WU-id, merge-commit SHA, diff file list
Expected output: V-SENTRY row for §C + any §F findings
```

---

## Helper: Fetch all events for a component (diagnostic mode)

When debugging a specific component that is failing silently:

```bash
# Fetch all events where culprit contains a component name
COMPONENT="SeoDeliverables"

curl -s "https://sentry.io/api/0/projects/${SENTRY_ORG}/${SENTRY_PROJECT_CLIENT}/events/?query=${COMPONENT}&limit=10" \
  -H "Authorization: Bearer ${SENTRY_AUTH_TOKEN}" \
  | jq '[.[] | {id, title, culprit, dateCreated, message}]'
```

---

## See also

- [`../autonomous-wu-verification/SKILL.md`](../autonomous-wu-verification/SKILL.md) — calls this skill from Phase C
- [`../../../8fa-senior-engineer/skills/sentry-debug-loop/SKILL.md`](../../../8fa-senior-engineer/skills/sentry-debug-loop/SKILL.md) — Engineer uses this data for autonomous debugging
