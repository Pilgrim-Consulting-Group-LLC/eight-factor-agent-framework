# 8FA-FE-20 — Component composition and prop design

**Stack:** React 19 + TypeScript 5.9 (`src/client/`)
**Evidence:** `src/client/components/ui/`, `src/client/src/pages/`

## Intent

8FA-FE-03 covers Radix/CVA/Tailwind concerns at the primitive layer. This shard covers *consumer-side* component design — how to shape props for slice and page components so callers have the right amount of control without god-prop objects, excessive prop drilling, or fragile inline component definitions.

## Rules

1. **Controlled by default.** Components that own user-editable state are controlled (`value` + `onChange` props). Uncontrolled forms (`defaultValue` only) are reserved for one-shot inputs where the parent never reads the value before submit. Mixing both modes in one component is forbidden.

2. **Prop count ≤ 8.** A component accepting > 8 props is doing too much. Options: split it (composition), use a discriminated-union config prop, or refactor the parent to pass children as JSX rather than data.

3. **Prop drilling depth ≤ 2 levels.** If a value passes through 3 or more component layers untouched, lift it to a context (with the bar from 8FA-FE-09 R9), accept it via a render prop, or restructure so the consumer is closer to the producer.

4. **Compound component pattern for related primitives.** A "client detail panel" with header, body, and footer becomes `<ClientDetail>`, `<ClientDetail.Header>`, `<ClientDetail.Body>`, `<ClientDetail.Footer>` — not `<ClientDetail header={...} body={...} footer={...} />` (a "god prop" pattern). Already required for Radix primitives (8FA-FE-03 R5); extend to slice components.

5. **Children-as-function (render props) for flexible slots.** When a parent owns data but the child decides rendering:
   ```tsx
   <ClientList>{(client) => <ClientCard client={client} variant="dense" />}</ClientList>
   ```
   Reserved for genuine flexibility; not a replacement for compound components.

6. **Forward refs and spread `...props` on leaf primitives.** Components in `components/ui/*` and reusable slice components accept `className` + `...rest: React.ComponentProps<'button'>` and spread to the underlying element so callers can attach `onMouseEnter`, `data-*`, `aria-*` without forking:
   ```tsx
   const Button = forwardRef<HTMLButtonElement, ButtonProps>(
     ({ className, variant, ...props }, ref) => (
       <button ref={ref} className={cn(buttonVariants({ variant }), className)} {...props} />
     ),
   );
   ```

7. **No inline component definitions inside another component's render function.** Defining `const SubRow = (...) => (...)` inside `OrderRow`'s body re-creates the component on every parent render, breaking memoization and identity-based behavior. Extract to a sibling file (per 8FA-FE-01 R10) or a top-level function in the same file.

8. **Discriminated union for variant props.** A component with two modes — edit vs. view — takes a discriminated `mode` prop, not a `readonly?: boolean` flag with conditional rendering throughout:
   ```tsx
   type Props =
     | { mode: 'view'; client: Client }
     | { mode: 'edit'; client: Client; onSave: (c: Client) => void };
   ```
   This gives the type system enough information to require `onSave` only when needed.

9. **Layout components are passive.** Components like `<DashboardLayout>` accept `children` and a small set of layout-control props — they don't fetch data, don't gate access, don't render slice-specific UI. Slice-specific layout (e.g. a header with the current client name) is the slice's responsibility, composed inside the layout's children slot.

## Verification

- Reviewer-driven during refactor.
- `rg "const [A-Z][a-zA-Z]+ = \(.*\) =>" src/client/features` — hits inside component bodies flagged for extraction.
- `rg "Props = {" src/client | rg -c "." | awk -F: '$2 > 8'` — components with suspicious prop counts flagged for review.
- ESLint custom rule for "component defined inside component body" once 8FA-FE-12 lands.

## Companions

8FA-FE-03 (Radix compound shape + forwardRef), 8FA-FE-09 (context vs prop drilling), 8FA-FE-19 (hook extraction — the logic counterpart), 8FA-FE-01 (co-located component files).

## Owner persona

Senior Architect (prop design patterns) + Senior Engineer (per-component compliance).
