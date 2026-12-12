# Skill: Check compiler errors

Run the smallest compile / typecheck / lint commands that match the touched stack. Always work from the repo root unless [`../../REPO-COMMANDS.md`](../../REPO-COMMANDS.md) calls out a `cd src` requirement for a specific gate.

Default references (8figure stack: Node 24 + TypeScript Express + tRPC + Drizzle server, React 19 + Vite 7 client, MySQL 8):

- `src/server/...` → `pnpm lint && pnpm typecheck`; add `pnpm test src/server/<scope>` when behavior changed
- `src/client/...` → `pnpm lint && pnpm typecheck`; add `pnpm test src/client/<scope>` and `pnpm build` when risky
- `src/server/db/schema/...` or `drizzle/` migrations → `pnpm db:migrate:dry-run` (or `pnpm exec drizzle-kit generate` to inspect SQL first), then targeted Drizzle integration tests
- LLM call site touched → Vitest with mocked `LLMProvider` covering Zod parse + cost / latency budget (8FA-LLM-01)
- Outbound integration / webhook touched → Vitest with recorded fixtures: good signature / bad signature / replay / 429 / timeout (8FA-INTEGRATIONS-01)

See [`../../REPO-COMMANDS.md`](../../REPO-COMMANDS.md) for the canonical command list and CI gates.
