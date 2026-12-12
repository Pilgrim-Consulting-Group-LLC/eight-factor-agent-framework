# 8FA-CS-13 — AI-friendliness invariants for ABP code

**Stack:** Every C# file in `aspnet-core/src/`
**Evidence:** File sizes, namespace patterns, type-narrowness, attribute presence across the entire backend tree
**Enforcement:** `automated:ci-filesize` + `automated:roslyn` + `peer-review`

## Intent

LLM-driven development on ABP code requires specific invariants that the framework's conventions don't automatically enforce. The list below is the minimum set of mechanical rules that keeps the codebase rewritable by an AI agent without hallucination. Companion to 8FA-NG-12 (Angular) and 8FA-AI-01 (output validation).

## Rules

1. **File-size ceilings (hard limits).**
   - `*AppService.cs`: 400 LOC hard limit. AppServices over the limit are split by sub-concept.
   - Domain entities: 300 LOC hard limit.
   - Domain services / managers: 400 LOC hard limit.
   - Controllers: 200 LOC hard limit.
   - `IEntityTypeConfiguration<T>` classes: 200 LOC hard limit.
   - `Startup.cs` / `Program.cs`: 300 LOC hard limit; extract to extension methods aggressively.
   **Why:** files over ~300–400 LOC start losing structural fidelity in LLM context windows.
2. **One public type per file, filename matches the type** (8FA-CS-12 R2–R3). **Why:** AI agents predict file location from type name.
3. **Namespaces match folder paths exactly** (8FA-CS-12 R4). **Why:** ABP's reflection scanning depends on this; AI agents writing `using` directives depend on this.
4. **No `dynamic`, no reflection-based property access into untyped objects** (8FA-CS-02 R8). **Why:** AI agents cannot reason through dynamic property access.
5. **Every AppService method has explicit `[AbpAuthorize(...)]` or `[AbpAllowAnonymous]`** (8FA-CS-04 R8 / 8FA-CS-07 R8). **Why:** an AI agent reading a method needs its authorization shape from the declaration alone.
6. **Permissions, settings, features, error codes are constants in dedicated files** (8FA-CS-07, 8FA-CS-10, 8FA-CS-08). **Why:** an AI agent needing to add a new permission has one file to modify.
7. **DTOs are POCOs with public getters/setters; no business logic in DTOs** (8FA-CS-04 R5, R15). **Why:** an AI agent reading a DTO file should not need to scan for behavior.
8. **AppService methods take ≤ 1 input DTO + optional `CancellationToken`** (8FA-CS-04 R4). **Why:** AI agents generating call sites get the shape right with one parameter.
9. **AppServices don't directly touch `DbContext`** (8FA-CS-06 R6). **Why:** the layer boundary is clear; "where is this query?" follows AppService → repo, not AppService → ad-hoc EF chain.
10. **Layer dependency direction is mechanically enforced** (8FA-CS-01 R2, 8FA-CS-02 R7). **Why:** layer violations cascade into untestable spaghetti; mechanical enforcement catches them at build time.
11. **XML doc comments on public service methods** (8FA-CS-12 R13). **Why:** the XML doc + method signature is the contract an AI agent reads before generating a call site.
12. **No singleton / static state in business code.** `DateTime.Now`, `Guid.NewGuid()` in domain logic are forbidden; use `IClock`, `IGuidGenerator`. **Why:** AI agents writing tests can't substitute statics; injectable collaborators are SOLID-DIP and AI-friendly simultaneously.
13. **Standards IDs in PR descriptions.** Every PR lists the CS-* IDs applied. **Why:** standards IDs are a compact way to communicate design decisions; future AI agents reading the history pick up context faster.
14. **AI-generated code is reviewed against this shard.** PRs significantly AI-generated cite 8FA-CS-13 explicitly in the completion report. (Companion: 8FA-AI-01.)

## Design guardrails

1. **The codebase is the prompt.** Every conventions decision shapes how an LLM agent will modify the code.
2. **Mechanical enforcement beats reviewer vigilance.** Every rule above that can become an analyzer SHOULD become one over time.

## Verification

- File-size scan in CI:
  ```bash
  find aspnet-core/src -name '*.cs' -not -path '*/Migrations/*' | xargs wc -l | awk '$1 > 400 && $2 != "total"'
  ```
  returns 0 lines.
- `rg "DateTime\\.(Now|UtcNow)|Guid\\.NewGuid\\(\\)" aspnet-core/src --type cs | rg -v "// CS-13-allow"` returns 0 hits.
- AppService methods without `[AbpAuthorize]` / `[AbpAllowAnonymous]` — NetArchTest or Roslyn assertion.
- AI-generated PRs cite 8FA-CS-13 in completion reports.

## Companions

8FA-CS-01, 8FA-CS-02, 8FA-CS-04, 8FA-CS-07, 8FA-CS-12, 8FA-NG-12 (Angular companion), 8FA-AI-01.

## Owner persona

Senior Architect (defines invariants) + Senior Standards Process Engineer (mechanizes them in analyzers).
