# 8FA-UX Responsive & Accessibility (UX-17..UX-20)

> Layer: Generic / domain-agnostic
> Owner: 8fa-senior-uiux
> Version: 1.0
> Bindings: see `.cursor/domains/<active>/ui/BINDINGS.md`

These rules govern responsive behavior, accessibility, and user-facing notification patterns.

---

## 8FA-UX-17 — Mobile-first responsive contract

**Rule.** Every screen MUST be authored **mobile-first**. The base styles (no media query) target the mobile viewport. Larger viewports are progressively enhanced via `min-width` breakpoints.

**Required behaviors at the mobile breakpoint:**

- All forms collapse to a single column.
- Tables either horizontally scroll with a sticky leftmost column OR reflow to a card-list pattern (per UX-13).
- Side navigation collapses to a drawer or icon rail.
- Multi-column dashboards stack vertically.
- Touch targets are at least 44×44px (or the active domain's minimum touch target token).

**Forbidden.**
- `max-width` queries as the primary breakpoint mechanism (this is desktop-first).
- Hidden navigation on mobile that requires desktop-style hover to discover.
- Forms that overflow horizontally at any supported viewport.
- Touch targets smaller than the minimum (typically 44×44).

**Rationale.** Mobile-first is the only way to guarantee that the screen degrades gracefully. Desktop-first authoring produces screens where the mobile state is an afterthought patch.

**Mechanical enforcement.** None (composition pattern). Reviewer-enforced via responsive checklist in PR.

**Bindings.**
- `mobile_breakpoint` — e.g. `639px` (Studio Commander).
- `tablet_breakpoint` (if used) — e.g. `1024px`.
- `desktop_breakpoint` — e.g. `1280px`.
- `touch_target_min_token` — e.g. `--sc-touch-target-min`.

**Verification.** Reviewer tests at three viewport widths (mobile, tablet, desktop). Layout matches the contract at each.

---

## 8FA-UX-18 — Breakpoint mixin fidelity

**Rule.** All media queries in screen SCSS MUST go through the active domain overlay's **breakpoint mixins**. Hand-rolled media queries are forbidden.

**Forbidden.**
```scss
// FORBIDDEN
@media (min-width: 768px) {
  .row { flex-direction: row; }
}
```

**Required.**
```scss
// REQUIRED — uses domain mixin
@include sc-breakpoint-up-md {
  .row { flex-direction: row; }
}
```

**Rationale.** The breakpoints are the structural skeleton of the design system. Hand-rolled media queries drift from the canonical scale within weeks and produce inconsistent breakpoints across screens.

**Mechanical enforcement.** Stylelint rule: forbid `@media` at-rules in `.scss` files except the central breakpoints file. Allow-list for the breakpoints definition file itself.

**Bindings.**
- `breakpoint_mixins` — list of mixin names (e.g. `sc-breakpoint-up-sm`, `sc-breakpoint-up-md`, `sc-breakpoint-down-sm`).
- `breakpoint_definitions_path` — path to the file that defines the mixins (allow-listed).

**Verification.** `grep "@media" src/app/<feature-path>/` returns zero results.

---

## 8FA-UX-19 — Accessibility minimums

**Rule.** Every screen MUST satisfy the following accessibility floor. This is not "best effort" — it is a binding contract.

**Minimums:**

1. **Keyboard navigation.** Every interactive element is reachable and operable via keyboard alone. Tab order matches visual order. No keyboard traps.
2. **Visible focus indicator.** Every interactive element has a visible focus state. The default browser outline is acceptable when the design system has not provided a tokenized focus style; otherwise the tokenized focus style is required.
3. **Labels.** Per UX-09 — every input has a visible label.
4. **Icon-only buttons.** Icon-only buttons MUST have `aria-label` describing the action. Decorative icons MUST have `aria-hidden="true"`.
5. **Color contrast.** Text-on-background contrast meets WCAG AA: 4.5:1 for normal text, 3:1 for large text (≥18pt or ≥14pt bold). Status badges and icons meet 3:1 for non-text contrast against adjacent colors.
6. **Heading hierarchy.** Per UX-08 — no skipped levels.
7. **Form errors.** Per UX-11 — inline messages associated via `aria-describedby`.
8. **Animations.** Respect `prefers-reduced-motion`. Any animation longer than 200ms or with significant motion MUST short-circuit when the user has reduced-motion enabled.
9. **Live regions.** Toast notifications, inline status updates, and async state changes that are not naturally focused MUST announce via an `aria-live` region (typically `polite` for non-urgent, `assertive` for errors).

**Forbidden.**
- `tabindex` values other than `0` and `-1` (positive tabindex breaks predictable order).
- `outline: none` without an alternative focus indicator.
- Text-color-only state communication (e.g. red text for "error" with no other affordance).
- `<div onclick>` patterns in place of buttons.

**Rationale.** Accessibility floors are the rule that protects every other rule. If a form is correctly validated but the error message is not announced, the validation does not exist for some users.

**Mechanical enforcement.** A11y lint rule set (e.g. `eslint-plugin-jsx-a11y` for templates, equivalent for Angular templates). Color contrast is checked in design review, not lint.

**Bindings.**
- `focus_style_token` — e.g. `var(--sc-focus-ring)`.
- `live_region_primitive` — domain-owned live region wrapper if any.

**Verification.** Reviewer runs the keyboard navigation pass (no mouse). Runs Axe or equivalent against the rendered screen. Runs through with screen reader for the happy path of a primary user task.

---

## 8FA-UX-20 — Notification & confirmation patterns

**Rule.** Every successful mutation MUST emit a **toast notification** through the active domain's toast service. Every destructive action MUST require **explicit confirmation** through the active domain's confirmation service.

**Toast notification rules:**

- Severity: success, info, warning, error — mapped to the same semantic tokens as UX-14.
- Duration: 4 seconds for success/info, 8 seconds for warning, **persistent until dismissed** for error.
- Position: consistent across the app (specified by the domain overlay).
- Dismissable: always.
- Stacking: stacked, not overwritten.

**Confirmation rules.**

A "destructive action" is any action that:

(a) deletes data,
(b) cannot be undone within the same session,
(c) affects records owned by other users, or
(d) crosses a tenant boundary.

Confirmation MUST:

- State what will happen, not "are you sure?" — "Reject 3 approval requests?" not "Are you sure?"
- Use a destructive-styled button for the confirm action (semantic `critical` token).
- Default focus on the **safe** action (cancel), not the destructive one.
- Be dismissable via Escape key.

**Forbidden.**
- Mutations that succeed silently with no notification.
- Confirmation dialogs that ask "Are you sure?" without context.
- Native `confirm()` calls.
- Multi-step destructive actions without confirmation between irreversible steps.
- Toast notifications used as the primary error display for inline form validation (those have their own home — UX-11).

**Rationale.** Silent success leaves the user wondering whether anything happened. "Are you sure?" without context is a footgun — users learn to dismiss it and then click through real warnings. Native `confirm()` cannot be styled, cannot be themed, and cannot be tested headlessly.

**Mechanical enforcement.** Lint rule: forbid `confirm(` and `alert(` in screen files. Custom rule: detect mutating actions (per UX-02 keyword list) without a corresponding `messageService` (or domain equivalent) call in the same handler.

**Bindings.**
- `toast_service` — e.g. `MessageService` (PrimeNG) or domain-owned wrapper.
- `confirmation_service` — e.g. `ConfirmationService` (PrimeNG) or domain wrapper.
- `toast_position` — e.g. `'top right'`.

**Verification.** Reviewer triggers each mutation: confirms toast appears with correct severity. Triggers each destructive action: confirms confirmation dialog appears with descriptive copy and safe-default focus.
