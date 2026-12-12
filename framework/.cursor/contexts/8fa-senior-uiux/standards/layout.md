# 8FA-UX Layout (UX-05..UX-08)

> Layer: Generic / domain-agnostic
> Owner: 8fa-senior-uiux
> Version: 1.0
> Bindings: see `.cursor/domains/<active>/ui/BINDINGS.md`

These rules govern the **structural composition** of a screen — page container, spacing, alignment, and sectioning. They are not as bright-line as the hard constraints (UX-01..04); they involve composition judgment. But within the persona, they are still binding.

---

## 8FA-UX-05 — Page container pattern

**Rule.** Every screen's primary content region MUST be wrapped in a **page container** that provides:

- Consistent surface treatment (background, border, radius, shadow).
- Consistent inset padding from the surface edge.
- A predictable maximum width or full-bleed setting (one or the other; not "whatever happens").

The container's visual properties MUST resolve to tokens (per UX-04).

A screen MAY contain multiple page containers (e.g. dashboard with KPI cards + alert card + actions card), but every container MUST follow the same pattern. Mixing container styles in a single screen is forbidden.

**Forbidden.**
- Raw content rendered against the body background with no container.
- Container styles defined inline in the component's `.scss` from scratch.
- Different container styles for different sections of the same screen.

**Rationale.** The container is the visual frame the user uses to parse "what is one thing on this page." Inconsistent container treatment produces a screen that reads as a collage rather than a composed surface.

**Bindings.**
- `card_surface_mixin` OR `card_surface_class` — the canonical mixin/class that provides the container treatment.
- `card_max_width` — if there is a max-width convention.
- `card_padding_token` — the token used for inset padding.

**Verification.** Each top-level content block in the template uses the canonical container mixin/class. No bespoke container `<div>` with hand-rolled styles.

---

## 8FA-UX-06 — Spacing scale fidelity

**Rule.** All margin, padding, and gap values MUST come from the **spacing scale** defined in the active domain overlay's token map.

Common scales are 4-based (4, 8, 12, 16, 20, 24, 32, 40, 48, 64) or 8-based (8, 16, 24, 32, 48, 64). The scale is fixed by the domain overlay; the persona does not choose.

**Forbidden.**
- `padding: 13px;` or any other off-scale value.
- `margin: 1.5em;` (not on the scale).
- `gap: 18px;` (not on the scale, even though close to 16).

**Allowed.**
- `padding: var(--<spacing-token>);`
- `gap: var(--<spacing-token>);`
- `margin: 0;`, `padding: 0;`, `auto`.

**Rationale.** Off-scale values look "almost right" and accumulate into visual noise across a hundred screens. The scale exists to make density predictable.

**Mechanical enforcement.** Stylelint rule: any `padding`, `margin`, `gap`, `top`, `right`, `bottom`, `left`, `inset` value that is not `0`, `auto`, `100%`, or a token reference is an error.

**Bindings.**
- `spacing_tokens` — list of legal spacing token names with their pixel equivalents.

**Verification.** Stylelint passes on the file. Manual review confirms grep for `\b\d+px\b` in the screen's SCSS yields zero matches outside legitimate non-spacing contexts.

---

## 8FA-UX-07 — Field grouping & alignment

**Rule.** Form fields that are **semantically related** MUST be grouped horizontally on a single row at desktop breakpoints. Below the mobile breakpoint, all field groups collapse to single-column.

**Semantically related** means fields that are read or filled together as a single mental unit. Standard cases:

| Group | Fields |
|---|---|
| Name | First name, Middle name (optional), Last name |
| Address line | Address line 1, Address line 2 |
| City/State/ZIP | City, State/Province, Postal code |
| Phone | Country code, Phone number, Extension |
| Date range | Start date, End date |
| Money + currency | Amount, Currency code |
| Dimensions | Length, Width, Height |

A row MUST use the active domain overlay's `form_row_mixin` or class. Each field within a row sets a `min-width` so the row wraps gracefully on narrow viewports rather than overflowing.

**Forbidden.**
- Stacking semantically related fields vertically when they would fit horizontally at the target breakpoint.
- Custom flex containers re-implementing what `form_row_mixin` already does.
- Fixed widths that prevent graceful wrapping below the mobile breakpoint.

**Allowed exception.** Dense data-entry forms (>15 fields, e.g. an admin record edit) MAY use a multi-column grid (typically 2- or 3-column at desktop) instead of horizontal grouping per row. Document the exception inline (`// 8FA-UX-07 exception: dense data-entry`).

**Rationale.** Vertical-only forms triple the user's scan distance for no benefit. Horizontal grouping is also the strongest visual signal that two fields are conceptually one input.

**Mechanical enforcement.** None — this is composition judgment. Reviewer-enforced.

**Bindings.**
- `form_row_mixin` — e.g. `sc-form-row` (Studio Commander).
- `form_row_min_width` — typical floor for child fields, e.g. `200px` or a token.
- `mobile_breakpoint` — the breakpoint at which forms collapse to single column.

**Verification.** Reviewer scans the rendered form at desktop, mobile, and one in-between breakpoint. Related fields share a row at desktop. All fields collapse to single column at mobile.

---

## 8FA-UX-08 — Logical sectioning

**Rule.** A screen with more than **8 form fields** OR more than **2 distinct concerns** MUST organize its content into named sections. Each section MUST have a visible heading.

**Section primitives (in priority order):**

1. **Fieldset with legend** (`<p-fieldset legend="...">` or equivalent semantic primitive). This is the preferred pattern because it maps to native form semantics and assistive tech.
2. **Card section** — a sub-region of a card with a heading element (`<h2>` or `<h3>` per heading hierarchy).
3. **Tab group** — when sections are mutually exclusive views of the same record (e.g. "Details" / "History" / "Permissions").

**Forbidden.**
- A 20-field form rendered as one undifferentiated list.
- Section headings styled as paragraphs (must be heading elements for a11y).
- Tab groups used to hide required fields out of view (accessibility regression).

**Heading hierarchy.** The screen's primary heading is `<h1>` (typically the screen title). Section headings are `<h2>`. Sub-sections within a section are `<h3>`. Skipping levels is forbidden (`<h1>` then `<h3>`).

**Rationale.** Sectioning is what makes a long form scannable. Without it, users mentally re-parse the entire form on every focus change.

**Mechanical enforcement.** None for the sectioning decision (judgment). Lint rule for heading hierarchy (a11y lint catches level-skipping).

**Bindings.**
- `fieldset_primitive` — e.g. `<p-fieldset>` (PrimeNG).
- `card_section_class` — e.g. `.sc-card-section`.
- `tab_primitive` — e.g. `<p-tabView>` (PrimeNG).

**Verification.** Reviewer confirms: heading hierarchy is consecutive; each section name is meaningful (not "Section 1"); related fields are co-located within a single section.
