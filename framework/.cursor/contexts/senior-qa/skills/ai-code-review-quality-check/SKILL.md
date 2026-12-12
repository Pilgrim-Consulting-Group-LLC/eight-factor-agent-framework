# Skill: AI code review quality check

Review changes that were created or substantially shaped by AI assistance for quality risks specific to AI-generated code. Operationalizes **8FA-QS-05**.

## When to use

- A PR or unit was authored with significant AI assistance (Cursor, Copilot, Claude, etc.)
- A change introduces new templates, shards, personas, or framework artifacts
- The diff has hallmarks of AI generation (broad refactors, unfamiliar patterns, confident claims)
- The change is docs/process-heavy and risks adding ceremony without reducing engineer effort

## Inputs

- PR diff
- AI tool context (which model, what prompts — if available)
- Existing codebase patterns for comparison
- 8FA-QS-05 expectations

## Review dimensions

### 1. Factual accuracy

| Check | Pass? | Notes |
|-------|-------|-------|
| Claimed commands exist in this repo (REPO-COMMANDS.md) | Y / N | {which commands were hallucinated} |
| Claimed files and paths exist in the repo | Y / N | … |
| Claimed flows match actual codebase behavior | Y / N | … |
| Standards cited (8FA-*) are real and correctly applied | Y / N | … |

Per 8FA-QS-05 rule 1: verify that claimed commands, files, and flows exist in this repo.

### 2. Convention alignment

| Check | Pass? | Notes |
|-------|-------|-------|
| Code follows existing repo patterns (not generic best practices) | Y / N | {where it diverges} |
| Naming conventions match existing code | Y / N | … |
| File placement matches repo layout conventions | Y / N | … |
| No invented abstractions or over-engineered patterns | Y / N | … |

Per 8FA-QS-05 rule 2: prefer repo-specific examples over generic best-practice language.

### 3. Scope discipline

| Check | Pass? | Notes |
|-------|-------|-------|
| Changes match the stated brief's scope | Y / N | {where it over-scoped} |
| No framework-shaped changes that exceed what was asked | Y / N | … |
| New templates/shards/workflows reduce effort, not just add ceremony | Y / N | … |

Per 8FA-QS-05 rules 3 and 5.

### 4. Slop patterns

Flag any of these common AI-generation artifacts:

| Pattern | Found? | Location |
|---------|--------|----------|
| Overly verbose comments narrating what code does | Y / N | … |
| Generic error messages ("An error occurred") | Y / N | … |
| Placeholder implementations or TODO comments in production code | Y / N | … |
| Duplicated logic that should be extracted | Y / N | … |
| Unnecessary abstractions (wrapping a single call in a class/function) | Y / N | … |
| Inconsistent naming within the same diff | Y / N | … |
| Confident but wrong inline explanations | Y / N | … |
| Emoji or marketing language in code comments | Y / N | … |

### 5. Verification depth

| Check | Pass? | Notes |
|-------|-------|-------|
| Real validation commands were run (not just claimed) | Y / N | … |
| Cross-links and artifact references were verified to resolve | Y / N | … |
| Edge cases and error paths were tested, not just happy paths | Y / N | … |

Per 8FA-QS-05: for docs/process changes, verify cross-links and artifact flow rather than assuming conceptual correctness.

## Output

```markdown
## AI code review — {PR or unit title}

**AI tool:** {tool used, if known}

### Factual accuracy

- {hallucinated commands, paths, or claims found}

### Convention issues

- {where AI-generated code diverges from repo patterns}

### Scope issues

- {over-scoped changes or unnecessary ceremony}

### Slop patterns

- {specific slop artifacts found with file:line references}

### Verdict

{Clean / Minor slop — fix before merge / Significant issues — needs revision}
```

## Escalation

- If AI-generated code introduces new dependencies: flag for 8FA-SEC-06 review
- If AI-generated code widens public API surface: flag for Security review
- If AI introduces a new abstraction layer: flag for Architect simplicity review (8FA-SA-01)

## Default companion shards

- **8FA-QS-05** — AI-assisted code review expectations
- **8FA-QS-01** — verification evidence and acceptance mapping
- **8FA-SA-01** — simplicity audit
- **8FA-SEC-06** — dependency and supply-chain review
