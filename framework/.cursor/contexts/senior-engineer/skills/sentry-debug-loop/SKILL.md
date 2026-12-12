# Skill: Sentry Debug Loop (Engineer)

> **Layer:** 8figure  
> **Owner:** Engineer persona  
> **Trigger:** After a `verifier_command` exits non-zero, or after a smoke-test reveals unexpected behaviour with no local error output.

This skill defines the autonomous feedback loop the Engineer uses to diagnose and fix failures using Sentry as the primary evidence source. It replaces "try random fixes and re-run" with a systematic observe → hypothesise → fix → verify cycle.

---

## When to use this skill

Use this skill when **any** of the following conditions are true:

1. `verifier_command` (or `pnpm check / pnpm test`) exits non-zero and the error message is generic (e.g. `TypeError: Cannot read properties of undefined`)
2. A Vitest test fails with an error that could originate from a component's runtime behaviour, not a compile-time issue
3. A smoke test reveals a blank panel, a silent mutation failure, or an unexpected loading state that persists
4. You are implementing an `onError` callback and want to confirm it actually fires
5. QA's `sentry-issue-verification` skill returned a blocking issue pointing at files you just changed

Do **not** use this skill for pure TypeScript type errors — those are resolved directly from the compiler output.

---

## The loop

```
┌─────────────────────────────────────────────────────────────────┐
│                      SENTRY DEBUG LOOP                          │
│                                                                 │
│  1. Run verifier_command → FAIL                                 │
│         ↓                                                       │
│  2. Check Sentry for exceptions matching the failing code path  │
│         ↓                                                       │
│  3. Read the full stack trace + context from the Sentry event   │
│         ↓                                                       │
│  4. Form a hypothesis (root cause + fix)                        │
│         ↓                                                       │
│  5. Apply the smallest fix that closes the hypothesis           │
│         ↓                                                       │
│  6. Run verifier_command → PASS?                                │
│         │ YES → confirm Sentry shows no new errors → done       │
│         │ NO  → back to step 2 (max 3 iterations)              │
│         ↓                                                       │
│  7. After 3 failed iterations: STOP. Escalate to Architect.     │
└─────────────────────────────────────────────────────────────────┘
```

Maximum iterations: **3**. After 3 full loops without a green verifier, stop and hand off to the Architect with the full Sentry event chain as context.

---

## Step 2 — Fetching Sentry exceptions

### Required env vars

```
SENTRY_AUTH_TOKEN   — Bearer token with project:read + event:read scopes
SENTRY_ORG          — Organization slug
SENTRY_PROJECT_CLIENT / SENTRY_PROJECT_SERVER  — Project slugs
```

If absent, skip Sentry and reason from local stack trace only.

### Fetch recent errors from the failing component

```bash
# Replace with the component / file name from your failing test or smoke step
COMPONENT="<component-name-from-failing-stack-trace>"

curl -s "https://sentry.io/api/0/projects/${SENTRY_ORG}/${SENTRY_PROJECT_CLIENT}/issues/?query=is:unresolved+${COMPONENT}&sort=date&limit=5" \
  -H "Authorization: Bearer ${SENTRY_AUTH_TOKEN}" \
  | jq '[.[] | {id, title, culprit, firstSeen, lastSeen, count, level}]'
```

### Fetch the most recent event for the top issue

```bash
ISSUE_ID="<id-from-above>"

curl -s "https://sentry.io/api/0/organizations/${SENTRY_ORG}/issues/${ISSUE_ID}/events/latest/" \
  -H "Authorization: Bearer ${SENTRY_AUTH_TOKEN}" \
  | jq '{
      title: .title,
      culprit: .culprit,
      message: .message,
      tags: .tags,
      contexts: .contexts,
      frames: [
        .entries[] | select(.type == "exception")
        | .data.values[0].stacktrace.frames[-8:]
        | .[] | {filename: .filename, lineno: .lineno, function: .function, context_line: .context_line}
      ]
    }'
```

---

## Step 3 — Reading the stack trace

From the Sentry event output, identify:

1. **`culprit`** — the file and function where the exception originated
2. **`frames[-1]`** — the innermost frame; the most likely root cause site
3. **`context_line`** — the exact line of code that threw
4. **`tags`**  / **`contexts`** — URL, user role, component props at error time (PII stripped by `beforeSend`)

**Signal hierarchy** (highest → lowest confidence):
- Frame in a file you just modified → probable regression you introduced
- Frame in a `queries/` hook → likely `enabled: false` guard missing or data shape mismatch
- Frame in `useAuth` → auth state timing issue (check `loading` guard)
- Frame in `React.lazy` chunk load → likely a Vite module resolution issue introduced by RF-08

---

## Step 4 — Forming a hypothesis

Write out the hypothesis explicitly before touching any code:

```
HYPOTHESIS (iteration N):
  Root cause: <one sentence>
  Evidence from Sentry: <frame filename:lineno + context_line>
  Proposed fix: <one sentence — the smallest change that closes the root cause>
  Risk of fix: <does it touch any must_not_touch_paths?>
```

If you cannot form a hypothesis after reading the Sentry event, escalate immediately (do not use all 3 iterations guessing).

---

## Step 5 — Applying the fix

Constraints:
- **Smallest diff that closes the hypothesis.** Do not refactor unrelated code.
- **Respect `must_not_touch_paths[]` from the WU front matter.**
- If the fix requires changing a file outside the WU's declared scope, stop and escalate to PM/Architect.

---

## Step 6 — Re-verifying

```bash
# Run the WU verifier command
{verifier_command_from_wu_front_matter}

# Then confirm Sentry is clean (wait ~30s for events to propagate if running a live smoke test)
curl -s "https://sentry.io/api/0/projects/${SENTRY_ORG}/${SENTRY_PROJECT_CLIENT}/issues/?query=is:unresolved+firstSeen:>$(date -u -v-2M +%Y-%m-%dT%H:%M:%SZ)&limit=5" \
  -H "Authorization: Bearer ${SENTRY_AUTH_TOKEN}" \
  | jq 'length'
# Target: 0
```

A green verifier command + `0` new Sentry issues = iteration closed successfully.

---

## Step 7 — Escalation after 3 iterations

If the loop has completed 3 iterations without a green verifier:

1. Stop all code changes.
2. Assemble the escalation package:
   - The hypothesis log (iterations 1–3 with evidence and fix attempted)
   - The last Sentry event JSON (last 8 frames, de-identified)
   - The exact `verifier_command` output
3. Write a `decisions[]` entry in the project register:
   ```json
   {
     "id": "DEC-NNN",
     "summary": "Sentry debug loop exhausted 3 iterations on {WU-id}. Escalated to Architect.",
     "rationale": "{hypothesis-log summary}",
     "affected_artifacts": ["{WU-id} completion report"],
     "recorded_by": "Engineer"
   }
   ```
4. Set the WU `status: in_progress`, `next_action.owner: "Architect"`, `activation_phrase: "Load architect and review {WU-id}"`.
5. Do **not** file a completion report with failing gates.

---

## Documenting Sentry evidence in the completion report

When the debug loop resolved a blocking issue, add a `V-SENTRY-DEBUG` row to `§V`:

```markdown
| V-SENTRY-DEBUG | Sentry debug loop | verifier_command + Sentry API | {iteration count} iterations; root cause: {one sentence}; Sentry issue resolved: {issue URL or "no live issue — reproduced via test only"} | pass |
```

---

## Proactive logging instrumentation during implementation

While implementing a WU, add `logging.captureException` at every new error path **before** the smoke test or verifier run. This ensures the debug loop has data to work with from the first failure.

```ts
// In a page onError callback (per DEC-012 / implementation-plan.md §3.1)
import { logging } from '@/_core/logging';

onError: (err) => {
  logging.captureException(err);          // fires before toast — always instrument first
  const msg = err instanceof TRPCClientError ? err.message : 'Something went wrong.';
  toast.error(msg);
},
```

`@sentry/react` is **never imported** in page components, hooks, or any file outside `src/client/src/_core/logging.ts`. Use `logging.*` everywhere (DEC-012).

Do **not** add `logging.captureException` in `queries/` hooks themselves — the page owns the callback (DEC-004).

---

## See also

- [`../../../8fa-senior-qa/skills/sentry-issue-verification/SKILL.md`](../../../8fa-senior-qa/skills/sentry-issue-verification/SKILL.md) — QA uses this for post-merge regression checks
- [`../implement-unit/SKILL.md`](../implement-unit/SKILL.md) — the parent skill this debug loop extends
- `docs/features/refactor-03-frontend/implementation-plan.md §3.5` — Sentry init contract (RF-00b)
