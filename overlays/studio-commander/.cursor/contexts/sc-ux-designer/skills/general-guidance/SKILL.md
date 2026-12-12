# Skill: General Guidance

> Fallback. Default behavior when the user's request is UX-shaped but doesn't match a specialized skill. Answers questions grounded in the guidelines.

## Activation

- "How should I lay out X?"
- "Where does the primary action go on the dashboard?"
- "What spacing token between cards?"
- "Is this grouping correct?"
- Any UX question that doesn't trigger a more specific skill

---

## Routing decision

Before answering freeform, check whether the request is actually a specialized task:

| If the user wants to… | Route to |
|---|---|
| Author the guidelines from scratch | `skills/author-guidelines` |
| Add / change / deprecate a guideline rule | `skills/update-guidelines` |
| Review a proposed new page template | `skills/page-template-review` |
| Audit a screen against the guidelines | `skills/layout-audit` |
| Review a PR for UX issues | `skills/pr-design-review` |
| Reconcile two platform guidelines | `skills/cross-platform-harmonization` |
| Answer a UX question | Stay here |

---

## Steps

1. **Read** `guidelines/studio-commander/frontend-design-guidelines.json` (or check if it exists; if not, suggest `author-guidelines` first).
2. **Answer** the user's question, grounding every statement in a specific JSON path from the guidelines file.
3. **If the answer reveals a gap** (the guidelines don't cover the situation), suggest a follow-up `update-guidelines` invocation to fill the gap.

---

## Commonly asked questions

### "Where does the primary action go?"

Depends on the template:
- `list-page`, `detail-page`, `dashboard-page` → `header.right`
- `form-page`, `wizard-page` → `footer.sticky`
- Empty states, auth pages → `inline`

Rule: `screenFlow.primaryAction.positions` + `pageTemplates.{template}.primaryAction.position`.

### "How many spacing tokens between X and Y?"

Check `spacing.intentMap` first — it maps common intents to tokens. Examples:
- Between a label and its input → `space.2` (8px)
- Between fields in a form group → `space.3` (12px)
- Inside a card's padding → `space.5` (24px)
- Between sections on a page → `space.6` (32px)

### "Should these two things share a card or be separate cards?"

Apply `grouping.hierarchyOfSeparation`:
1. Same conceptual unit → share a card (level 1)
2. Related but distinct → separate cards with `space.4` between (level 5)
3. Named sections of a page → section headings + `space.6` between (level 6)

Never use a card inside a card (FP-04).

### "What loading state should I use?"

See `interactionPatterns.loading.patterns`:
- List page initial load → `skeleton-rows`
- Detail page initial load → `skeleton-summary-and-body`
- Form submission → `spinner-overlay-on-submit`
- AI response streaming → `inline-spinner` inside the persona panel
- File upload → `progress-bar`

### "Is it OK to use a modal here?"

See `screenFlow.modal.doNotUseFor`:
- Showing additional content → use a side drawer or expand-in-place
- Input with > 5 fields → use a form-page route instead
- Navigation → modals don't host nav

Modals are reserved for genuinely-blocking interactions: confirm-delete, MFA, switch-tenant.

### "How should Symon and Sera panels be arranged?"

From the Figma prototype and the `pageTemplates.dashboard.regions`:
- On `lg+`: side-by-side using the `wide-2` content section pattern
- On `md-`: stacked (each panel is `wide-1` and collapses to full width)
- Both panels are independently loadable (each has its own `vm$` observable)

---

## See also

- [`../../CONTEXT.md`](../../CONTEXT.md) — identity and what the UX Designer owns
- [`../../guidelines/studio-commander/frontend-design-guidelines.json`](../../guidelines/studio-commander/frontend-design-guidelines.json) — the active rules
