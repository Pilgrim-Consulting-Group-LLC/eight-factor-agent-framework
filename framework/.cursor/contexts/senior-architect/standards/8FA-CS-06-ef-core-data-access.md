# 8FA-CS-06 — EF Core data access (DbContext, repositories, migrations, query hygiene)

**Stack:** EF Core 8/9, ABP `IRepository<TEntity, TKey>` (default), `*Repository : MyProjectRepositoryBase<TEntity, TKey>` for specialized
**Evidence:** `*.EntityFrameworkCore/EntityFrameworkCore/MyProjectDbContext.cs`, `*.EntityFrameworkCore/EntityFrameworkCore/Configurations/`, `*.EntityFrameworkCore/Repositories/`, `*.EntityFrameworkCore/Migrations/`
**Enforcement:** `peer-review` + `automated:netarchtest` (Application-no-DbContext assertion) + `automated:migration-review`

## Intent

EF Core is the data-access layer for ASP.NET Zero classic. ABP wraps it with `IRepository<T, TKey>` to keep features persistence-agnostic, but the wrapping does not absolve the team from query hygiene, migration discipline, or schema-design rigor. Standardize how DbContext, configurations, repositories, and migrations are shaped.

## Rules

1. **One `DbContext` for the application.** ASP.NET Zero generates `MyProjectDbContext`. Do NOT split into multiple contexts speculatively. Multi-context is an Architect-level decision for genuinely-isolated subsystems.
2. **`DbSet<T>` for every aggregate root.** Children of an aggregate do NOT get their own `DbSet` — they're navigated to via the root. A `DbSet<OrderLine>` alongside `DbSet<Order>` signals a wrong aggregate boundary.
3. **EF configurations are explicit `IEntityTypeConfiguration<T>` classes.**
   ```csharp
   public class BookConfiguration : IEntityTypeConfiguration<Book>
   {
       public void Configure(EntityTypeBuilder<Book> b)
       {
           b.ToTable("Books");
           b.Property(x => x.Name).HasMaxLength(Book.MaxNameLength).IsRequired();
           b.HasIndex(x => new { x.TenantId, x.Name }).IsUnique().HasDatabaseName("IX_Books_TenantId_Name");
       }
   }
   ```
   Configurations live in `*.EntityFrameworkCore/EntityFrameworkCore/Configurations/{Feature}/` and are applied via `modelBuilder.ApplyConfigurationsFromAssembly(...)`. Inline `modelBuilder.Entity<Book>(b => ...)` calls in `OnModelCreating` are forbidden.
4. **Default repository (`IRepository<T, TKey>`) is sufficient for most CRUD.** Don't write a `BookRepository` class until you need a query method the default repo can't express cleanly.
5. **Specialized repositories live in `*.EntityFrameworkCore/Repositories/`** and implement an interface defined in `*.Core/`:
   ```csharp
   // Core/Features/Books/IBookRepository.cs
   public interface IBookRepository : IRepository<Book, long>
   {
       Task<List<Book>> GetActiveBooksWithAuthorsAsync(int tenantId, CancellationToken ct);
   }

   // EntityFrameworkCore/Repositories/BookRepository.cs
   public class BookRepository : MyProjectRepositoryBase<Book, long>, IBookRepository
   {
       public async Task<List<Book>> GetActiveBooksWithAuthorsAsync(int tenantId, CancellationToken ct)
       {
           return await GetAll()
               .Include(b => b.Author)
               .Where(b => b.TenantId == tenantId && !b.IsArchived)
               .AsNoTracking()
               .ToListAsync(ct);
       }
   }
   ```
6. **AppServices DO NOT chain `Include`/`Where`/`OrderBy` on `_repo.GetAll()` for non-trivial queries.** Promote to a specialized repository method. Exception: genuinely-trivial filters like `_repo.FirstOrDefaultAsync(b => b.Id == id)`.
7. **`AsNoTracking()` for read-only queries.** Any query whose result is mapped to a DTO and never modified MUST use `.AsNoTracking()`.
8. **Owned types for value objects.** Value objects (8FA-CS-03 R9) are configured as owned entities:
   ```csharp
   b.OwnsOne(x => x.Address, addr =>
   {
       addr.Property(a => a.Street).HasColumnName("Address_Street");
       addr.Property(a => a.City).HasColumnName("Address_City");
   });
   ```
9. **Migrations are generated, never hand-edited after deployment.** Workflow:
   - Edit the entity and the configuration.
   - `dotnet ef migrations add <Name> -p src/MyProject.EntityFrameworkCore -s src/MyProject.Web.Host`
   - Review the generated migration file. Fix the entity/config if the SQL is unexpected.
   - Commit entity change AND migration in the same PR.
   - NEVER edit a migration that has been applied to a deployed environment.
10. **Migrations are reversible OR document why not.** `Down()` should reverse `Up()`. Irreversible migrations carry: `// IRREVERSIBLE: column XYZ data is in table ABC. See ticket CS-1234.`
11. **Schema changes are additive (expand-then-contract).** Adding a column = nullable + default OR with a backfill migration. Renaming = add new + backfill + deprecate + drop in a later release.
12. **Indexes are named.** `b.HasIndex(...).HasDatabaseName("IX_Books_TenantId_Name")`. Auto-generated names are unintelligible in slow-query logs.
13. **Foreign keys carry explicit ON DELETE behavior.** Spell out `DeleteBehavior.Restrict`, `.Cascade`, `.SetNull`, or `.NoAction`. Default cascade is rarely what you want.
14. **Multi-tenancy filter discipline.** Code that disables the tenant filter (`CurrentUnitOfWork.DisableFilter(AbpDataFilters.MayHaveTenant)`) carries an inline justification comment and is reviewed in PR (8FA-CS-07 R3).
15. **Soft-delete filter discipline.** ABP applies the soft-delete filter automatically. Code that bypasses it explicitly disables inside a UoW scope and re-enables on exit.
16. **Connection strings come from configuration.** No hardcoded connection strings in code. `appsettings.json` (dev) + environment variables (prod) + Key Vault / AWS Secrets Manager for sensitive credentials.
17. **`DbContext` lifetime is scoped.** Do NOT inject `MyProjectDbContext` directly in AppServices. Use `IRepository<T>` / specialized repos.

## Design guardrails

1. **N+1 queries are bugs.** Lists with related data use `.Include()` or explicit `.Join`. A foreach over a list that issues one query per item ships only after a perf review.
2. **No raw SQL strings unless absolutely necessary.** When raw SQL is required, use `FromSqlInterpolated($"...")` (parameterized) and document why.
3. **Repositories return domain entities, not DTOs.** DTO mapping happens in the AppService (8FA-CS-04 R6).

## Verification

- `rg "DbContext|DbSet<" aspnet-core/src/*.Application --type cs` returns 0 hits.
- `rg "GetAll\\(\\)\\.Include|GetAll\\(\\)\\.Where" aspnet-core/src/*.Application --type cs` is reviewed for promotion to specialized repos.
- `rg "AsNoTracking\\(\\)" aspnet-core/src/*.EntityFrameworkCore --type cs` count is non-zero.
- Migration files are reviewed in PR for unexpected SQL.

## Companions

8FA-CS-01 (project layout), 8FA-CS-03 (entities), 8FA-CS-04 (AppService consumes repos), 8FA-CS-07 (multi-tenant filter), 8FA-DRIZZLE-01 (parallel TS/Drizzle patterns), 8FA-DATA-02, 8FA-DATA-04.

## Owner persona

Senior Architect (schema design, aggregate boundaries, cross-feature index strategy) + Senior Engineer (per-feature config, repo, migrations).
