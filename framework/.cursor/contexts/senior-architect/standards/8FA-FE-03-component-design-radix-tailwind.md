# 8FA-FE-03 — Component design, Radix primitives, Tailwind v4

**Stack:** React 19 + Radix UI + Tailwind CSS v4 + `class-variance-authority` (CVA) + `clsx` / `tailwind-merge`
**Evidence:** `src/client/components/ui/`, `src/components.json`

## Intent

Standardize how UI is composed so we get accessibility, theming, and consistency for free, and so the same primitive can be reused across slices without copy-paste drift. The library convention is **shadcn/ui-style**: Radix primitives wrapped in a thin component that adds styling via CVA, lives in our repo (no external dep), and is composed — not configured — by callers.

## Rules

1. **Radix is the source of truth for behavior.** Any UI element with a behavior contract (dialog, dropdown, popover, select, tabs, tooltip, accordion, etc.) wraps a Radix primitive. Do NOT hand-roll a `<Dropdown>` from `<div onClick>` — Radix handles focus trap, escape, ARIA, keyboard nav, etc.
2. **Tailwind v4 is the source of truth for styling.** No CSS-in-JS, no styled-components. Inline `style` is permitted only for: (a) computed numeric values that no Tailwind class can express (chart widths, dynamic CSS variable assignments), (b) Framer Motion animation targets, and (c) third-party libraries that require it (recharts, react-resizable-panels). Every inline `style` MUST have a paired `// 8fa-style: <reason>` comment.
3. **Variant-driven primitives.** Components in `src/client/components/ui/` MUST expose variants via `class-variance-authority`:
   ```ts
   const buttonVariants = cva('inline-flex items-center …', {
     variants: {
       variant: { default: '…', outline: '…', ghost: '…' },
       size: { sm: '…', md: '…', lg: '…' },
     },
     defaultVariants: { variant: 'default', size: 'md' },
   });
   ```
   Callers pick variants by prop, not by passing classes.
4. **`className` is a permitted escape hatch but never the primary API.** Components accept `className` and merge it via `tailwind-merge` so callers can adjust spacing or one-off tweaks without forking the primitive. New variants MUST be promoted into the CVA config — not left to repeated `className` overrides at call sites.
5. **Composition over configuration.** Compound components (e.g. `<Dialog>` + `<DialogContent>` + `<DialogTitle>`) MUST mirror Radix's compound shape. Do NOT collapse them into a single `<Dialog title="..." body="..."/>` — that loses Radix's slot-based ARIA wiring.
6. **Theme tokens via CSS variables.** Colors, radii, fonts come from CSS variables defined in `src/client/styles/globals.css`. Tailwind's theme extension references those variables. Dark/light mode is handled via `next-themes`'s `class` strategy.
7. **Icons via `lucide-react`.** Standardize on lucide for icon coverage. SVG sprites or one-off SVG components require Architect approval. **Icon sizing tiers** (guideline, not a hard rule): `h-3.5 w-3.5` (inline-with-text), `h-4 w-4` (button/menu default), `h-5 w-5` (section header), `h-6 w-6` (page-level), `h-8 w-8`+ (empty-state / hero). Deviations must be intentional; random per-callsite sizing is a code smell.
8. **Forms use react-hook-form + Zod.** A form schema is a Zod schema in `src/shared/schemas/`; the form component derives types via `z.infer`. Use `@hookform/resolvers/zod` for validation. Field rendering composes the `<Form>` + `<FormField>` primitives from `components/ui/form.tsx`. New forms MUST use `useForm` + `zodResolver`; hand-rolled `useState`-per-field forms are not accepted in new code (see 8FA-FE-16 for the full form standard).
9. **No global CSS outside `styles/globals.css`** other than per-component Radix stylesheet imports (rare). Tailwind classes go on the component.
10. **`components/ui/*` primitives that wrap a focusable native element use `React.forwardRef` and forward `ref` to the underlying element.** This lets callers use imperative focus / scroll-into-view APIs without forking the primitive.
11. **No copy-paste of `components/ui/*` primitives.** A new style variant is added to the existing CVA config in the existing file. PRs that introduce a near-duplicate (e.g. `components/ui/button-blue.tsx`) are rejected.

## Design guardrails

1. **One primitive per concern.** If you need a "data table", build it once in `components/ui/data-table.tsx`; do not let two slices grow two slightly-different versions.
2. **Server-side data shape ≠ UI shape.** Map tRPC response → UI props inside the slice's component, not in the procedure. The procedure ships the canonical entity; the UI tailors it.
3. **Avoid `useMemo` / `useCallback` ceremony for trivial values.** React 19's compiler reduces the need; reach for them only when profiling shows a real problem.

## Verification

- New compound primitives ship as `<X>` + `<X.Sub>` (or named exports `X`, `XSub`) mirroring Radix's shape.
- `rg "styled\\.|emotion|@emotion" src/client` returns 0 hits.
- New "ui" components in `components/ui/` use CVA for variants — 0 components added without `cva(`.
- PR delta — number of new hand-rolled forms (uses `useState` per field, no `useForm`) MUST be 0.
- `rg "style={{" src/client` — every hit has a paired `// 8fa-style:` comment in the same block.
- `rg "React\.forwardRef" src/client/components/ui` — every wrapper of a focusable element has a hit.

## Owner persona

Senior Architect (cross-slice primitives + Radix shape) + Senior Engineer (within-slice usage).
