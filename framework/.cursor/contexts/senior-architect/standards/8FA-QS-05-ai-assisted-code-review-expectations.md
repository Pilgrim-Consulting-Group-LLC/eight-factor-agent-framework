# 8FA-QS-05 — AI-assisted code review expectations

**Applies to:** changes created or substantially shaped by AI assistance, including framework/docs work and application code.

## Intent

AI assistance can speed delivery, but it increases the risk of:

- invented conventions
- shallow verification
- misplaced abstractions
- confident but wrong explanations of repo behavior

## Review expectations

1. Verify that claimed commands, files, and flows exist in this repo.
2. Prefer repo-specific examples over generic best-practice language.
3. Check for over-scoped or framework-shaped changes that exceed the stated brief.
4. Confirm that standards cited are the ones actually relevant to the touched paths.
5. When a change introduces a new template, shard, persona, or workflow step, ask whether it reduces engineer effort or only increases framework ceremony.

## Verification expectations

- Run or document the real validation commands for the touched stack.
- For docs/process changes, verify cross-links and artifact flow rather than assuming conceptual correctness is enough.
- Use **8FA-SA-01** when a framework change risks adding complexity for its own sake.

## Companions

- **8FA-QS-01** — evidence and acceptance coverage
- **8FA-SA-01** — simplicity audit
- **8FA-SEC-06** — dependency and supply-chain review when AI introduces new packages or integrations
