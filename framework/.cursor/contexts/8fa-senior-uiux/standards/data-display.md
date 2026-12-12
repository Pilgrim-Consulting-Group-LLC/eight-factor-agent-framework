# 8FA-UX Data Display (UX-13..UX-16)

> Layer: Generic / domain-agnostic
> Owner: 8fa-senior-uiux
> Version: 1.0
> Bindings: see `.cursor/domains/<active>/ui/BINDINGS.md`

These rules govern how data is rendered in tables, badges, empty states, and async states.

---

## 8FA-UX-13 — Table primitive contract

**Rule.** Tabular data MUST be rendered through the **canonical table primitive** specified by the active domain overlay. Hand-rolled `<table>` markup is forbidden in screen code.

**Required column behaviors:**

- Each column MUST have a `min-width` (sourced from the spacing/sizing scale, never literal px outside the scale).
- Each sortable column MUST have a visible sort indicator and keyboard-operable sort toggle.
- Each filterable column MUST surface its filter via the table primitive's filter API.
- Action columns (containing buttons, links, menus) MUST be the rightmost column AND MUST be right-aligned.
- Status/badge columns SHOULD be near the left, but never the leftmost (the leftmost column is reserved for the row's identifier or primary handle).

**Forbidden.**
- Raw `<table>` / `<tr>` / `<td>` for data display.
- Action columns in the middle of the data columns.
- Tables with no `min-width` on columns (causes column collapse on narrow viewports).
- Per-row inline-style overrides for column alignment.

**Mobile behavior.** Below the active domain's mobile breakpoint, tables MUST either:

(a) horizontally scroll with a sticky leftmost column (preferred for data-dense tables), OR

(b) reflow to a card-list pattern (preferred for tables with ≤4 visible columns).

The choice is per-screen and is recorded in the WU brief.

**Rationale.** Raw tables drift visually within weeks. The primitive carries pagination, virtualization, sort, filter, and a11y plumbing. Re-implementing those is a maintenance trap.

**Mechanical enforcement.** Forbidden-element rule for `<table>` in screen templates. Allow-list for raw tables only in skill examples and stub fixtures.

**Bindings.**
- `table_primitive` — e.g. `<p-table>` (PrimeNG).
- `table_primitive_module` — import path.
- `table_min_column_width_token` — default min-width.

**Verification.** Reviewer confirms: no raw table elements, every column has min-width, action columns are rightmost and right-aligned, mobile behavior matches the WU brief.

---

## 8FA-UX-14 — Status, badge, and semantic color use

**Rule.** Status indicators (badges, pills, chips, tag dots) MUST resolve to **semantic color tokens**: success, warning, critical, info, neutral. Specific hex/rgb values are forbidden (per UX-04, but called out separately here because status is the most common violation site).

**Semantic color contract:**

| Token role | Used for | Forbidden uses |
|---|---|---|
| `success` | Completed, approved, healthy, on-track | Hover states, brand accents |
| `warning` | Needs attention, expiring, partial | Errors, success states |
| `critical` / `danger` | Failed, rejected, overdue, blocked | Required-field markers (those use a separate token), default destructive button color |
| `info` | Informational, in-progress, scheduled | Default text |
| `neutral` | Inactive, archived, draft | "Empty" or "loading" — those have their own tokens |

**Status mapping table.** Every screen that displays statuses MUST include (in code) a single mapping from status value to semantic token. The mapping lives next to the component or in a shared utility — never inline in templates.

```ts
// preferred
const STATUS_TONE: Record<ApprovalStatus, StatusTone> = {
  pending: 'warning',
  approved: 'success',
  rejected: 'critical',
  expired: 'neutral',
};

// forbidden
<p-badge [severity]="row.status === 'approved' ? 'success' : row.status === 'pending' ? 'warning' : 'danger'" />
```

**Forbidden.**
- Direct color tokens (`var(--sc-green)`) on status indicators. Use the **semantic** token (`var(--sc-success)`).
- Inline ternaries mapping status to color.
- Using `critical` for purely informational warnings (red fatigue).
- Using more than 5 distinct semantic tones on a single screen.

**Rationale.** Semantic tokens decouple "what is this status" from "what color is this status." When the brand changes critical from red-700 to red-600, the screens don't change.

**Mechanical enforcement.** Semgrep rule: forbid direct color tokens (`--sc-red`, `--sc-green`, etc.) in component templates and SCSS — only semantic tokens (`--sc-success`, `--sc-warning`, etc.) are allowed in screen code. Direct tokens are reserved for the central token file and the override layer.

**Bindings.**
- `semantic_tokens` — list: `success`, `warning`, `critical`, `info`, `neutral` (and any domain-specific extensions).
- `badge_primitive` — e.g. `<p-tag>` or `<p-badge>` (PrimeNG).

**Verification.** Status mapping exists as a single record/object. No template ternaries map status to color. No direct color tokens in template or SCSS.

---

## 8FA-UX-15 — Empty states

**Rule.** Every list, table, or collection-rendering surface MUST handle the empty case explicitly. The empty state MUST include:

1. **A short heading** (≤6 words) that names the situation, not the cause. "No approvals waiting" not "List is empty."
2. **A short body sentence** (≤20 words) that describes what populates the list when it's not empty.
3. **A primary action** if the user can populate the list themselves (e.g. "Create campaign"). Omit if the list populates from external events.
4. **An optional illustration or icon** sourced from the domain's icon set or illustration set. Decorative-only; MUST have `aria-hidden="true"` and MUST NOT carry meaning that's missing from the text.

**Forbidden.**
- Returning a blank surface when the result set is empty.
- Generic "No results" with no further information.
- Empty-state copy that's identical across multiple screens (each empty state is a product moment; copy is per-screen).
- An empty state that's indistinguishable from a loading state.

**Distinguishing empty from loading.** The empty state renders only after the data fetch completes successfully with zero results. While the fetch is in flight, the loading state (UX-16) renders. While the fetch is errored, the error state (UX-16) renders. These three states are mutually exclusive.

**Rationale.** Empty states are first-run moments. They are the screen's onboarding, condensed. A blank empty state communicates "this product is broken" to a new user.

**Mechanical enforcement.** None (judgment + copy). Reviewer-enforced. Spec template (UX-22) requires an empty-state test, which forces the developer to author the state.

**Bindings.**
- `empty_state_component` — if domain provides a canonical wrapper.
- `empty_state_illustration_set` — e.g. path to a domain-owned SVG illustration directory.

**Verification.** Reviewer triggers the empty case (filter to zero results, or new tenant with no records). Empty state renders with all four required elements.

---

## 8FA-UX-16 — Loading and async states

**Rule.** Every async data dependency MUST surface three explicit visual states: **loading, error, and success**. The persona MUST NOT ship a screen that has only a "success" state with implicit no-data behavior.

**Loading state.**

- Use **skeleton placeholders** that mirror the eventual content's shape — not generic spinners — for any region that takes longer than 200ms to populate.
- For sub-200ms operations, prefer no loading UI (avoid flicker).
- For unknown-duration operations (e.g. a long export), use an indeterminate progress primitive.

**Error state.**

- Render in the same surface region as the eventual data, not in a global toast.
- Provide a retry action OR a clear "what to do next" sentence.
- Show the error class (e.g. "Connection lost", "Permission denied") but NOT the raw error message from the API. Raw errors leak implementation details.

**Success state.** The "actual data" — handled by all other UX-* shards.

**State machine.** A common ergonomic pattern:

```ts
type ScreenState<T> =
  | { kind: 'loading' }
  | { kind: 'error'; class: ErrorClass }
  | { kind: 'empty' }
  | { kind: 'ready'; data: T };
```

The persona is encouraged to use this pattern but is not required to. Whatever pattern is used, all four states (loading, error, empty per UX-15, ready) MUST be explicitly handled in the template — either through structural directives, signal switches, or component-level routing.

**Forbidden.**
- A spinner that replaces the entire screen for sub-second operations.
- An undefined/null data state that "just shows nothing."
- Raw API error text in the UI.
- A loading state that doesn't tell the user what's loading (e.g. a generic full-page spinner with no label or skeleton).

**Rationale.** Hidden states are bug factories. The first user to hit a slow network or a 500 error sees an undefined screen. Explicit states force the developer to face the failure modes during authoring.

**Mechanical enforcement.** Spec template (UX-22) requires async data to have loading and error tests. Lint rule detects subscriptions in templates without an `| async` and a fallback (`*ngIf="data; else loading"`).

**Bindings.**
- `skeleton_primitive` — e.g. `<p-skeleton>` (PrimeNG) or domain skeleton component.
- `error_state_component` — domain-owned canonical error display.
- `progress_primitive` — e.g. `<p-progressBar>` (PrimeNG).

**Verification.** Reviewer triggers each of the four states (slow network, error response, empty result, populated result). All four render correctly with appropriate primitives.
