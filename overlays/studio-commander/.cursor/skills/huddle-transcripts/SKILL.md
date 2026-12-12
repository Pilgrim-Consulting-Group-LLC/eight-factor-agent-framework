---
name: huddle-transcripts
description: >-
  Pulls the latest Slack "Huddle notes" AI-summary canvases from the Pilgrim
  consulting workspace and syncs them into the Google Drive knowledge base, on
  demand. Use when the user asks to pull/sync/refresh/get the latest huddle
  transcripts or Slack huddle notes (e.g. "pull the latest huddle transcripts",
  "sync huddle notes", "get latest Slack huddle notes"). Also owns the
  interactive chat-HITL follow-through — sync, then scan for engineering
  action items and offer to build them as an initiative — triggered by
  "sync KB with slack huddles" or "sync huddle notes and implement".
---

# Huddle Transcripts

On-demand wrapper around an existing sync script. The script is the single
source of truth; this skill only tells the agent how to run it and interpret
the output. **Do not reimplement the fetch/upload logic here.**

## What it does

Runs the existing pipeline, which:

1. Fetches the latest "Huddle notes" canvases from the Pilgrim consulting Slack
   workspace (channel `C0B1D6EKELT`) via the Slack Web API.
2. Writes them as `huddle-notes-YYYY-MM-DD.md` into
   `/Users/Kofi/Documents/Codes/Tigerrock Apps/knowledge-base/slack-transcripts/`.
3. `rclone copy`s that folder to the knowledge base on Google Drive
   (`gdrive:slack-transcripts`). Idempotent — safe to run repeatedly; nothing in
   Drive is deleted.

## Run it

```bash
"/Users/Kofi/Documents/Codes/Tigerrock Apps/.kb-tooling/sync-huddle-transcripts.sh"
```

The Slack token is read at runtime from `~/.cursor/mcp.json` (never hardcoded).
Activity is logged to
`/Users/Kofi/Documents/Codes/Tigerrock Apps/knowledge-base/.sync-log/huddle-sync.log`.

## After running

Summarize for the user which `huddle-notes-*.md` files were newly added or
updated (the script prints `WROTE` / `UNCHANGED` lines and an
`upload: OK (N files now in ...)` line) and confirm the upload to the knowledge
base succeeded.

## Scope

- Only AI-summary "Huddle notes" canvases are fetched. Raw verbatim
  `huddle_transcript` files and `.m4a` audio require browser session cookies and
  are **out of scope**.
- The same pipeline also runs automatically every day at 18:00 via the launchd
  job `com.tigerrock.huddle-sync`. This skill is for manual, on-demand pulls.

## Automation defaults

When this skill drives the **Huddle → Engineering Initiatives** automation
(sync → scan → build), these are the default operating parameters. Each is a
*default* only — a user (in Cursor chat) or a thread reply (in Slack) can
override any of them per run, and the per-run override always wins.

- **Operating mode: Autonomous.** Ask every open question **upfront in one
  batch** — via the Slack thread when running non-interactively, or via Cursor
  chat when the engineer is cooperating live — then proceed to completion
  **without further HITL checkpoints**. (This replaces the previous HITL
  default.) The channel for the batch follows the entry point: interactive runs
  ask in chat, scheduled/non-interactive runs ask in-thread.
- **Scope: inception + implementation.** Once inception completes, continue
  autonomously into implementing the initiative's units of work — do **not**
  stop at inception-only.
- **Base branch: the branch named in the task document / huddle note if it
  specifies one; otherwise `development`.** The "always confirm the base
  branch, never assume silently" rule still applies — but the default presented
  for confirmation follows this rule (doc-specified branch first, else
  `development`), and both the working branch and the eventual PR target that
  confirmed branch.

## Sync → scan → build (interactive initiative flow)

**Trigger phrasing:** "sync KB with slack huddles" / "sync huddle notes and
implement" (also matches any close paraphrase that asks to sync *and* act on
the result, e.g. "sync huddle notes and build it", "pull huddle notes and see
if there's anything to build").

This is the **interactive (Cursor chat)** entry point of a dual-mode design
(see note below). The engineer is cooperating live in Cursor chat, so open
questions are asked in chat here rather than in a Slack thread. Per the
[Automation defaults](#automation-defaults), the default operating mode is
**autonomous**: gather every open question into a single upfront batch, then
run the full flow to completion without further HITL checkpoints. On this
trigger, run the full flow below instead of stopping after the sync:

1. **Sync** — run the sync exactly as described in [Run it](#run-it) above
   (`sync-huddle-transcripts.sh`). Do not reimplement the fetch/upload logic;
   this step is unchanged from the plain "sync huddle notes" trigger.

2. **Scan for engineering action items** — open the huddle note file(s) that
   were newly `WROTE` (or the most recent one if nothing changed) and look at
   the `## Action items` section plus any inline requirement lines. Keep only
   items that satisfy **both**:
   - **Joseph Barnes** is the one raising/specifying the requirement (either
     directly, or another attendee is assigned to implement "per @Joseph
     Barnes['s] specifications").
   - There is an **explicit `@assignee` mention** — no assignee, no action
     item. Skip vague summary bullets that aren't in the Action items list.

   Then filter to **engineering-implementable** items only: concrete code or
   product changes inside `new-day` / `new-day-api` (screens, descriptors,
   generator, API/DTOs, data model). Drop anything that isn't an engineering
   change for these repos (e.g. "obtain meeting transcript", scheduling asks,
   other-team follow-ups).

   If nothing qualifies, say so and stop — this is a normal, silent outcome.

3. **Dedup / claim awareness** — before offering anything, check:
   - The shared ledger at `docs/initiatives/.huddle-automation-ledger.json`
     (create it with `{}` if missing) for an entry keyed by the huddle note's
     filename or Slack file id.
   - Existing `docs/initiatives/*/` folders and their `master-register.json`
     `source_huddle` fields for a folder already sourced from this huddle.
   - Any existing branch/PR whose name/description references the huddle date
     or initiative slug.

   If the huddle is already `claimed_interactive`, `claimed_slack`,
   `in_progress`, or `complete` in the ledger, **or** a matching initiative
   folder already exists — tell the user it's already handled (cite the
   status, slug, and owner/timestamp from the ledger) and **stop**. Do not
   re-offer to build it.

4. **Ask the engineer (one upfront batch)** — if there are new, unclaimed
   engineering action items, present them (assignee, requirement, source line)
   and ask — in a **single upfront batch** — every open question needed to run
   to completion: whether to proceed, which base branch to use (see the
   base-branch default), and any scope/spec clarifications. Example: *"Found N
   new engineering action item(s) from {huddle file}. Proposed initiative:
   `{proposed-slug}`. Proceed with **inception + implementation** via the
   Initiative Manager?"* Per the [Automation defaults](#automation-defaults),
   once these upfront answers are in (or the presented defaults are accepted),
   proceed to completion **without further HITL checkpoints**.

5. **On affirmation → claim, then build (autonomous)** —
   1. **Base branch (confirmed in the upfront batch) — never assume silently.**
      Use the base branch confirmed in the step-4 upfront batch. Per the
      [Automation defaults](#automation-defaults), the default presented for
      confirmation is the branch named in the task document / huddle note if it
      specifies one, otherwise `development`. The confirmation is still
      required (the presented default may simply be accepted); only after the
      base branch is confirmed does the flow create the working branch off it.
   2. **Claim.** Write/update an entry in
      `docs/initiatives/.huddle-automation-ledger.json` with the huddle
      file/date, Slack file id, proposed slug, assignees, the confirmed
      `base_branch`, `status: "claimed_interactive"`, and an ISO timestamp.
      Save this before creating the branch so the scheduled Slack automation
      backs off (see dual-mode note) and this huddle is never double-processed.
   3. **Then hand off to the Initiative Manager** (`.cursor/rules/
      initiative-manager.mdc` → `.cursor/contexts/initiative-manager/
      CONTEXT.md`) to run PM inception for the new initiative (subprojects +
      units of work under `docs/initiatives/{slug}/`), then — per the
      **inception + implementation** scope default — proceed autonomously into
      implementing those units of work. Create the working branch off the
      **confirmed base branch** from step 5.1. Run **autonomously** per the
      operating-mode default: rely on the step-4 upfront answers and do not
      insert further HITL checkpoints; only pause if a genuinely blocking,
      un-batched question arises.
   4. **Finish** by opening a PR **into the confirmed base branch** and updating
      the ledger entry's `status` to `complete` (or `in_progress`/`blocked` if
      the initiative isn't fully done yet), with the PR URL recorded.

6. **On decline** — do nothing further. Do not write a ledger claim. Note for
   the user that the scheduled Slack automation may still pick this huddle up
   later, per the handoff rule below.

### Dual entry modes — how this fits with the Slack automation

This skill is the **interactive (Cursor chat)** entry: the engineer is in
Cursor, so open questions are batched and asked in chat. There is a companion
**scheduled Slack automation** (not built by this skill — referenced here only
to keep the two consistent) that is the **non-interactive (Slack)** entry: it
runs on a schedule and posts its upfront question batch as a Slack thread
reply, taking answers **in-thread**. Both run **autonomously by default** (see
[Automation defaults](#automation-defaults)): each asks its open questions
upfront in one batch through its own channel, then proceeds to completion
without further HITL checkpoints. For the Slack path, once the answers are
recorded and work is underway the automation also tidies the channel — see
[Slack channel cleanup](#slack-channel-cleanup-non-interactive-path-only).

Both entries share the same dedup ledger
(`docs/initiatives/.huddle-automation-ledger.json`) and claim mechanism so a
huddle is never processed twice:

- The Slack automation only takes over a given huddle if there is **no claim**
  in the ledger **30 minutes after** that huddle note's creation timestamp —
  giving the engineer first dibs when they're working interactively.
- This interactive flow **must claim early** (step 5.2, before the branch is
  created) precisely to win that race and prevent the scheduled automation
  from picking up the same huddle later.
- **Base-branch rule applies to both entries.** The scheduled Slack automation
  follows the same base-branch default as this flow (see
  [Automation defaults](#automation-defaults)): the base defaults to the branch
  named in the task document / huddle note if it specifies one, otherwise
  `development`. It still must **confirm the base branch in-thread** (as part of
  its upfront question batch) before branching — it never assumes silently
  either. It then branches off, and opens its PR back into, that confirmed base
  branch.

#### Slack-side manual claim (covers the 0–30 min window)

Because the interactive flow only writes its ledger claim at step 5.2, there is
a window where an engineer has started work but no ledger claim exists yet. A
human can flag a huddle as already taken directly from Slack so the scheduled
automation backs off:

- **Manual claim signal (primary).** Anyone can reply **in the huddle thread**
  with a claim keyword — `CLAIMED`, `STARTED`, or `ON IT` — to flag that a
  human has taken the huddle. This is the authoritative signal (consistent
  with the thread-only answer rule; a reply in the thread is what counts).
- **Optional secondary signal.** An emoji reaction (e.g. 🙋 or 👀) on the
  huddle-notes message may also flag it. Treat this as **best-effort only** —
  reaction reading is less reliable than a threaded reply, so a keyword reply
  always wins if the two disagree.
- **Automation back-off rule (explicit).** Before the scheduled automation
  takes a huddle at the 30-minute mark, it MUST back off if **any** of these
  is true:
  - (a) a **ledger claim** exists for the huddle (`claimed_interactive`, or an
    automation claim), **OR**
  - (b) a **manual Slack flag** is present — a claim keyword (`CLAIMED` /
    `STARTED` / `ON IT`) in the thread, or the reaction on the huddle-notes
    message.

  When it backs off specifically because of a manual Slack flag, it records a
  `claimed_manual` ledger entry capturing **who flagged it** (the Slack user)
  and an **ISO timestamp**, so the claim is durable even after the thread
  scrolls.
- **Early heads-up post (recommended).** When the scheduled automation first
  detects a **new engineering huddle** within the window, it posts **one**
  message in the thread announcing it will auto-start in ~30 min unless
  claimed, and telling people how to flag it — reply `CLAIMED` to take it, or
  `GO` to have it start immediately. This heads-up is the **one exception** to
  the "empty/quiet runs stay silent" rule: it fires only on a real detection
  of a new engineering huddle, never on an empty or no-op run.

#### Slack channel cleanup (non-interactive path only)

Applies to the **non-interactive Slack automation path only.** Interactive
Cursor runs post nothing to the channel, so there is nothing to clean up.

Once the engineer replies `GO` / provides answers in the huddle thread, and once
the automation has **both** (a) **captured every detail it needs** — operating
mode, scope, base branch, and any per-run overrides from the thread — and
(b) **actually started the work** (the confirmed base branch has been cut and
inception is underway), the automation MUST clean up the thread **within 15
minutes of the `GO`**.

- **Record first, then delete.** Capture the answers/decisions into the
  initiative register (and the ledger claim) **before** deleting anything, so
  nothing is lost when the thread disappears. This keeps the existing "record
  the answers/decisions in the register" and per-run-override behavior fully
  intact — ordering only, never a replacement.
- **Delete the whole thread.** Cleanup means deleting the kickoff post **and
  every reply in that thread — including the engineer's own `GO`/answer reply**
  — via Slack `chat.delete`. The token is read at runtime from
  `~/.cursor/mcp.json` at `.mcpServers.slack.env.SLACK_MCP_XOXP_TOKEN` (never
  printed). Every message in the thread must be deleted: a single remaining
  reply leaves the parent showing as a "This message was deleted." tombstone, so
  leave nothing behind.
- **Consequence for later posts.** Because the thread no longer exists, the
  end-of-run completion / PR-summary message is posted as a **new standalone
  channel message**, not as an in-thread reply to the (now-deleted) kickoff post.

## Troubleshooting

Keep diagnosis lightweight — reference the existing files, don't duplicate them.

- **Token missing/expired** (`No Slack token available`, `auth.test failed`):
  confirm `~/.cursor/mcp.json` has
  `.mcpServers.slack.env.SLACK_MCP_XOXP_TOKEN`. Re-authenticate Slack if expired.
  Never print the token.
- **rclone remote missing** (`rclone copy failed`): `rclone listremotes` must
  show `gdrive:`. If absent, the user must run `rclone config` first.
- **Anything else**: read the tail of
  `/Users/Kofi/Documents/Codes/Tigerrock Apps/knowledge-base/.sync-log/huddle-sync.log`
  for the failing step.
