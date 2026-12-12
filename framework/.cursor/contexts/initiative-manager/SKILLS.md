# Initiative Manager — Skills registry

| Skill | Directory | When |
|-------|-----------|------|
| **orient** | `skills/orient` | On every activation. Reads `master-register.json`, outputs status table, lists eligible next subprojects, surfaces any blockers. |
| **launch-subproject** | `skills/launch-subproject` | When the user says "start SP-NN", "work on {slug}", or "next subproject". Spawns a PM subagent for one subproject. Respects HITL vs autonomous mode. |
| **autonomous-run** | `skills/autonomous-run` | When the user says "go autonomous", "run the initiative", "run all", "run autonomously". Collects all upfront questions, then drives all pending subprojects wave-by-wave without further HITL, ending with a mandatory QA checklist step. |

## Skill selection

| Situation | Skill |
|---|---|
| First activation / "where are we?" / "status" / "what's next?" | **orient** |
| User names a specific subproject to start or continue | **launch-subproject** |
| User says go autonomous or run all | **autonomous-run** |
| Unclear which subproject is next | **orient** → re-evaluate |
| A PM subagent returns blocked | **orient** → surface blocker → HITL: ask user; Autonomous: log decision + skip to next eligible |

## Mode detection (both skills honour it)

```
if message contains any of:
    "autonomous" | "go autonomous" | "run autonomously" | "best judgement" |
    "best judgment" | "skip HITL" | "no checkpoints" | "run all"
→ mode = AUTONOMOUS

else:
→ mode = HITL
```

Mode is set once at activation and carried through all subsequent skill invocations in the session.
A user may switch from HITL → AUTONOMOUS mid-session by saying "switch to autonomous" or equivalent.
Switching from AUTONOMOUS → HITL mid-run requires an explicit "pause and ask me" instruction.
