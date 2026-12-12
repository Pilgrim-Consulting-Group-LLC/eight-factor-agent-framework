# 8FA-CS-09 — Background jobs, queues, schedules (Hangfire / ABP)

**Stack:** ABP `IBackgroundJobManager`, Hangfire (default ASP.NET Zero classic background runtime), `*Job : BackgroundJob<TArgs>`
**Evidence:** `*.Application/Jobs/`, `*.Web.Host/Startup.cs` Hangfire registration, recurring job registrations in `*Module.PostInitialize()`
**Enforcement:** `peer-review` + `manual-audit:quarterly` (Hangfire dashboard auth review) + `automated:roslyn` (tenant-context propagation scan)

## Intent

Background jobs are how the app does work outside the request/response cycle: emails, report generation, third-party syncs, scheduled cleanups. Standardize the job shape so jobs are idempotent, observable, and scoped correctly to tenant + user context.

## Rules

1. **Jobs derive from `BackgroundJob<TArgs>`** with a typed argument:
   ```csharp
   public class SendOrderConfirmationJob : BackgroundJob<SendOrderConfirmationArgs>, ITransientDependency
   {
       private readonly IEmailSender _email;
       private readonly IRepository<Order, long> _orderRepo;

       public SendOrderConfirmationJob(IEmailSender email, IRepository<Order, long> orderRepo)
       {
           _email = email;
           _orderRepo = orderRepo;
       }

       public override async Task ExecuteAsync(SendOrderConfirmationArgs args)
       {
           var order = await _orderRepo.GetAsync(args.OrderId);
           await _email.SendAsync(args.RecipientEmail, "Your order", $"Order #{order.Id} confirmed.");
       }
   }
   ```
   `*Args` classes are POCOs in `*.Application/Jobs/Args/`.
2. **Jobs are queued via `IBackgroundJobManager`.**
   ```csharp
   await _backgroundJobManager.EnqueueAsync<SendOrderConfirmationJob, SendOrderConfirmationArgs>(
       new SendOrderConfirmationArgs { OrderId = order.Id, RecipientEmail = customer.Email });
   ```
3. **Recurring jobs are registered in `*Module.PostInitialize()`** using ABP's recurring-job API or Hangfire's `RecurringJob.AddOrUpdate`:
   ```csharp
   RecurringJob.AddOrUpdate<DailyReportJob>(
       "DailyReports",
       job => job.ExecuteAsync(default),
       Cron.Daily(2));  // 02:00 UTC
   ```
4. **Every job is idempotent.** A job MUST be safe to re-run. Hangfire retries on failure — idempotency keys, "already processed" checks, or upsert semantics ensure re-runs don't duplicate side effects. This is the same discipline as 8FA-INTEGRATIONS-01.
5. **Jobs run in their own UoW.** `BackgroundJob<T>.ExecuteAsync` is wrapped in a UoW automatically.
6. **Tenant + user context propagates.** ABP captures `AbpSession` state (TenantId, UserId) and re-applies it inside `ExecuteAsync`. Jobs that need to operate as host explicitly open a `IAbpSession.Use(...)` scope.
7. **Long-running jobs are split into shorter jobs.** A 30-minute job is fragile: a deploy in the middle kills it. Split into chunks; re-enqueue with a continuation token if more remain. Job duration ≤ 5 minutes is the default budget.
8. **Job failures are retried with exponential backoff.** Hangfire's default retry policy is 10 attempts. Tune via `[AutomaticRetry(Attempts = 5)]` when 10 is wasteful (permanent-failure scenarios).
9. **Permanent failures are logged and dead-lettered.** A monitoring alert fires when a job lands in Hangfire's "Failed" queue.
10. **The Hangfire dashboard is auth-protected.** NEVER ship the dashboard publicly accessible.
11. **Scheduled jobs vs queued jobs vs delayed jobs are distinct.**
    - **Queued** — enqueued in response to a user action; runs ASAP. Use `EnqueueAsync<TJob, TArgs>(args)`.
    - **Scheduled** — recurring (cron). Registered in `*Module.PostInitialize()`.
    - **Delayed** — enqueued to run at a specific future time. `EnqueueAsync<TJob, TArgs>(args, delay: TimeSpan.FromMinutes(5))`.
12. **Outbound integrations from jobs follow 8FA-INTEGRATIONS-01.** Cite 8FA-INTEGRATIONS-01 in the job's class-level comment when the job calls a third party.
13. **Jobs respect tenant scoping.** The `SetTenantId` scope from R6 enforces this; verify in tests.
14. **Hangfire uses SQL Server storage by default.** For high-throughput needs, configure Redis storage. Document the choice in `Startup.cs`.

## Design guardrails

1. **Single Responsibility (S):** One job, one responsibility. A job that reads orders, sends emails, AND updates inventory is three jobs.
2. **Idempotency is the discipline that makes background jobs safe.** It's not optional; it's the contract.

## Verification

- Every job class has a sibling `*JobTests.cs` exercising idempotency (run the job twice with same args → same outcome).
- `rg "EnqueueAsync<" aspnet-core/src --type cs` — every match is reviewed for tenant context propagation.
- Hangfire dashboard is auth-protected in production (documented in deployment runbook).

## Companions

8FA-CS-04 (AppService enqueues), 8FA-CS-08 (UoW, events), 8FA-INTEGRATIONS-01 (outbound discipline), 8FA-OBS-01 (correlation IDs).

## Owner persona

Senior Architect (job-vs-AppService split) + Senior Engineer (per-job implementation, idempotency).
