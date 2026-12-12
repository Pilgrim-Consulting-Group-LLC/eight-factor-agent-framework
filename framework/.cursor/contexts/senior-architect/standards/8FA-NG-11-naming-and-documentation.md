# 8FA-NG-11 — Naming, file organization, documentation

**Stack:** Angular conventions + project-wide ESLint enforcement
**Evidence:** kebab-case file names, PascalCase classes, JSDoc on public service methods
**Enforcement:** `automated:eslint` (selector, suffix rules) + `peer-review`

## Intent

Naming is the single highest-leverage AI-friendliness investment. A consistent, predictable naming scheme means an AI agent (and a human reviewer) can locate the right file from the symbol name alone, predict the import path, and not waste tokens on guesswork.

## Rules

1. **File names are `kebab-case` with type suffix.**
   - `order-row.component.ts`
   - `orders-api.service.ts`
   - `auth.guard.ts`
   - `currency.pipe.ts`
   - `order.model.ts`
   - `validators.ts`
2. **Class names are `PascalCase` and match the file name's symbol.** `order-row.component.ts` → `OrderRow`. Project convention exception: if the team prefers Angular's traditional `*Component` / `*Service` class-name suffixes, document the choice once in the project README and apply consistently.
3. **Selectors are `kebab-case` with project prefix.** `<app-order-row>`, `<app-currency-input>`. Enforced by ESLint `@angular-eslint/component-selector`.
4. **Constants are `SCREAMING_SNAKE_CASE`** for module-level immutable values; `camelCase` for non-constant module-level bindings.
5. **Boolean variables and inputs read as predicates.** `isLoading`, `hasError`, `canSubmit`, `shouldRedirect`. Avoid ambiguous names like `loading` — use `isLoading`.
6. **Observable variables suffix with `$`** (Finnish notation). `users$`, `selectedClient$`. Signals do NOT carry a suffix.
7. **Event handlers are named `on<Event>` or `handle<Event>`.** Pick one within a project and apply consistently. Output names follow the past-tense or imperative convention: `(orderCreated)`, `(saveClicked)` — never `(onSave)` (ESLint `no-output-on-prefix` rule enforces).
8. **Interfaces are NOT prefixed with `I`.** `User`, not `IUser`. (TypeScript convention; aligns with the broader 8FA `*.model.ts` pattern.)
9. **Types and interfaces co-locate with their usage.** Slice-internal types live in `features/{slice}/models/`. Types shared across slices live in `shared/models/`. Wire-format DTOs live near their API service: `features/{slice}/services/dto/`.
10. **JSDoc comments on every exported public service method.** Document parameters, return value, and any side effects:
    ```ts
    /**
     * Creates an order and broadcasts an OrderCreated event.
     * @param input — validated order input
     * @returns the created Order; throws ValidationError if backend rejects
     * @sideEffects emits OrderCreated on the EventBus
     */
    createOrder(input: CreateOrderInput): Observable<Order> { … }
    ```
11. **Slice public surface (`features/{slice}/index.ts`) lists exports with section comments.**
    ```ts
    // ───── Models ─────
    export type { Order, OrderFilter } from './models/order.model';

    // ───── Services ─────
    export { OrdersApiService } from './services/orders-api.service';

    // ───── Routes ─────
    export { ORDERS_ROUTES } from './orders.routes';
    ```
12. **Avoid abbreviations except for canonical ones.** `Configuration`, not `Cfg`. Canonical: `Id`, `Url`, `Api`, `Http`, `Dto`, `Vm` (view-model), `Ui`.
13. **Comments explain *why*, not *what*.** `// Increment counter` is noise. `// Increment counter to invalidate the query cache after optimistic update` is signal. AI-generated TODO comments without an issue link are forbidden (8FA-NG-02 R11).

## Design guardrails

1. **Predictability over cleverness.** A file name that an AI agent can predict from a class name is worth more than a clever naming scheme that requires explanation.

## Verification

- `rg "interface I[A-Z]" src/app` returns 0 hits in new code.
- `@angular-eslint/component-selector` and `directive-selector` enforced with project prefix.
- File-name + class-name parity (reviewer check).

## Companions

8FA-NG-12 (AI-friendliness), 8FA-FE-13, 8FA-FE-14.

## Owner persona

Senior Engineer + Senior Standards Process Engineer (for ESLint rules).
