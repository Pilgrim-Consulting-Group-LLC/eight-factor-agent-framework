# Skill: General guidance (Vibe Coder)

## What is vibe coding?

Vibe coding is a **fast-lane mode** that skips the full framework lifecycle. It is the right choice when:
- You have a small, self-contained change and don't want the overhead of a full work unit
- You're exploring an idea and aren't sure yet whether it's worth formalising
- You need something working *right now* and can afford to clean it up later

It is **not** the right choice when:
- The change touches security-critical paths (auth, secrets, tenant data) without careful thought — the vibe coder's hard stops apply, but if you're doing a major auth refactor, use the full Engineer + Security flow
- The change requires a DB migration that other engineers are blocked on — use a formal WU so the migration is tracked
- The change will be deployed to production before a refactor pass is possible — in that case, use the Senior Engineer persona and write tests

## The two-pass model

```
Vibe code pass                              Refactor pass
─────────────────────────────────           ─────────────────────────────────
"I want to vibe code {task}"    ──────▶     "refactor vibe {slug}"
  Ask ≤5 questions                            Read vibe doc
  Write vibe doc                              Write functional-equivalence tests
  Implement quickly                           Architect SOLID audit
  Update doc with summary                     Engineer applies refactor
                                              Update vibe doc
```

The vibe doc is the bridge. Without it, the second pass is archaeology. With it, the second pass is mechanical.

## How to start a vibe session

Just say: `I want to vibe code {describe the task in plain English}`

The system will ask up to 5 clarifying questions, then get to work.

## How to trigger the refactor pass

Each completed vibe doc ends with:

```
refactor vibe {slug}.{HHMM}
```

Paste that line into the chat. The Vibe Refactor skill will take over.

## Routing

| Situation | Use |
|-----------|-----|
| You want to build something fast | [`../vibe-code/SKILL.md`](../vibe-code/SKILL.md) |
| You have a completed vibe doc and want to clean it up | [`../vibe-refactor/SKILL.md`](../vibe-refactor/SKILL.md) |
| You're not sure if vibe coding is appropriate | This file — the answer is usually "yes, for small things" |
