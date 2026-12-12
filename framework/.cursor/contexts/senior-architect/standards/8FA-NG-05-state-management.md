# 8FA-NG-05 — State management (signals, RxJS boundaries, store choice)

**Stack:** Angular signals + RxJS where stream semantics are required, optional NgRx Signal Store for cross-slice state
**Evidence:** `features/{slice}/services/*.service.ts`, `*.store.ts`, signal usage patterns
**Enforcement:** `peer-review` + `automated:eslint` (subscription cleanup, providedIn check)

## Intent

State sprawl — ad-hoc `BehaviorSubject` everywhere, services reading service properties, and components reaching across slice boundaries to update each other — is the leading cause of unmaintainable Angular apps. Standardize the choice between **local signal state**, **slice-scoped signal store**, and **app-wide signal store** with a clear default ladder.

## Rules

1. **Default to local component signals.** Don't reach for a service or store for state owned by one component (and its immediate children). Pass signal values down via inputs; pass changes up via outputs.
2. **Promote to a slice-scoped service when ≥ 2 sibling components in the same slice need to share state.** The service is provided at the slice's route level (`providers: [OrdersStateService]`) — NOT `providedIn: 'root'`. This scopes the state's lifetime to the slice's activation.
3. **Promote to a Signal Store only when:**
   - State is shared across ≥ 2 slices, OR
   - State has > 4 distinct fields with derived values, OR
   - State has complex async update flows requiring middleware-style logging or time-travel debugging.
   Document the decision in the slice README.
4. **One signal-store-per-domain pattern.** Stores are organized by domain concern (`auth.store.ts`, `cart.store.ts`, `notifications.store.ts`). A "kitchen sink" `app.store.ts` is forbidden.
5. **State shape is typed and discriminated.**
   ```ts
   type OrdersState =
     | { status: 'idle' }
     | { status: 'loading' }
     | { status: 'loaded'; orders: Order[]; lastFetchedAt: number }
     | { status: 'error'; error: ApiError };
   ```
   Four parallel booleans (`isLoading`, `isError`, `isLoaded`, `isIdle`) are forbidden — see 8FA-NG-08 R8.
6. **Signals over `BehaviorSubject` for state.** New state surfaces are signals. RxJS Subjects / BehaviorSubjects are reserved for **stream semantics** (event buses, debounced search, multiplexed websocket messages).
7. **RxJS-to-signal conversion at the leaf.** When consuming an Observable that represents state, convert to a signal at the boundary via `toSignal(observable$, { initialValue })`.
8. **Signal-to-RxJS conversion when stream operators are needed.** When you need debouncing, switching, or merging multiple sources, convert with `toObservable(mySignal)` and apply RxJS operators, then convert back at the leaf with `toSignal()`.
9. **No subscriptions left dangling.** Every `.subscribe()` MUST be paired with `takeUntilDestroyed()` (preferred), OR capture the subscription and call `.unsubscribe()` in `DestroyRef.onDestroy(...)`.
10. **Side effects are explicit.** `effect(() => …)` is for synchronizing signal changes to non-signal worlds (DOM, `localStorage`, third-party libs). It is NOT a place to derive state — that's `computed()`.
11. **State mutations are functions, not field assignments from outside.** A store exposes typed mutator methods (`addOrder(order)`, `markFulfilled(id)`); consumers do NOT reach in and call `state.set({ ... })` from outside the store.
12. **`localStorage` access goes through one helper.** `core/services/safe-storage.service.ts` wraps `get`, `set`, `remove`, `getJSON`, `setJSON` with try/catch + namespace prefixing. Components and stores call the helper, never `window.localStorage` directly.
13. **Cross-tab state sync (when needed) is explicit.** If a feature requires cross-tab sync, the `BroadcastChannel` API is used in exactly one place (typically the `AuthStore`) and the contract is documented.

## Design guardrails

1. **Single Responsibility (S):** A store owns one concern. `AuthStore` is auth, not auth + theme + feature flags.
2. **Open/Closed (O):** Adding a new state field uses the discriminated union pattern, not flag flips inside an existing field.
3. **Dependency Inversion (D):** Components depend on a store's public surface (signals + methods), not on its private internals.

## Verification

- `rg "BehaviorSubject" src/app | wc -l` is decreasing over time (tracked metric).
- `rg "\\.subscribe\\(" src/app` — every match reviewed in PR for paired cleanup.
- `rg "providedIn: 'root'" src/app/features` — flag for review (slice services should usually be route-scoped).
- Effect bodies exceeding 10 lines trigger a refactor notice in PR.

## Companions

8FA-NG-03 (component design), 8FA-NG-04 (API), 8FA-NG-08 (async state union), 8FA-FE-09 (parallel React state mgmt), 8FA-SOLID-01.

## Owner persona

Senior Architect (when promoting state to slice-scoped or app-wide) + Senior Engineer (within-slice state).
