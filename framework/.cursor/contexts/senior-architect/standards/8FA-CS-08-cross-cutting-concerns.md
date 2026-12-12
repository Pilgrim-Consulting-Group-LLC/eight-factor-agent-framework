# 8FA-CS-08 — Cross-cutting concerns (UoW, exceptions, validation, audit log, caching)

**Stack:** ABP `[UnitOfWork]`, `BusinessException`, `UserFriendlyException`, ABP audit log, ABP caching (`ICacheManager`)
**Evidence:** `*.Application/`, `*.Core/`, `*.Web.Host/Startup.cs` for global filter wiring
**Enforcement:** `peer-review` + `automated:roslyn` (SaveChangesAsync-in-Application scan, raw-Exception-throw scan, MemoryCache-use scan, Log.Logger-use scan)

## Intent

ABP provides industrial-strength implementations of the cross-cutting concerns that every enterprise app needs (transactions, exceptions, validation, audit, caching). The job is to USE them correctly and consistently — not roll your own.

## Rules

### Unit of Work (UoW)

1. **AppService methods are wrapped in a UoW automatically.** Repository writes inside the method are committed when the method exits successfully and rolled back on exception. **Don't manually call `SaveChangesAsync()`** — it confuses ABP's UoW lifecycle.
2. **Custom UoW boundaries via `IUnitOfWorkManager`.** When a non-AppService method needs UoW semantics:
   ```csharp
   using (var uow = _unitOfWorkManager.Begin())
   {
       await DoWorkAsync();
       await uow.CompleteAsync();
   }
   ```
3. **Avoid nested UoWs without explicit `RequiresNew`.** Nested `Begin()` calls join the outer UoW by default; a failed inner transaction does NOT roll back the outer. For genuine isolation, pass `TransactionScopeOption.RequiresNew`.
4. **Long-running operations don't hold UoW transactions open.** A method that calls an external API and waits inside a UoW is holding a SQL transaction. Split: do the I/O outside UoW, then commit DB changes inside a short UoW.

### Exceptions

5. **Domain failures use `BusinessException`.** Carries an error code (registered in `AppErrorCodes.cs`); ABP's exception filter maps to a localized message. SPA-side error mapping (8FA-NG-04, 8FA-NG-08) translates to typed `ApiError` subclasses.
6. **User-facing input failures use `UserFriendlyException`.** Carries a message shown verbatim. Use sparingly — prefer `BusinessException` with a code so the message is localizable.
7. **Infrastructure failures bubble.** Don't catch `SqlException` and rethrow as `Exception` — let it bubble to the global filter.
8. **The global exception filter handles uncaught exceptions:** logs with full context (correlation ID, tenant, user), returns the ABP-shaped error envelope, hides stack traces in production.

### Domain events

9. **Domain events fire inside the UoW; handlers run inside the same transaction.** When a handler MUST run outside the originating transaction, open a `RequiresNew` UoW or schedule a background job (8FA-CS-09).
10. **Event handlers are idempotent.** Handlers may re-run on retry; they MUST be safe to invoke twice with the same input.

### Validation

11. **DataAnnotations on DTOs for primitive rules** (`[Required]`, `[StringLength]`, `[Range]`, `[EmailAddress]`, `[RegularExpression]`).
12. **`ICustomValidate` for DTO-level cross-field rules.**
    ```csharp
    public class CreateBookInput : ICustomValidate
    {
        public void AddValidationErrors(CustomValidationContext context)
        {
            if (OutOfPrintDate.HasValue && OutOfPrintDate < PublishedDate)
                context.Results.Add(new ValidationResult(
                    "OutOfPrintDate must be after PublishedDate",
                    new[] { nameof(OutOfPrintDate) }));
        }
    }
    ```
13. **FluentValidation for complex rules** (DTO + repository checks). Register validators with DI; ABP's pipeline picks them up automatically.

### Audit log

14. **Audit log is on by default for AppService methods.** Configure scope in the module: `IsEnabled = true`, `IsEnabledForAnonymousUsers = false`.
15. **`[Audited]` and `[DisableAuditing]` for fine control.** Methods handling sensitive data (passwords, tokens) carry `[DisableAuditing]`.
16. **Audit log entries are queryable.** The `AbpAuditLogs` table is indexed on (TenantId, UserId, ServiceName, MethodName, ExecutionTime). Don't issue ad-hoc raw SQL against it in production code.

### Caching

17. **`ICacheManager` is the only caching surface.** Direct `IMemoryCache` use is forbidden in new code.
18. **Cache keys are typed and constants.** Cache name in a constant; per-entry key is a typed value.
19. **Cache TTL is explicit.** `cache.DefaultSlidingExpireTime = TimeSpan.FromMinutes(30);` — no implicit "cache forever" defaults.
20. **Cache invalidation is explicit on writes.**
    ```csharp
    public async Task<BookDto> UpdateAsync(UpdateBookInput input)
    {
        var book = ObjectMapper.Map<Book>(input);
        await _bookManager.UpdateAsync(book);
        _cacheManager.GetCache<long, BookDto>("Books").Remove(book.Id);
        return ObjectMapper.Map<BookDto>(book);
    }
    ```
21. **Distributed cache is configured for multi-instance deployments.** Redis is the default in ASP.NET Zero classic.

### Logging

22. **`ILogger<T>` is the only logging surface.** `Log.Logger.*` (Serilog static) is forbidden in new code outside the host-startup path.
23. **Log levels.** `LogTrace`/`LogDebug` for dev only; `LogInformation` for high-cardinality state changes; `LogWarning` for recoverable failures; `LogError` for unhandled exceptions; `LogCritical` for systemwide failures.
24. **Structured logging.** `_logger.LogInformation("Book {BookId} created by {UserId}", book.Id, AbpSession.UserId);` — never string-interpolated log messages. Structured properties are queryable.
25. **Correlation IDs propagate.** ABP attaches a correlation ID to each request automatically; logs MUST carry it.

## Design guardrails

1. **Single Responsibility (S):** A handler does one thing. Cross-aggregate orchestration via multiple events is the right shape.
2. **Open/Closed (O):** New cross-cutters are new ABP interceptors / new event handlers — not branches inside existing ones.

## Verification

- `rg "SaveChangesAsync\\(\\)" aspnet-core/src/*.Application --type cs` returns 0 hits.
- `rg "throw new Exception\\(" aspnet-core/src --type cs` returns 0 hits.
- `rg "Log\\.Logger\\." aspnet-core/src --type cs` returns 0 hits outside `Program.cs` / `Startup.cs`.
- `rg "MemoryCache" aspnet-core/src --type cs` returns 0 hits.
- Audit log table has rows after smoke test.

## Companions

8FA-CS-03 (domain events from entities), 8FA-CS-04 (validation on DTOs), 8FA-CS-09 (background-job handlers), 8FA-NG-08 (SPA error/loading/toast), 8FA-NODE-03 (parallel Node observability patterns).

## Owner persona

Senior Architect (cross-cutting policy) + Senior Engineer (per-method UoW / cache / log discipline).
