# 8FA-TRPC-01 — tRPC v11 procedure and router patterns

**Stack:** tRPC v11 + Zod 3 — `src/server/modules/<slice>/router.ts`, `src/server/_core/trpc.ts`
**Source of truth:** `docs/plans/refactor/code-review.md` Part 3 (router-as-thin-shell) + Part 4 (typed contracts at boundaries)

## Intent

Make every tRPC router file in 8figure look the same: thin, declarative, and ≤ 200 LOC. The router parses input with Zod, calls a service method on the module's service, and shapes the response. No SQL. No business rules. No inline integration calls. The router is the **boundary between transport and use case** — and its size is a forcing function for keeping that boundary honest.

## Rules

1. **Every module's tRPC procedures live in `src/server/modules/<slice>/router.ts`.** A second router file (`<slice>/admin.router.ts`) is allowed when admin / public surfaces have different procedure sets — total combined ≤ 400 LOC for the module.
2. **Router files are ≤ 200 LOC.** Hard ceiling per 8FA-ARCH-03. If you're approaching 200 LOC, the service is doing too little (procedures are inlining business logic) or the slice has grown enough to subdivide.
3. **Procedure shape is uniform:**
   ```ts
   export const clientRouter = router({
     get: protectedProcedure
       .input(GetClientInput)
       .output(ClientDto)
       .query(async ({ input, ctx }) => ctx.services.clients.get(input.id)),

     create: protectedProcedure
       .input(CreateClientInput)
       .output(ClientDto)
       .mutation(async ({ input, ctx }) => ctx.services.clients.create(input)),
   });
   ```
   - `.input(...)` is **always** a Zod schema imported from `<slice>/types.ts` or `src/shared/schemas/`.
   - `.output(...)` is set whenever the response shape is non-trivial (not `void`, not a primitive). This gives the client a typed contract and catches accidental over-fetching.
   - The body is a **single line** delegating to `ctx.services.<module>.<method>(input)`. If the body needs branching, extract the branching to the service.
4. **Procedure base classes live in `_core/trpc.ts`:** `publicProcedure`, `protectedProcedure` (requires authenticated session), `adminProcedure` (requires admin role), `agencyProcedure` (requires agency-scoped session). Auth lives in middleware, not in procedure bodies.
5. **Context (`ctx`) carries `session`, `db`, and `services` (a `ServiceMap` injected at composition).** Routers do NOT read `ctx.db` directly — that would be SQL in the router. They go through `ctx.services.<module>.<method>(input)`.
6. **Input / output schemas are exported from `<slice>/types.ts`** and shared with the client (`src/client/features/<slice>/types.ts` re-exports the Zod schemas + `z.infer`-derived types). One schema file per slice; never inline `z.object({...})` inside a router file beyond trivial 2-field cases.
7. **Errors are typed.** Services throw domain errors (`NotFoundError`, `ValidationError`, `ForbiddenError`, `IntegrationError`) defined in `_core/errors.ts`. A central tRPC error formatter (in `_core/trpc.ts`) maps domain errors to `TRPCError` codes (`NOT_FOUND`, `BAD_REQUEST`, `FORBIDDEN`, `BAD_GATEWAY`). Routers do not `throw new TRPCError` themselves.
8. **No top-level side effects.** A router file imports `router`, `procedure`, the service map, and the input/output schemas — it does not call `cron.schedule`, open a DB connection, or instantiate an SDK client at module load. All side effects happen in the composition root.
9. **AppRouter assembly:** `src/server/_core/app-router.ts` imports each module's router and assembles them by namespace:
   ```ts
   export const appRouter = router({
     clients: clientRouter,
     metrics: metricRouter,
     watchdog: watchdogRouter,
     // ...
   });
   export type AppRouter = typeof appRouter;
   ```
   The `AppRouter` type is exported for the client (`src/client/lib/trpc.ts`).
10. **Pagination, sorting, and filtering use shared schemas.** `PaginationInput`, `CursorPaginationInput`, `SortInput` live in `src/shared/schemas/pagination.ts` and are composed (`.merge`) into procedure inputs. Reinventing pagination per slice is forbidden.

## Design guardrails

1. **A router file you can't read end-to-end in 30 seconds is too long.** Split or push logic into the service.
2. **`.output(...)` is cheap insurance.** It costs nothing to type and catches both server-side over-fetching and client-side type drift.
3. **Don't be clever in routers.** A router is the boring file. The interesting logic — orchestration, validation beyond shape, error handling — lives in services. If a reviewer is intrigued by router code, the router is wrong.

## Verification

- `wc -l src/server/modules/*/router.ts | awk '$1 > 200 {print}'` returns 0 lines.
- `rg "db\\.(select|insert|update|delete)\\(|drizzle\\(" src/server/modules/*/router.ts` returns 0 hits.
- `rg "throw new TRPCError" src/server/modules/*/router.ts` returns 0 hits.
- Every procedure has `.input(<ZodSchema>)`. Every non-trivial procedure has `.output(<ZodSchema>)`.
- Every procedure body fits on one line (or two with formatting), delegating to a service.

## Owner persona

Senior Architect (procedure-base classes, error mapping, AppRouter shape) + Senior Engineer (per-slice router file).

## Companions

8FA-ARCH-01 (modular monolith), 8FA-ARCH-03 (file-size ceilings), 8FA-ARCH-04 (composition / `ctx.services`), 8FA-DRIZZLE-01 (no SQL outside repos), 8FA-FE-04 (client-side tRPC integration).
