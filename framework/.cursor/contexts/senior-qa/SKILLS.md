# QA — Skills registry (8figure)

**Delivery workflows:** see [`../8fa-delivery-workflows/SKILLS.md`](../8fa-delivery-workflows/SKILLS.md) for CI loops, compiler checks, and smoke workflows.

| Skill | Directory | When |
|-------|-----------|------|
| **Autonomous WU verification** | `skills/autonomous-wu-verification` | A completed WU is in `qa_review`. Spawns an Architect subagent for SOLID audit (refactors via Engineer subagent if localised), fills completeness gaps via Engineer subagent, executes the quality plan, writes the verification report, and updates the project register |
| **Autonomous sprint verification** | `skills/autonomous-sprint-verification` | A whole sprint's WUs are in `qa_review`. Loops the per-WU skill in topological order, runs a sprint-level integration re-run, rolls up QO coverage, and advances the sprint state |
| Unit-of-work audit | `skills/unit-of-work-audit` | *Pre-implementation.* Review a unit-of-work file; fill the quality standards matrix; produce QA audit summary |
| PR / completion report review | `skills/pr-completion-report-review` | *Manual / human-in-the-loop counterpart to autonomous-wu-verification.* Review delivered work — diff, completion report, verification evidence — against acceptance criteria |
| Test plan generation | `skills/test-plan-generation` | Turn acceptance criteria into a concrete verification plan |
| Smoke / browser journey review | `skills/smoke-browser-journey-review` | Author or review smoke test cases for user-visible changes (8FA-QS-03); **Studio Commander `tigerrock`:** automated runs + evidence in [`studio-commander-playwright-e2e.md`](studio-commander-playwright-e2e.md) |
| Coverage audit | `skills/coverage-audit` | Assess whether evidence covers the risk surface; structured gap analysis |
| Regression impact analysis | `skills/regression-impact-analysis` | Map a change surface to affected journeys, data flows, and regression risks |
| Performance verification review | `skills/performance-verification-review` | Review performance evidence against 8FA-QS-07 budgets (React client, tRPC procedures, Drizzle / MySQL queries, LLM calls) |
| CI gates review | `skills/ci-gates-review` | Review CI-enforced vs local-only checks, flake signals, and gate sufficiency (8FA-QS-04) |
| Test data and environment review | `skills/test-data-environment-review` | Review data provenance, isolation, cleanup, and fixture conventions (8FA-QS-06) |
| AI code review quality check | `skills/ai-code-review-quality-check` | Review AI-generated code for hallucinations, slop, scope creep, and convention drift (8FA-QS-05) |
| General guidance | `skills/general-guidance` | Fallback QA routing |
