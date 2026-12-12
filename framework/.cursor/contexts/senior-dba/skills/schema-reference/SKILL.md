# Skill: schema-reference

## Purpose

Answer any question about what tables exist, what columns they have, what enum values are valid, what indexes exist, and how tables relate to each other. All knowledge is derived from `src/drizzle/schema.ts`.

## When to use

- "What table stores X?"
- "What columns does Y have?"
- "Show me the schema for Z"
- "What are the valid status values for CRO tests?"
- "How is clientId related to agencyId?"
- "Does table X have a createdAt column?"

---

## Step-by-step

### Step 1 — Identify the table(s) being asked about

Use the domain → table index below to pinpoint the right table(s) without reading the full schema file.

### Step 2 — Read the exact columns

Read the relevant section of `src/drizzle/schema.ts` if precision is needed, or answer from the schema index below.

### Step 3 — Present the answer with:
- Table name (MySQL name, not TypeScript export name if different)
- Column names, types, nullability, defaults
- Enum values where applicable
- Indexes and unique constraints
- Related tables (FK-style relationships, even though MySQL FKs are not declared in Drizzle)

---

## Full Schema Index

> Source of truth: `src/drizzle/schema.ts`. Use `Read` on that file for columns not listed below.

### `users`
MySQL name: `users` | TypeScript: `users`
**Purpose:** All platform users across all tenants.
**Key columns:** `id` (PK int AI), `openId` (varchar 64, unique), `name`, `email` (varchar 320), `loginMethod`, `role` enum(`8fa_admin | client_admin | client_member`), `isActive`, `lastLoginAt`, `portalAccessEnabled`, `notificationPreferences` (json), `clientId` (int), `agencyId` (int), `passwordHash`, `isSuperAdmin`, `inviteToken`, `inviteTokenExpiresAt`, `inviteStatus` enum(`pending | active | disabled`), `createdAt`, `updatedAt`, `lastSignedIn`
**Indexes:** unique on `openId`
**Related:** `clients.id` (via `clientId`), `agencies.id` (via `agencyId`), `agencyUsers` (junction)

### `clients`
MySQL: `clients`
**Purpose:** One row per agency client. The `services` JSON array is the canonical active-service list.
**Key columns:** `id`, `name`, `slug` (unique), `logoUrl`, `primaryColor`, `serviceType` enum(`cro|geo|both|email|ecommerce|seo|general`), `services` (json string[]), `agencyId`, `parentClientId` (nullable — sub-client support), `isActive`, `clientNotificationsEnabled`, `clientSlackChannelId`
**Indexes:** unique on `slug`
**Note:** `serviceType` is kept for backwards compatibility; `services` JSON is the source of truth for tab routing.

### `agencies`
MySQL: `agencies`
**Purpose:** Top-level multi-tenant entities.
**Key columns:** `id`, `name`, `slug` (unique), `logoUrl`, `planTier` enum(`starter|growth|pro`), `isActive`, `primaryDomain`, `ownerEmail`, `googleOAuthClientId`, `googleOAuthClientSecret`, `shopifyPartnerToken`, `shopifyPartnerOrgId`, `fromEmail`, `fromName`, `webhookApiKey`

### `agencyUsers`
MySQL: `agencyUsers`
**Purpose:** Junction between users and agencies with role.
**Key columns:** `id`, `agencyId`, `userId`, `role` enum(`admin|account_manager|specialist|viewer`), `assignedClientIds` (json int[]), `isActive`, `invitedAt`, `acceptedAt`

### `client_integrations`
MySQL: `client_integrations`
**Purpose:** All third-party API credentials per client. One row per client.
**Integration groups:** Monday, GA4/GSC (service-account credentials), Shopify, Google Ads (customer ID + OAuth), Meta Ads, CallRail, Figma, Slack (webhooks + PM agent channels), Klaviyo (manual key + OAuth), ClickUp, Google OAuth, Microsoft Teams
**Key columns (selected):** `clientId`, `agencyId`, `shopifyStoreDomain`, `shopifyAccessToken`, `ga4PropertyId`, `googleClientEmail`, `googlePrivateKey`, `klaviyoApiKey`, `klaviyoAccessToken`, `klaviyoRefreshToken`, `metaAdsAccountId`, `metaAdsAccessToken`, `slackDigestEnabled`, `teamsWebhookUrl`

### `agency_credential_vault`
MySQL: `agency_credential_vault`
**Purpose:** AES-256-GCM encrypted credential store. Replaces hardcoded env vars.
**Key columns:** `agencyId`, `clientId` (nullable = agency-level), `integration` (varchar 50), `credentialKey`, `encryptedValue`, `iv` (hex), `isActive`, `lastTestedAt`, `lastTestStatus` enum(`ok|error|untested`)

### `cro_tests`
MySQL: `cro_tests`
**Purpose:** Individual A/B / multivariate tests managed in the CRO pipeline.
**Status lifecycle:** `needs_approval → scheduled → approved → running → completed | paused`
**Key columns:** `clientId`, `agencyId`, `testName`, `pageType`, `element`, `hypothesis`, `testVariations`, `wireframeUrl`, `evidenceImages` (json), `status` enum(above), `startDate`, `endDate`, `winner`, `rawUplift`, `primaryMetric`, `clientResultSummary`, `revenueImpact`, `approvalStatus` enum(`pending|approved|changes_requested`), `staleNudgeSent`, `significanceNotified`, `completionNotified`

### `campaign_items`
MySQL: `campaign_items`
**Purpose:** Campaign cards for both CRO (`screenType=cro`) and SEO/GEO (`screenType=geo`) pipelines.
**Key columns:** `clientId`, `agencyId`, `sprintId` (nullable for GEO), `screenType` enum(`cro|geo`), `itemType` enum(ab_test|multivariate|lp_test|upsell_test|content|citation|reddit|ranking), `title`, `status` (large enum covering CRO + SEO lifecycles + roadmap v2), `figmaUrl`, `docUrl`, `trafficSplit`, `confidenceLevel`, `upliftPercent`, `approvedBy`, `sortOrder`, `mondayTaskId`, `aiDebrief`

### `campaign_sprints`
MySQL: `campaign_sprints` | **Purpose:** 2-week CRO sprint cycles.
**Key columns:** `clientId`, `agencyId`, `sprintNumber`, `name`, `startDate`, `endDate`

### `geo_citations`
MySQL: `geo_citations` | **Purpose:** GEO/AEO citation source tracking.
**Key columns:** `clientId`, `agencyId`, `citationSource`, `status` enum(`live|pending|not_indexed`), `query`, `lastCheckedAt`

### `keyword_rankings`
MySQL: `keyword_rankings` | **Purpose:** Current keyword position snapshot.
**Key columns:** `clientId`, `agencyId`, `keyword`, `position`, `previousPosition`, `targetUrl`, `searchVolume`, `difficulty`, `source` (default `ahrefs`), `reportedAt`

### `keyword_ranking_history`
MySQL: `keyword_ranking_history` | **Purpose:** Append-only position history.
**Key columns:** `clientId`, `agencyId`, `keyword`, `position`, `recordedAt`
**Note:** Auto-written by `upsertKeywordRanking` — one row per keyword per date.

### `approvals`
MySQL: `approvals` | **Purpose:** Generic approval items.
**Key columns:** `clientId`, `agencyId`, `title`, `approvalType` enum(`cro_test|copy|strategy|design|other`), `figmaUrl`, `status` enum(`pending|approved|rejected|cancelled`), `submittedBy`, `reviewedBy`, `reviewedAt`, `reviewNotes`

### `approval_tokens`
MySQL: `approval_tokens` | **Purpose:** Magic-link tokens for approval deep-links.
**Key columns:** `token` (varchar 64, unique), `entityType` enum(`cro_test|content_approval`), `entityId`, `clientId`, `agencyId`, `createdBy`, `expiresAt`, `usedAt`

### `approval_comments`
MySQL: `approval_comments` | **Purpose:** Comment thread on approvals (admin, client, anonymous).
**Key columns:** `entityType` enum(`cro_test|content_approval`), `entityId`, `clientId`, `agencyId`, `authorId` (nullable = anonymous), `authorRole` enum(`admin|client|anonymous`), `authorName`, `body`

### `notifications`
MySQL: `notifications` | **Purpose:** In-app notification inbox.
**Key columns:** `clientId`, `agencyId`, `userId` (nullable = broadcast), `title`, `body`, `notificationType` enum(task_done|approval_created|approval_resolved|weekly_digest|monday_webhook|system|campaign_approved|campaign_changes_requested|cro_approved|cro_changes_requested), `isRead`, `sourceType`, `sourceId`

### `notification_settings`
MySQL: `notification_settings` | **Purpose:** Global master switch + per-trigger outbound config.
**Key columns:** `agencyId`, `triggerKey` (e.g. `master`, `status_change`, `stale_nudge`), `label`, `enabled`, `channel`, `deliverySystem` enum(`slack|email|both|none`), `messageTemplate` (json), `group` enum(`internal|client`)

### `notification_log`
MySQL: `notification_log` | **Purpose:** Audit log of every outbound Slack notification.
**Key columns:** `clientId`, `agencyId`, `deliverableId`, `deliverableType`, `triggerType`, `channel`, `messageTs` (Slack thread ts), `sentAt`

### `metric_snapshots`
MySQL: `metric_snapshots` | **Purpose:** Platform metric cache refreshed by cron.
**Key columns:** `clientId`, `agencyId`, `platform` enum(`google_ads|meta_ads|callrail|ga4|gsc|shopify`), `metricKey`, `metricValue` (decimal 20,4), `metricValueText`, `dimensionKey`, `dimensionValue`, `periodStart`, `periodEnd`, `granularity` enum(`daily|weekly|monthly|total`), `fetchedAt`
**Index:** `idx_metric_snapshots_client_platform_key_period` on `(clientId, platform, metricKey, periodStart)`

### `watchdog_rules`
MySQL: `watchdog_rules` | **Purpose:** Per-client metric alert rules.
**Key columns:** `clientId`, `agencyId`, `platform` enum(same as metric_snapshots), `metricKey`, `condition` enum(`drops_below|rises_above|drops_by_pct|rises_by_pct`), `threshold`, `windowDays`, `isActive`, `notifySlack`, `notifyEmail`, `lastFiredAt`

### `watchdog_alerts`
MySQL: `watchdog_alerts` | **Purpose:** Fired alert log.
**Key columns:** `ruleId`, `clientId`, `agencyId`, `metricKey`, `platform`, `triggeredValue`, `threshold`, `condition`, `message`, `isAcknowledged`, `acknowledgedBy`, `acknowledgedAt`, `firedAt`

### `client_health_snapshots`
MySQL: `client_health_snapshots` | **Purpose:** Composite churn risk score history.
**Key columns:** `clientId`, `agencyId`, `churnScore` (0–100), `riskLevel` enum(`low|moderate|high|critical`), `signals` (json SignalResult[]), `unacknowledgedAlerts`, `activeRules`, `topSignalLabel`, `scoreTier` (varchar — 5-tier: low|moderate|high|critical|upsell_ready), `upsellScore`, `upsellSignals` (json), `previousScore`, `scoreDelta`, `evaluatedAt`

### `reports`
MySQL: `reports` | **Purpose:** Generated client reports.
**Key columns:** `clientId`, `agencyId`, `token` (unique, public URL), `periodStart`, `periodEnd`, `periodLabel`, `periodType` enum(`monthly|quarterly|custom`), `status` enum(`draft|generating|ready_for_review|approved|delivered|failed`), `executiveSummary` (json), `metadata` (json), `clientLogoUrl`, `agencyLogoUrl`, `brandColor`, `approvedAt`, `approvedBy`, `deliveredViaEmail`, `failureReason`

### `report_sections`
MySQL: `report_sections` | **Purpose:** Individual sections of a report.
**Key columns:** `reportId`, `clientId`, `agencyId`, `sectionType` enum(cover|executive_summary|section_divider|metric_grid|line_chart|bar_chart|keyword_wins|cro_results|deliverables_log|forward_plan|custom_slide|ads_summary|ecom_summary|calls_summary|email_summary), `sectionKey`, `title`, `dataJson`, `narrativeGenerated`, `narrativeFinal`, `narrativeSource` enum(`ai|human`), `isVisible`, `sortOrder`, `dataFlagged`, `pulledAt`, `pullDurationMs`, `pullFailed`, `pullError`

### `client_bible`
MySQL: `client_bible` | **Purpose:** Strategic AI context per client (one row, unique clientId).
**Key columns:** `clientId` (unique), `agencyId`, `goals`, `primaryKpi` enum(revenue|roas|organic_traffic|conversions|leads|calls|rankings|brand_awareness|custom), `tonePreference` enum(punchy|professional|data_forward|narrative_first|executive_brief), `reportingContacts` (json [{name,role,email,personalityNote}]), `sensitivities`, `highlightPriorities`, `competitorContext`, `clientPersonality`, `agencyVoiceNotes`, `onboardingNotes`

### `clientProfiles`
MySQL: `clientProfiles` | **Purpose:** Rich structured client profile (Client Bible V2).
**Key columns:** `clientId` (unique), `agencyId`, `industry`, `subVertical`, `businessModel`, `revenueRange`, `contractStartDate`, `contractRenewalDate`, `monthlyRetainerAmount`, `primaryContact`, `decisionMaker`, `mainCompetitors`, `marketPosition`, `uniqueValueProp`, `brandVoice`, `avoidWords`, `preferredPhrases`, `ecommercePlatform`, `cms`, `analyticsStack`, `completionScore`

### `slack_messages`
MySQL: `slack_messages` | **Purpose:** Ingested Slack messages with sentiment.
**Key columns:** `clientId`, `agencyId`, `channelId`, `slackTs`, `userId`, `userName`, `senderType` enum(`agency|client|bot|unknown`), `text`, `sentiment` enum(`positive|neutral|negative|at_risk`), `sentimentScore`, `isAtRisk`, `atRiskPhrases` (json), `responseTimeMs`, `isUnanswered`, `messageTs`

### `email_threads`
MySQL: `email_threads` | **Purpose:** Inbound email messages via Postmark.
**Key columns:** `clientId`, `agencyId`, `messageId` (RFC 2822, unique), `threadId`, `subject`, `senderEmail`, `bodyText` (longtext, quoted replies stripped), `bodyTextRaw` (longtext), `sentimentScore` (float -1.0 to 1.0), `sentimentLabel` enum(`positive|neutral|concerned|at_risk`), `taskCreated`, `taskId`, `silenceAlertSent`, `receivedAt` (bigint epoch ms)

### `integration_sync_cache`
MySQL: `integration_sync_cache` | **Purpose:** KV cache of last API fetch result per integration.
**Key columns:** `agencyId`, `clientId`, `integration` (varchar 64), `dataKey` (varchar 128), `payload` (longtext), `isMock`, `status` enum(`ok|error|pending`), `syncedAt`

### `call_recordings`
MySQL: `call_recordings` | **Purpose:** Call recording with transcript and AI analysis.
**Key columns:** `clientId`, `agencyId`, `integrationId`, `providerSlug`, `externalId`, `title`, `meetingDate` (bigint epoch ms), `durationSeconds`, `hostEmail`, `recordingUrl`, `attendees` (json), `transcriptSegments` (json), `transcriptText` (longtext), `summaryMarkdown` (longtext), `actionItems` (json), `sentimentPositive/Neutral/Negative` (float), `speakerAnalytics` (json)

### `platform_config`
MySQL: `platform_config` | **Purpose:** Single-row (id=1) white-label settings.
**Key columns:** `platformName`, `platformDomain`, `defaultFromEmail`, `defaultFromName`, `supportEmail`, `logoUrl`

### `admin_whitelist`
MySQL: `admin_whitelist` | **Purpose:** Emails auto-promoted to 8fa_admin on first login.
**Key columns:** `email` (unique), `note`, `addedBy` (userId), `addedAt`

### `agency_onboardings`
MySQL: `agency_onboardings` | **Purpose:** Agency provisioning tracker.
**Key columns:** `agencyId`, `createdBy`, `status` enum(`provisioning|active|complete`), `taskManagementTool`, `commsPlatform`, `kickoffScheduledAt`, `completedAt`

### `mcpAccessTokens`
MySQL: `mcpAccessTokens` | **Purpose:** API tokens for MCP server access.
**Key columns:** `agencyId`, `userId`, `tokenHash` (sha256, unique), `tokenLabel`, `scopes` (json), `isActive`, `lastUsedAt`, `expiresAt`

### `signal_registry`
MySQL: `signal_registry` | **Purpose:** Catalog of scorable signals.
**Key columns:** `key` (unique), `label`, `source`, `unit`, `direction` (default `higher_is_better`), `isCustom`, `agencyId`

### `agency_scoring_config`
MySQL: `agency_scoring_config` | **Purpose:** Dimension weights for churn scoring per agency.
**Key columns:** `agencyId` (unique), `performanceWeight` (default 40), `engagementWeight` (default 20), `relationshipWeight` (default 15), `riskProfileWeight` (default 25). Must sum to 100.

### `user_impersonation`
MySQL: `user_impersonation` | **Purpose:** Tracks active super-admin impersonation.
**Key columns:** `userId` (PK), `impersonatingAgencyId`

### `__drizzle_migrations`
MySQL: `__drizzle_migrations` | **Purpose:** Drizzle migration tracking.
**Key columns:** `id` (bigint AI), `hash` (migration file hash or name), `created_at` (bigint epoch ms)

---

## Hard Rules

1. **Never invent column names.** If unsure, read `src/drizzle/schema.ts` directly before answering.
2. **Always include `clientId` in queries.** Omitting it is a data scoping bug.
3. **Enum values are exact.** Always quote them from the schema, never paraphrase.
