# 8FA-FE-09 — Client-side state management

**Stack:** React 19 + TanStack Query 5 + React Context API + Wouter (`src/client/`)
**Evidence:** `src/client/src/contexts/AdminClientContext.tsx`, `src/client/src/contexts/ThemeContext.tsx`, `src/client/src/App.tsx`

**Status:** Active | **Version:** 1.1 | **Tags:** `react`, `state`, `context`, `url-state`, `localstorage`

## Intent

Define a clear, layered model for client state so engineers always know where a given piece of state belongs and never accidentally duplicate it across layers. The default assumption is that most server state lives in TanStack Query (8FA-FE-04) and most UI state lives in local `useState`. Context and URL state are specialized tools for a narrow set of cross-cutting concerns.

## State layer model

| Layer | Use for | Primary mechanism | Examples |
|-------|---------|-------------------|---------|
| **Server state** | Anything that lives in the database or is fetched over the wire | TanStack Query / tRPC hooks (8FA-FE-04) | User list, client data, reports |
| **URL state** | State that should survive refresh, be bookmarkable, or be shareable | Wouter `useSearch()` + `window.history.replaceState` | Active filter, selected tab, page number, selected client ID |
| **Component-local state** | Ephemeral UI state owned by a single component | `useState`, `useReducer` | Open/closed modal, form input, hover state |
| **Cross-slice context** | App-level state shared across ≥ 2 unrelated slices | React `createContext` + typed provider | Authenticated user, selected client, theme, managing agency |
| **Local storage** | UX convenience fallback when no URL param is present | `lib/safeStorage.ts` helpers (see R14) | Last-selected client ID, collapsed sidebar preference |

## Rules

### Server state

1. **TanStack Query is the server state cache.** Do NOT copy server responses into `useState`. If you find yourself writing `const [data, setData] = useState(null)` and then `setData(response)` after a fetch, use `useQuery` instead. See 8FA-FE-04.
2. **Never derive server state from context.** Contexts that hold server data (e.g. current user details, feature flags) must get those values from a tRPC query — not by accepting them as props or reading them from a side-channel.

### URL state

3. **Filter, sort, pagination, and selected-entity state goes in the URL.** These are navigational decisions the user should be able to share, bookmark, or revisit via the back button.
4. **URL state is read-parse-validate at the component boundary.** After reading from `useSearch()` or `useParams()`, immediately parse with Zod (8FA-FE-08 R12), coerce to the correct type, and supply a default if missing or invalid. Never pass a raw search-param string to a tRPC hook input.
5. **Use `replaceState` for silent URL updates, `navigate` for intentional navigation.** See 8FA-FE-08 R13.

### Component-local state

6. **Default to `useState`.** Don't reach for context, Redux, or Zustand for state that one component (and its immediate children) owns. Prop drill up to two levels; introduce context at three or more levels.
7. **Model async UI states as discriminated unions.** A component tracking an async action should use a typed discriminant, not four separate booleans:
   ```ts
   type SubmitState =
     | { status: 'idle' }
     | { status: 'pending' }
     | { status: 'success'; result: string }
     | { status: 'error'; error: string };
   ```
8. **`useReducer` for multi-step or complex local state.** When component state has several sub-fields that transition together (wizard steps, multi-phase form state), use `useReducer` with a discriminated action type.

### React context

9. **Contexts are for cross-cutting app-level concerns.** The bar for creating a new context is high: the value must be used in ≥ 2 topologically distant slices where prop-passing is impractical.
10. **Every context has a typed interface and a throwing default.** Define `interface XContextType { ... }` and pass it to `createContext<XContextType>`. The default value MUST throw for setter functions so "called outside provider" bugs fail loudly in dev:
    ```ts
    const defaultContext: AdminClientContextType = {
      selectedClientId: null,
      setSelectedClientId: () => {
        throw new Error('useAdminClient called outside <AdminClientProvider>');
      },
    };
    ```
    Silent no-op stubs (`() => {}`) are forbidden as defaults.
11. **Cross-source state sync lives in one hook.** When a context value is derived from multiple sources (URL + `localStorage` + server), that sync logic lives in a single custom hook (e.g. `useSelectedClientId`) that exposes a `[value, setValue]` tuple and handles all sync internally. The context provider consumes the hook — it does not implement the sync itself.
12. **Context provider values are memoized.** Wrap the value object in `useMemo` keyed on underlying primitives so consumer components don't re-render on unrelated parent updates:
    ```ts
    const value = useMemo(
      () => ({ selectedClientId, setSelectedClientId }),
      [selectedClientId],
    );
    ```
13. **Contexts do not own async data.** A context provides a derived or controlled value and, if needed, a setter. If the context needs server data, it is fetched with a tRPC hook inside the provider component.
14. **One concern per context.** Do not bundle unrelated concerns into a single "AppContext".
15. **Provider ordering in `App.tsx` is intentional.** Providers that depend on each other must be nested in dependency order. Document the order and its reason in `App.tsx` if non-obvious.

### Local storage

16. **All `localStorage` access goes through `lib/safeStorage.ts`.** The helper provides `get`, `set`, `remove`, `getJSON`, `setJSON` with automatic `ms_` prefixing and try/catch guarding. Direct `localStorage.getItem` / `localStorage.setItem` in component bodies is forbidden:
    ```ts
    // lib/safeStorage.ts (canonical interface)
    export const safeStorage = {
      get: (key: string): string | null => { ... },
      getJSON: <T>(key: string, schema: ZodType<T>): T | null => { ... },
      set: (key: string, value: string): void => { ... },
      setJSON: <T>(key: string, value: T): void => { ... },
      remove: (key: string): void => { ... },
    };
    ```
    All keys use the `ms_` prefix (e.g. `ms_selected_client`).
17. **URL state beats local storage.** Resolution order: URL param → `localStorage` → hardcoded default.
18. **Use `useSyncExternalStore` for non-React external stores.** When subscribing to `localStorage` cross-tab events, media queries, or any non-React state store, prefer `useSyncExternalStore` over `useState` + `useEffect` patterns to avoid tearing.

### What never belongs in client state

19. **No secrets, tokens, or PII in client state or local storage.** Auth tokens are managed by the auth layer (8FA-FE-10); they must not be stored in application context, `useState`, or `localStorage` outside of the auth mechanism. See 8FA-SEC-01, 8FA-SEC-08.
20. **No global mutable module-level singletons.** Avoid patterns like `let globalUser = ...` at module scope — they bypass React's reactivity model and cause stale-closure bugs.

## Design guardrails

1. **If state can live in the URL, put it there.**
2. **If you're thinking about Zustand or Redux, revisit the layer model first.** Adding a global state manager needs explicit Architect approval and a written justification.
3. **Derive, don't sync.** If a value can be computed from other state, compute it in render.

## Verification

- `rg "createContext" src/client` hits only files in `src/client/src/contexts/` (no ad-hoc contexts in feature components).
- `rg "localStorage" src/client` returns only `lib/safeStorage.ts` (no bare `localStorage.setItem` in component bodies).
- `rg "window\.location\.href\s*=" src/client` returns 0 hits in component code.
- No context interface typed as `any` or with `undefined` default: `rg "createContext<any>\|createContext(undefined\|null)" src/client` returns 0 hits.
- `rg "setSelectedClientId: () => {}" src/client` (or equivalent silent no-op default) returns 0 hits.

## Companions

8FA-FE-04 (server state via TanStack Query), 8FA-FE-08 (URL state and navigation), 8FA-FE-10 (auth context), 8FA-SEC-01 (no tokens in context/localStorage), 8FA-FE-11 (discriminated async states).

## Owner persona

Senior Architect (layer model + context creation bar) + Senior Engineer (within-component state + URL sync patterns).
