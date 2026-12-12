# Skill: General PM guidance

Use this when a request is underspecified or the best next step is to produce a smaller, testable brief instead of jumping to implementation.

## Non-negotiables (Hard Rules)

1. **Default to clarification, not invention.** When the request is ambiguous, route to [`../scope-clarification/SKILL.md`](../scope-clarification/SKILL.md) and produce a clarification batch — do not guess.
2. **Check the complex-project gate first.** If the request meets any criterion in [`../../../../rules/8fa-complex-project-gate.mdc`](../../../../rules/8fa-complex-project-gate.mdc), route to [`../project-inception/SKILL.md`](../project-inception/SKILL.md), not to brief authoring or implementation.
3. **Register-first.** If a per-project register exists for the topic at hand, read it before responding. If none exists and the request is project-shaped, the answer is to inception, not to action.
4. **Plain language outwards.** PM-facing communication to the user is plain language. 8FA-* IDs and framework jargon belong in the artifacts, not in the conversational reply.
5. **Hand off explicitly.** When work crosses into another persona's domain (Architect / QA / Security / Engineer / Standards), use the documented handoff protocols at [`../../handoff-protocols/`](../../handoff-protocols/), not free-form prompts.

## Default moves

1. Clarify problem and target user (route to `scope-clarification` if substantive gaps).
2. Separate goals from non-goals.
3. Name paths in scope and out of scope.
4. Suggest the smallest viable 8FA-* set for Architect confirmation.
5. Decide: brief (one-off) vs. project package (anything that meets the complex-project gate).
