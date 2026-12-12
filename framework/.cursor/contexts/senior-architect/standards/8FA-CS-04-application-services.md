# 8FA-CS-04 — Application services (DTOs, validation, AutoMapper)

**Stack:** ABP `ApplicationService` / `AsyncCrudAppService`, DTOs in `*.Application.Shared`, AutoMapper profiles, FluentValidation or DataAnnotations
**Evidence:** `*.Application/Features/{Feature}/{Feature}AppService.cs`, `*.Application.Shared/Features/{Feature}/Dtos/`, `*.Application/Features/{Feature}/{Feature}MapProfile.cs`
**Enforcement:** `peer-review` + `automated:roslyn` (DbContext-in-Application scan, async-method-name check) + `automated:netarchtest`

## Intent

Application Services are the use-case layer. They orchestrate the domain to satisfy a single user-facing operation, mapping wire-format DTOs at the boundary. Standardize the AppService shape so each one is small, single-purpose, and trivially testable — and so the SPA-facing contract (consumed by 8FA-NG-04) stays clean.

## Rules

1. **One AppService class per aggregate or use-case cluster.** A class with > 12 public methods is a refactor candidate (split by sub-concept).
2. **AppServices derive from `ApplicationService`** (or `AsyncCrudAppService<TEntity, TDto, TPrimaryKey, ...>` for genuinely-CRUD features).
3. **AppService methods are `async Task<T>`.** Sync method signatures are forbidden in new code (8FA-CS-02 R13).
4. **Public methods take a single input DTO and return a single output DTO** (or `Task`). Multi-parameter signatures are forbidden:
   ```csharp
   // BAD
   public Task SubmitOrderAsync(long orderId, string note, bool sendEmail) { … }

   // GOOD
   public Task SubmitOrderAsync(SubmitOrderInput input) { … }
   ```
5. **DTOs live in `Application.Shared/Features/{Feature}/Dtos/`.** They are POCOs with public getters AND public setters. Naming: `BookDto`, `CreateBookInput`, `UpdateBookInput`, `BookListInput`, `GetBookForEditOutput`.
6. **DTO ↔ entity mapping uses AutoMapper profiles.** Each feature has a `*MapProfile.cs` in `Application/Features/{Feature}/`:
   ```csharp
   public class BookMapProfile : Profile
   {
       public BookMapProfile()
       {
           CreateMap<Book, BookDto>();
           CreateMap<CreateBookInput, Book>();
           CreateMap<UpdateBookInput, Book>().ForMember(d => d.Id, opt => opt.Ignore());
       }
   }
   ```
7. **Validation uses ABP's pipeline.** DataAnnotations for simple rules (`[Required]`, `[StringLength(128)]`). For complex / cross-field rules, implement `ICustomValidate` on the DTO OR write a FluentValidation `AbstractValidator<T>`. ABP's validation interceptor runs automatically — manual null-checks at the top of methods are redundant and forbidden.
8. **AppService methods MUST declare authorization explicitly.** `[AbpAuthorize(AppPermissions.Pages_Books_Create)]` on each method, or `[AbpAllowAnonymous]` for explicit opt-out. NEVER rely on implicit authentication.
9. **AppService methods are thin orchestration.** A typical method:
   ```csharp
   [AbpAuthorize(AppPermissions.Pages_Books_Create)]
   public async Task<BookDto> CreateAsync(CreateBookInput input)
   {
       var book = ObjectMapper.Map<Book>(input);
       book = await _bookManager.CreateAsync(book);
       return ObjectMapper.Map<BookDto>(book);
   }
   ```
   No SQL, no EF queries, no email sending, no audit logging — those are domain services, repositories, event handlers, or ABP cross-cutters.
10. **Repositories injected via constructor.** AppServices use `IRepository<TEntity, TKey>` for default-shape data access. For complex queries with joins or projections, define a `*Repository` specialization in `Core/` and implement in `EntityFrameworkCore/` (8FA-CS-06 R5) — never chain `GetAll().Include(...).Where(...)` in the AppService.
11. **Paging uses ABP's `PagedResultRequestDto` / `PagedResultDto<T>`.**
    ```csharp
    public class GetBooksInput : PagedAndSortedResultRequestDto
    {
        public string? Filter { get; set; }
    }
    public async Task<PagedResultDto<BookDto>> GetAllAsync(GetBooksInput input) { … }
    ```
12. **`CreateAsync` returns the full DTO** (not a bare `int` ID). Avoid follow-up GETs on the SPA side.
13. **Domain events are NOT raised by AppServices.** AppServices call domain services / entities; the entity raises the event.
14. **AppServices DO NOT call other AppServices.** Use the underlying domain service or entity.
15. **No business logic in DTOs.** DTOs are dumb data carriers.

## Design guardrails

1. **Single Responsibility (S):** An AppService method is one use case. If a method's name needs "And" (`SubmitAndNotifyAsync`), split it.
2. **Dependency Inversion (D):** AppServices depend on `IRepository<T>`, `IBookManager`, `IEmailSender`, `IClock` — never on EF DbContext or `SmtpClient`.
3. **Interface Segregation (I):** AppService interfaces in `Application.Shared/` expose only what the SPA consumes. Internal helper methods stay private.

## Verification

- `rg "DbContext|DbSet<" aspnet-core/src/*.Application --type cs` returns 0 hits.
- `rg "DateTime\\.Now|DateTime\\.UtcNow" aspnet-core/src/*.Application --type cs` returns 0 hits (use `IClock`).
- Every AppService method has explicit `[AbpAuthorize(...)]` or `[AbpAllowAnonymous]`.
- Every AppService method takes ≤ 1 input parameter besides `CancellationToken`.
- AppService method count per class ≤ 12.

## Companions

8FA-CS-03 (domain), 8FA-CS-05 (Web/API surface), 8FA-CS-07 (auth), 8FA-CS-08 (validation, exceptions), 8FA-CS-12 (naming), 8FA-NG-04 (Angular API integration).

## Owner persona

Senior Engineer (per-AppService) + Senior Architect (cross-AppService boundaries).
