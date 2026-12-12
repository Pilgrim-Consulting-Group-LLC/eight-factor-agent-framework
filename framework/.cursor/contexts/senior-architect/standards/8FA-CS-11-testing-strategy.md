# 8FA-CS-11 — Testing strategy (unit, integration, end-to-end)

**Stack:** xUnit (preferred), Shouldly or FluentAssertions, NSubstitute or Moq, ABP `AbpIntegratedTestBase<TStartupModule>`, Respawn for DB cleanup, optional Playwright for end-to-end
**Evidence:** `aspnet-core/test/*.Application.Tests/`, `aspnet-core/test/*.Web.Tests/`, `aspnet-core/test/*.Tests.Base/`
**Enforcement:** `automated:dotnet-test` + `automated:ci-coverage` (thresholds) + `peer-review`

## Intent

Tests are how the codebase stays AI-rewritable: every refactor either passes the same suite or the diff to the suite is small and reviewable. ABP's classic stack provides excellent test scaffolding (`AbpIntegratedTestBase` spins up an in-memory module loader); the discipline is to use it for the right tier and not pile up fragile E2E tests where AppService tests would do.

## Rules

1. **Test tiers.**
   - **Unit tests** — pure functions, value objects, domain-method invariants in isolation. Run in milliseconds. No DB, no HTTP, no DI. xUnit + FluentAssertions.
   - **AppService tests (integration tier)** — exercise an AppService against the full DI graph + an in-memory or transactional DB. **This is the dominant tier.** Inherits `AppTestBase` (which inherits `AbpIntegratedTestBase<MyProjectTestModule>`).
   - **Web tests** — exercise HTTP via `TestServer`. Reserved for endpoint-shape concerns (custom controllers, multipart, custom middleware).
   - **End-to-end (E2E)** — full app + real SPA + real DB. Reserved for critical journeys. Playwright preferred.
2. **Test base class hierarchy.**
   ```
   MyProjectTestBase                    — module loading, common DI overrides (clock, email sender)
     ↳ AppTestBase                       — AppService tests, DB setup/teardown
     ↳ ControllerTestBase                — Web/HTTP tests (rarely needed)
   ```
3. **AppService tests use the in-memory DB by default.** For tests needing genuine SQL behavior (raw SQL, migrations, indexes), opt into a dockerized SQL Server fixture — but keep this tier small.
4. **Each test method runs in a fresh DB state.** ABP test base tears down + re-seeds between tests OR uses transaction-rollback pattern. Tests do NOT depend on each other's state.
5. **Login as a specific user/tenant for tests that need session context.**
   ```csharp
   await LoginAsync(SpecifiedUserName);
   // or:
   AbpSession.UserId = ...; AbpSession.TenantId = ...;
   ```
6. **Tests assert on DTOs / behavior, not on EF entities directly.** A test that calls `_bookAppService.CreateAsync(input)` and asserts on the returned `BookDto` tests the use case. Checking `_dbContext.Books.FirstAsync()` is acceptable but secondary.
7. **Mocks honor LSP.** A mock `IEmailSender` returns the same shape and respects the same async semantics as the real implementation.
8. **Test naming follows Given-When-Then.** `Submit_GivenDraftOrder_ShouldChangeStatusToSubmitted` or `Should_Submit_When_Order_Is_Draft`.
9. **`[Theory]` with `[InlineData]` for parameterized cases.** One assertion per row is the default.
10. **`Should()` from FluentAssertions or Shouldly.** Pick one project-wide; don't mix.
11. **Coverage targets.**
    - Domain services + value objects: ≥ 90%.
    - AppServices: ≥ 75%.
    - Repositories (specialized): ≥ 70% — usually covered transitively by AppService tests.
    - Web controllers: ≥ 60%.
    - Coverage MUST NOT decrease on changed files in a PR.
12. **No `[Skip]` tests committed without an issue link.** A skipped test is a broken test; quarantine + fix budget is 24 h.
13. **No tests on private methods.** If a method is interesting enough to test, surface it on a domain service or refactor.
14. **`[Trait("Category", "Architecture")]` for architecture tests** (NetArchTest assertions). Run separately from the main suite if slow. CI runs both.
15. **CI runs the full suite on every PR.** `dotnet test --no-build --collect:"XPlat Code Coverage"` exits 0; coverage report uploaded; threshold gates fail the build on regression.

## Design guardrails

1. **Testability is the cleanest mechanical signal of SOLID-DIP.** A class that's hard to test in isolation is almost always tightly coupled.
2. **Single Responsibility (S):** Each test asserts one behavior. Tests with `// section A`, `// section B` are split.

## Verification

- `dotnet test` exits 0 with thresholds met.
- Every AppService class has a sibling `*AppServiceTests.cs` (or documented exception).
- `rg "\\[Fact" aspnet-core/test --type cs | wc -l` is non-trivial and growing.
- `rg "\\[Skip" aspnet-core/test --type cs` returns 0 hits without an issue link.

## Companions

8FA-CS-02 (architecture tests), 8FA-CS-03 (domain unit tests), 8FA-CS-04 (AppService tests), 8FA-CS-09 (job idempotency tests), 8FA-NG-09 (SPA testing), 8FA-QS-01, 8FA-QS-02.

## Owner persona

Senior Engineer (writes tests) + Senior QA (test plan + journey coverage + flake discipline).
