# Onboarding guide (for new collaborators)

This document explains what the **Eight-Factor Agent (8FA)** framework is, how to install it on **your** repositories, and how to use it in **Cursor** day to day.

Repository: https://github.com/Pilgrim-Consulting-Group-LLC/eight-factor-agent-framework

---

## 1. What you are installing

8FA is **not** an application. It is a curated tree of **AI instructions** for Cursor:

| Piece | Location after install | Purpose |
|-------|-------------------------|---------|
| **Persona rules** | `.cursor/rules/*.mdc` | Switch the agent into PM, architect, engineer, QA, security, DBA, etc. |
| **Skills** | `.cursor/contexts/*/skills/**/SKILL.md` | Step-by-step playbooks (implement unit, security review, fix CI, …) |
| **Stack profile** | `.cursor/STACK.md` | **Your repo’s** paths, test commands, database — agents read this first |
| **Delivery commands** | `.cursor/contexts/delivery-workflows/REPO-COMMANDS.md` | Real `gh`, `dotnet`, `npm`, CI commands for **your** repo |
| **Stack packs** | `.cursor/stack-packs/` | Cross-cutting standards (security, QA, SOLID, simplicity) |
| **Optional checks** | `.cursor/standards-checks/` | Semgrep / UX rules (Angular UX pack is optional) |

Nothing runs as a server. You copy files into a project (or merge via script), edit **STACK.md**, and use Cursor as usual.

---

## 2. One-time setup on your machine

### Prerequisites

- [Cursor](https://cursor.com) installed
- Git
- Bash, `rsync` (macOS/Linux default)
- [GitHub CLI](https://cli.github.com) (`gh`) optional but recommended

### Clone the framework repo

```bash
git clone https://github.com/Pilgrim-Consulting-Group-LLC/eight-factor-agent-framework.git
cd eight-factor-agent-framework
./scripts/qa-framework.sh   # optional: verify your clone is healthy
```

Keep this clone somewhere permanent (e.g. `~/src/eight-factor-agent-framework`). You will point `install-framework.sh` at it whenever you adopt or refresh a project.

---

## 3. Point 8FA at an existing repository

### Step A — Install (merge copy)

```bash
FRAMEWORK=~/src/eight-factor-agent-framework   # your clone path
APP=~/src/my-existing-app                      # target repo root

# Backup if .cursor already exists
[[ -d "$APP/.cursor" ]] && cp -a "$APP/.cursor" "$APP/.cursor.backup-$(date +%Y%m%d)"

# Dry run (see what would change)
$FRAMEWORK/scripts/install-framework.sh --target "$APP" --dry-run

# Install portable core
$FRAMEWORK/scripts/install-framework.sh --target "$APP"
```

This copies `framework/.cursor/` into `APP/.cursor/`, creates `.cursor/STACK.md` from the template, and seeds an empty `registers/projects.json` if missing.

### Step B — QA the target repo

```bash
$FRAMEWORK/scripts/qa-target-repo.sh --target "$APP" --report ~/Desktop/8fa-qa-$(basename "$APP").md
```

Open the report. It lists stack detection, missing config, and suggested next steps. Warnings are normal on first install; fix **STACK.md** and **REPO-COMMANDS.md** first.

### Step C — Configure your repo (required)

1. **Edit `.cursor/STACK.md`** in the **application** repo (not the framework repo):
   - Frontend/backend paths
   - Commands for lint, test, build (must match what CI runs)
   - Database engine and migration tool (if any)
   - Which stack packs apply (skip **8fa-ux** unless you use Angular)

2. **Edit `.cursor/contexts/delivery-workflows/REPO-COMMANDS.md`** with real commands, for example:
   - `gh pr create`, `gh run watch`
   - `dotnet build`, `dotnet test`
   - `npm run lint`

3. **Add to the app repo’s `.gitignore`** (if not already):

   ```
   .cursor/registers/projects.json
   .cursor/registers/PROJECT-REGISTER.md
   knowledge-base/
   .kb-tooling/
   ```

4. **Commit** `.cursor/` (except gitignored register files) if your team wants shared agent instructions in git.

### Step D — First Cursor session on that repo

Open the **application** repo in Cursor.

1. Optional: enable rule **framework-adoption** for the first session.
2. In chat, ask the agent to run the **adoption-assessment** skill, then **codebase-improvement-audit**.
3. Review the proposed tier (minimal vs full) before letting the agent change more files.

### Optional — Studio Commander overlay

Only for Tigerrock / Studio Commander–style repos:

```bash
$FRAMEWORK/scripts/install-framework.sh --target "$APP" --overlay studio-commander
```

Review overlay files for hostnames and replace with your environment.

---

## 4. How Cursor uses 8FA

```mermaid
flowchart LR
  subgraph you [You]
    Chat[Cursor chat]
  end
  subgraph cursor [Cursor]
    Rules[.mdc rules]
    Skills[SKILL.md playbooks]
    Stack[STACK.md]
  end
  subgraph repo [Your app repo]
    Code[Source code]
    CI[CI workflows]
  end
  Chat --> Rules
  Rules --> Stack
  Rules --> Skills
  Skills --> Code
  Skills --> CI
```

1. **Rules** — You say “act as senior PM” or enable `senior-pm.mdc`. The rule tells the agent which context files to load.
2. **STACK.md** — Engineer/DBA personas read verifier commands and paths so advice matches **your** stack (e.g. .NET vs Node).
3. **Skills** — Cursor loads skills when the task matches the skill `description` (or when you name the skill).
4. **Delivery workflows** — Skills like **fix-ci** and **review-and-ship** use **REPO-COMMANDS.md**, not generic examples.

### Example prompts (existing .NET API repo)

| Goal | Prompt |
|------|--------|
| Onboarding | “Follow **adoption-assessment** for this repo and write the report to a markdown file.” |
| Health review | “Run **codebase-improvement-audit**; prioritize security and CI; don’t change code yet.” |
| Feature work | Enable `senior-engineer.mdc`: “Implement [brief]; run verifier gates from STACK.md.” |
| Pre-merge | “Use **senior-qa** autonomous verification skills on the current branch diff.” |
| Security | “Use **senior-security-manager** **secrets-config-review** on changed files.” |

---

## 5. Tiered rollout (recommended for teams)

| Tier | Install | Best for |
|------|---------|----------|
| **A** | `delivery-workflows`, `senior-security-manager`, `senior-qa`, stack-packs security + QA | Every repo |
| **B** | Tier A + `senior-pm`, `senior-engineer`, `senior-architect`, `state-machine/` | Active products |
| **C** | Tier B + `senior-dba` (if DB-heavy), `standards-checks` in CI | Data-heavy apps |

Use **selective rsync** from `framework/.cursor/contexts/<persona>` if you do not want the full tree — see [integrate-existing-repo.md](integrate-existing-repo.md).

---

## 6. Keeping the framework updated

See [vendor-sync.md](vendor-sync.md). Short version:

```bash
cd ~/src/my-app
~/src/eight-factor-agent-framework/scripts/install-framework.sh --target .
# Re-merge any local edits to STACK.md / REPO-COMMANDS.md from backup if needed
~/src/eight-factor-agent-framework/scripts/qa-target-repo.sh --target .
```

Pin to release tags (`v1.1.0`) for stability.

---

## 7. Skill catalog

Machine-readable index (92 skills): `framework/catalog.json` in the framework repo. Regenerate after changes:

```bash
./scripts/generate-catalog.sh
```

---

## 8. Getting help

| Issue | Action |
|-------|--------|
| CI on framework repo failed | Open GitHub Actions on the framework repo; maintainers run `./scripts/qa-framework.sh` |
| Agent gives wrong commands | Update **STACK.md** and **REPO-COMMANDS.md** |
| Angular UX rules on non-Angular repo | Disable `standards-checks/rules/8fa-ux` in STACK.md |
| Conflicts with existing `AGENTS.md` | Use **adoption-assessment** merge plan |

Maintainers: [CONTRIBUTING.md](../CONTRIBUTING.md), [SECURITY.md](../SECURITY.md).