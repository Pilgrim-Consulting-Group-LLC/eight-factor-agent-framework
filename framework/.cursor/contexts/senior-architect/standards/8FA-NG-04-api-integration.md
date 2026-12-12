# 8FA-NG-04 — API integration (HttpClient, typed clients, query/mutation patterns)

**Stack:** Angular `HttpClient` with `provideHttpClient(withInterceptors(...))`, optional TanStack Query Angular adapter or signal-based query helpers
**Evidence:** `core/providers.ts`, `core/interceptors/`, `features/{slice}/services/*-api.service.ts`
**Enforcement:** `automated:eslint` (HttpClient-in-non-api-service check) + `peer-review`

## Intent

Backend integration is the most common source of `any`-types, untyped errors, and tight coupling between UI and transport. Standardize the boundary so DTOs are typed once, parsed once, and consumed as plain domain types throughout the app.

## Rules

1. **`HttpClient` is configured via `provideHttpClient(withInterceptors([...]))`.** Class-based `HTTP_INTERCEPTORS` are forbidden in new code. Functional interceptors live under `core/interceptors/`.
2. **One API service per backend resource, scoped to the slice.** `features/orders/services/orders-api.service.ts` exposes typed methods like `getOrders(filter): Observable<Order[]>`. The service is `@Injectable({ providedIn: 'root' })` UNLESS it holds slice-scoped state, in which case it is provided at the slice route via `providers: [...]`.
3. **DTOs and domain types are distinct.** `OrderDto` represents the wire format; `Order` represents the domain type the UI consumes. The API service translates at the boundary:
   ```ts
   getOrders(filter: OrderFilter): Observable<Order[]> {
     return this.http
       .get<OrderDto[]>('/api/orders', { params: toParams(filter) })
       .pipe(map(dtos => dtos.map(toOrder)));
   }
   ```
4. **Runtime validation at the boundary for untrusted responses.** When the backend is third-party or schema-uncertain, parse with Zod and throw a typed error on mismatch. For first-party trusted backends with a shared contract, type-only is acceptable.
5. **Errors are typed.** Define a hierarchy under `core/errors/`:
   - `ApiError` (base) — has `code`, `message`, `correlationId`.
   - `NotFoundError`, `ValidationError`, `UnauthorizedError`, `ForbiddenError`, `ServerError`.
   The error interceptor (8FA-NG-08) maps `HttpErrorResponse` → typed error before it surfaces to component code. Components MUST NOT inspect raw `HttpErrorResponse` objects.
6. **Correlation IDs propagate.** A correlation interceptor adds `X-Correlation-Id: <uuid>` to every outbound request and includes it in every `ApiError`. This mirrors 8FA-OBS-01.
7. **Auth interceptor is the only place tokens are read.** The interceptor reads from `AuthService`, attaches the `Authorization` header, and handles 401 refresh-and-retry. Components and feature services NEVER read auth tokens directly.
8. **Idempotency keys for mutations.** POST / PUT / PATCH that create or modify state attach `X-Idempotency-Key: <uuid>` per call. The mutation method generates the key once per logical operation and re-uses it on retry.
9. **No business logic in API services.** API services translate, validate, and add transport concerns only. Combining results or applying business rules belongs in a slice service one level up (`OrdersService`) that consumes `OrdersApiService`.
10. **Query / mutation pattern.**
    - **Queries** return signals via a thin wrapper helper exposing `data`, `isLoading`, `error` signals.
    - **Mutations** return a `mutate` signal/function that triggers the request and exposes `isLoading`, `error`, `data` signals. Optimistic updates are explicit and accompanied by a rollback path on error.
11. **Cancellation on navigation / destroy.** Long-running requests MUST be cancelled via `takeUntilDestroyed()` or query helper's automatic cancellation tied to the component's `DestroyRef`.
12. **Pagination, filtering, and sorting are server-driven by default.** Client-side filtering of large result sets is forbidden. The API contract carries `?page=`, `?pageSize=`, `?sort=`, `?filter[…]=` parameters.

## Design guardrails

1. **Single Responsibility (S):** API services do transport, parsing, and error mapping — nothing else.
2. **Dependency Inversion (D):** Components depend on slice services (or query hooks), not on `HttpClient` directly.
3. **Liskov (L):** A real API service and its test mock return the same shape, throw the same error types, and respect the same Observable completion semantics.

## Verification

- `rg "HttpClient" src/app/features --files-with-matches | rg -v "api\\.service\\.ts"` returns 0 hits.
- `rg "HTTP_INTERCEPTORS" src/app` returns 0 hits in new code.
- `rg "as any" src/app/**/*api*.ts` returns 0 hits.
- Every API service method returns a domain type, not a DTO type (reviewer check).

## Companions

8FA-NG-05 (state), 8FA-NG-08 (errors), 8FA-NG-06 (auth context), 8FA-NODE-03 (server error patterns), 8FA-INTEGRATIONS-01 (idempotency), 8FA-OBS-01.

## Owner persona

Senior Engineer (per-slice API service) + Senior Architect (cross-cutting interceptor stack and error hierarchy).
