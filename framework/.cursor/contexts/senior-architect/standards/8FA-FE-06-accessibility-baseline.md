# 8FA-FE-06 — Accessibility baseline

**Stack:** React 19 + Radix UI + Tailwind v4
**Evidence:** `src/client/components/ui/`, route pages

## Intent

Define the minimum accessibility bar every shipped UI must clear. Most of this is free if 8FA-FE-03 (Radix-as-behavior-source-of-truth) is honored — Radix primitives ship correct ARIA, focus management, and keyboard interaction by construction. The job here is to **not undo what Radix gives us** and to handle the few cases Radix can't (semantic landmarks, color contrast, image alt text, dynamic content announcements).

## Rules

1. **Use semantic HTML.** `<button>` for actions, `<a href>` for navigation, `<form>` for forms, `<main>` / `<nav>` / `<header>` / `<aside>` for landmarks. `<div onClick>` is forbidden for anything interactive — use `<button type="button">` (Radix's `Slot` lets you keep your styling).
2. **Every interactive element has an accessible name.** Buttons with only an icon MUST set `aria-label` (preferred — survives translation pipelines) rather than a `<span className="sr-only">`. Inputs MUST be associated with a `<label>` (handled by `<FormField>`).
3. **Modals MUST use Radix `<Dialog>` from `components/ui/dialog`.** Native `<dialog>` is forbidden; focus trap, escape handling, and ARIA are already correct in the Radix primitive.
4. **Don't override Radix's a11y.** Do NOT pass `role`, `aria-*`, or `tabIndex` to a Radix primitive unless you are deliberately adding (not replacing) ARIA semantics. Radix's defaults are correct.
5. **Color contrast meets WCAG AA.** Body text ≥ 4.5:1 against background; large text (≥ 18pt or 14pt bold) ≥ 3:1. Theme tokens in `src/client/styles/globals.css` MUST satisfy this in both light and dark modes.
6. **Don't rely on color alone.** Status badges combine color + icon + text label. Form errors combine red border + icon + text message.
7. **Focus visible.** Tailwind's `focus-visible:` utilities are applied to every focusable primitive in `components/ui/`. The default outline must be visible (≥ 2 px contrast against neighbor pixels).
8. **Keyboard parity for every mouse interaction.** Modal dismissal: Escape. Menu navigation: arrow keys. Form submit: Enter. Drag-and-drop: a paired keyboard mechanism (or document the gap and Architect approval). After closing a modal or sheet, focus returns to the element that opened it — Radix handles this automatically; do not override `onOpenChange` in a way that breaks it.
9. **Form field errors are ARIA-associated with their input.** Error messages render as `<p id="{id}-error">` and the input carries `aria-describedby="{id}-error"` and `aria-invalid={hasError}`. The `<FormField>` component handles this wiring automatically; direct `<Input>` usage outside `<FormField>` MUST replicate it.
10. **Live regions for async feedback.** Toasts (`sonner`) ship as ARIA live regions by default — keep them. For inline async UI without a toast (e.g. inline "Saving…" next to a field), use `aria-live="polite"`.
11. **Images have meaningful `alt` or `alt=""`.** Decorative imagery passes `alt=""`; informative imagery passes a description. SVG icons used standalone get `aria-label`; SVG icons used adjacent to text get `aria-hidden="true"`.
12. **Avoid auto-focusing inputs on page load** unless the page exists solely for that input (login, search). Forced focus disrupts screen-reader users mid-announcement.

## Design guardrails

1. **Test with the keyboard, not just the mouse.** Tab through the page; can you reach and operate every control? Can you escape every modal?
2. **Test with reduced motion.** Honor `prefers-reduced-motion` in any animation that moves > a few px or runs longer than 150ms.
3. **Don't ship a custom `<select>` / `<combobox>` / `<datepicker>`.** Use the Radix-based primitive in `components/ui/` (and add it there if missing). Hand-rolled versions almost always fail screen-reader tests.

## Verification

- Lighthouse a11y score ≥ 95 on every shipped route (run on local dev or preview build).
- Manual keyboard pass on the changed route in the completion report (engineer documents in §V).
- `rg "<div[^>]*onClick" src/client` returns 0 hits (or each hit has a paired comment + `role="button"` + `tabIndex={0}` + keydown handler with Architect sign-off).
- All `<img>` tags have `alt` (`rg "<img[^>]*>" src/client | rg -v 'alt='` returns 0 hits).
- `rg "aria-label" src/client/components/ui` covers every icon-only interactive element.
- `rg "aria-describedby" src/client` covers every `<FormField>` error association.

## Owner persona

Senior Architect (component-library bar) + Senior Engineer (per-WU keyboard/contrast checks).
