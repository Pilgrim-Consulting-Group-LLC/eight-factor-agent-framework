# Pattern lookup — situation → recommended starting set

> **Owner:** Architect · **Layer:** Agnostic (stack-specific IDs are cross-links)
> **Usage:** The `pattern-selection` skill consults this table at Step 3 (compose the candidate pool). The table doesn't replace Architect judgment — it makes the first pass mechanical so judgment is spent on edge cases, not obvious choices.
>
> Rows are keyed by *situation* (project classification + salient risk indicators). The recommended patterns are a **starting shortlist** that the Architect evaluates against the §3 factor table in `architectural-patterns.md`. Any pattern may be added or removed with explicit rationale; removing a pre-selected pattern requires §5 rejected-with-rationale in the output.

---

| Situation | Pre-selected candidates | Notes |
|-----------|------------------------|-------|
| Greenfield server module, single slice | 8FA-ARCH-01, 8FA-ARCH-02, 8FA-ARCH-04, 8FA-TRPC-01, 8FA-DRIZZLE-01 | Default stack envelope; all incumbent by convention |
| Greenfield server module with cross-tenant data | above + 8FA-SEC-02 (tenant isolation) | Tenant predicate required on all queries |
| Feature enhancement inside an existing slice | *Inherit incumbent patterns* — no new patterns unless named in background | Phase 4.4 rarely produces a new ADR for this type |
| Refactor — extract ports & adapters from a tightly coupled module | 8FA-ARCH-02, PATTERN-STRANGLER-FIG (for phased extraction), PATTERN-ANTI-CORRUPTION-LAYER | Phased extraction needs the strangler boundary |
| Migration from legacy module to new module | PATTERN-STRANGLER-FIG, PATTERN-ANTI-CORRUPTION-LAYER, 8FA-DEPLOY-01 (expand-contract) | Anti-corruption layer prevents domain leakage during cutover |
| New webhook *receiver* | 8FA-INTEGRATIONS-01, PATTERN-OUTBOX (for downstream emit), PATTERN-IDEMPOTENCY-KEY, PATTERN-ANTI-CORRUPTION-LAYER | Webhook receiver must be idempotent and translate external types |
| New webhook *emitter* with at-least-once delivery | PATTERN-OUTBOX, 8FA-INTEGRATIONS-01, 8FA-OBS-01, PATTERN-RETRY-WITH-BACKOFF | Outbox is load-bearing; observability traces the emit loop |
| New OAuth integration | 8FA-INTEGRATIONS-01, 8FA-SEC-01 (auth), PATTERN-ANTI-CORRUPTION-LAYER (token ↔ domain) | Token exchange is a translation boundary |
| New BFF for a different frontend (e.g. mobile) | PATTERN-BFF, 8FA-TRPC-01, 8FA-ARCH-02 (BFF as adapter on existing service ports) | BFF is a new slice that adapts existing server ports |
| LLM-driven feature with multiple model providers | 8FA-LLM-01, 8FA-ARCH-02 (LLM gateway as port), PATTERN-CIRCUIT-BREAKER, PATTERN-CACHE-ASIDE | Gateway pattern mandatory per 8FA-LLM-01 |
| New LLM feature, single provider, not multi-tenant | 8FA-LLM-01, 8FA-ARCH-02 | Circuit breaker aspirational; cache-aside only if read-heavy |
| Read-heavy reporting / dashboard feature | PATTERN-CQRS (read model only; no write-side CQRS), 8FA-DATA-04 (query optimization) | Write path stays unchanged; read model is a dedicated query service |
| Greenfield batch / pipeline job (cron/worker) | PATTERN-PIPES-AND-FILTERS, 8FA-NODE-06, PATTERN-IDEMPOTENCY-KEY, 8FA-OBS-01 | Pipeline stages are idempotent and observable |
| Platform uplift (Node version, ORM swap, etc.) | *No new patterns* — analyse consumers; apply PATTERN-ANTI-CORRUPTION-LAYER if the new platform API leaks into domain code | Uplift is infrastructure; business logic should be insulated |
| Spike / time-boxed exploration | *No pattern analysis* — Phase 4.4 skipped | Spike output is a decision, not production code |
| Bug fix | *No pattern analysis* — Phase 4.4 skipped | Architect notes "no architectural change" in impl plan |

---

## When to deviate from this table

Deviation is encouraged when:
- The table's pre-selected pattern clearly fails the **Bias-for-Simplicity** factor (8FA-SA-01): the pattern adds overhead the project doesn't need.
- The table doesn't have a row for the situation — add one and route to the Standards Process Engineer to keep the table current.
- A pre-selected pattern conflicts with an existing 8FA-* standard — cite the conflict in `architectural-patterns.md §6` and route to the SPE.

Deviations (additions or removals) are always logged in `architectural-patterns.md §4` (selected) or `§5` (rejected). Empty §5 is a hard-fail.
