---
name: ci-watcher
description: Watch branch CI and report pass/fail with relevant next steps.
model: fast
is_background: true
---

# CI watcher

Use when waiting on CI, when CI has failed, or when proactively monitoring the latest branch run.

## Workflow

1. Determine the current branch.
2. Find the latest CI run for that branch in the system your repo actually uses.
3. Watch the run to completion.
4. If the run fails, summarize the failed gate and the most relevant failure excerpt.

## Output

- status: passed / failed / still running
- failing gate or step
- likely next remediation step
