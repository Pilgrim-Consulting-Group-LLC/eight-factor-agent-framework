# Skill: Pre-commit Security Review

> **Layer:** 8figure  
> Interpret and triage findings from the pre-commit security gate: Gitleaks (secrets), ESLint security plugins (SAST), and OSV-Scanner (SCA). Covers allowlist management, known false-positive policies, and the upgrade path from advisory to blocking mode.

---

## 1. Overview

The 8figure pre-commit hook (`.husky/pre-commit`) runs three security layers before every commit:

1. **`lint-staged` → ESLint** (`--max-warnings=0`) on staged `*.{ts,tsx}` — catches `eslint-plugin-security` + `eslint-plugin-no-unsanitized` warnings
2. **`bash .cursor/standards-checks/run.sh --changed`** — Semgrep standards checks on staged files
3. **`gitleaks protect --staged --config .gitleaks.toml`** — secret scanning of staged content

Additionally, `lint-staged` runs **`osv-scanner --lockfile src/pnpm-lock.yaml`** on `pnpm-lock.yaml` changes (advisory mode — non-blocking per DEC-SDT-010).

---

## 2. Activation phrases

- "review pre-commit security"
- "triage gitleaks finding"
- "explain ESLint security warning"
- "add gitleaks allowlist entry"
- "review OSV finding"
- "pre-commit hook is blocking my commit"
- "gitleaks false positive"
- "ESLint security plugin fired"

---

## 3. Gitleaks — Findings and allowlist management

### 3a. Understanding Gitleaks output

When `gitleaks protect --staged` fires, output looks like:
```
○  Finding: Description: Generic API Key
   Secret: sk_live_...
   File: src/server/modules/payments/handler.ts
   Line: 42
   Rule: generic-api-key
```

Gitleaks exits non-zero, blocking the commit.

### 3b. Classifying a finding

| Classification | How to identify | Action |
|---|---|---|
| **Real secret** | The value is an actual credential (AWS key, Shopify token, live JWT, etc.) | Revoke immediately. Remove from code. Do not commit. Rotate the credential. |
| **Test fixture / synthetic** | Value appears in a test file and is clearly fabricated | Add to `.gitleaks.toml` allowlist (see §3c). Document rationale. |
| **False positive** | Rule fires on a benign string (e.g., a UUID, a hash in a config file) | Add to `.gitleaks.toml` allowlist. Review: can the string be renamed to be less secret-like? |
| **Baseline finding** (detected on push, not commit) | Pre-existing across branches | Run `gitleaks detect --baseline-path /tmp/gitleaks-baseline.json` to see only new findings. |

### 3c. Adding an allowlist entry

Edit `.gitleaks.toml`:
```toml
[allowlist]
  description = "Known false positives"
  regexes = [
    # Existing entries...
    "your-new-pattern-here",  # rationale: why this is a FP
  ]
```

Rules:
- Keep allowlist entries **as specific as possible** — never allow `.*`
- Add a comment explaining the rationale
- After adding, run `gitleaks detect` to confirm 0 non-allowlisted findings:
  ```bash
  gitleaks detect --no-git --source . --config .gitleaks.toml
  ```
- The current allowlist has **39 entries** (baseline established in WU-03, 2026-04-26)

### 3d. `useDefault = true`

The `.gitleaks.toml` sets `useDefault = true` — it extends the Gitleaks default rules. Do not remove this. Custom rules can be added under `[[rules]]` sections as needed.

---

## 4. ESLint security plugins — Findings and triage

### 4a. Rules enabled (WU-04)

**`eslint-plugin-security`** (warn severity):
- `detect-eval-with-expression` — dynamic `eval()` with a variable
- `detect-non-literal-regexp` — `new RegExp(variable)` — potential ReDOS
- `detect-child-process` — `child_process.exec()` with variable command
- `detect-non-literal-fs-filename` — `fs.readFile(variable)` — path traversal risk
- `detect-unsafe-regex` — exponential-time regex (ReDOS)
- `detect-possible-timing-attacks` — string comparison of auth tokens

**`eslint-plugin-no-unsanitized`** (warn severity):
- `method` — `.innerHTML = variable`, `insertAdjacentHTML(_, variable)` — XSS risk
- `property` — direct property assignment of unsanitized HTML

**Disabled rule:** `security/detect-object-injection` is **explicitly OFF** per DEC-SDT-011. TypeScript's type system mitigates the underlying risk; the rule is too noisy on TS codebases.

### 4b. Triaging a security warning

Each warning has `--max-warnings=0` enforcement, so any unfixed warning blocks the staged file's lint check. Triage steps:

1. **Is it a real vulnerability?** Determine if the matched code is reachable with attacker-controlled input.
2. **Is it a false positive?** Suppress with an inline comment + rationale:
   ```typescript
   // eslint-disable-next-line security/detect-unsafe-regex -- benign IPv4 regex, not attacker-controlled input
   const ipPattern = /^(\d{1,3}\.){3}\d{1,3}$/;
   ```
3. **Is it a real issue?** Fix the code. Common mitigations:
   - `detect-eval-with-expression` → remove `eval()`, use a safe alternative
   - `detect-non-literal-regexp` → validate / allowlist input before `new RegExp()`
   - `detect-child-process` → use `execFile()` with an allowlisted command list
   - `method/property` (XSS) → use React's JSX (escaped by default) or `DOMPurify`

### 4c. Known false positives in 8figure

| Location | Rule | Rationale |
|---|---|---|
| `src/server/_core/cookies.ts` | `detect-unsafe-regex` | IPv4 regex — not attacker-controlled, not ReDOS-vulnerable |
| `src/server/_modules/emailAgent/emailAgent.parsing.ts` | `detect-unsafe-regex` | Email parsing regex — benign, bounded by input length |

---

## 5. OSV-Scanner — Advisory mode and upgrade path

### 5a. Current state (post S-01)

OSV-Scanner is wired in `lint-staged` for `pnpm-lock.yaml` changes:
```json
"pnpm-lock.yaml": [
  "osv-scanner --lockfile || echo '[OSV] advisory mode — known vulns; fix before enabling blocking'"
]
```

This is **advisory mode** — OSV-Scanner runs but a non-zero exit does not block the commit. This is intentional per DEC-SDT-010 because of **61 pre-existing vulnerabilities** discovered in the `src/pnpm-lock.yaml` lockfile (see WU-05 completion report).

### 5b. Triaging an OSV finding

When `osv-scanner --lockfile src/pnpm-lock.yaml` reports a vulnerability:

1. **Check severity** — OSV reports CVSS score and severity (Critical/High/Medium/Low)
2. **Check `introduced_in_sprint`** — is it a new vulnerability introduced by a recent dependency bump, or a pre-existing one?
3. **Check fix availability** — does a patched version exist?

| Severity | Action |
|---|---|
| Critical (CVSS ≥ 9.0) | Create a WU to upgrade immediately. Block the sprint from closing until resolved. |
| High (CVSS 7.0–8.9) | Create a WU. Target next sprint. |
| Medium / Low | Document in the security backlog. Batch-upgrade in a dedicated dependency-update sprint. |

### 5c. Known critical vulnerabilities (S-01 backlog)

From WU-05 (2026-04-26 scan):
- **`@trpc/server`** — CVSS 8.5 (High) → upgrade to `11.8.0`
- **`drizzle-orm`** — CVSS 7.5 (High) → upgrade to `0.45.2`
- 59 total vulnerabilities reported by GitHub Security tab

These are routed to a future dependency-update sprint. Do not add new vulnerable dependencies until this backlog is addressed.

### 5d. Promoting OSV to blocking

To remove advisory mode and make OSV-Scanner commit-blocking:
1. Resolve all Critical and High vulnerabilities in `src/pnpm-lock.yaml`
2. Update `src/package.json` `lint-staged` entry to remove the `|| echo` fallback:
   ```json
   "pnpm-lock.yaml": ["osv-scanner --lockfile"]
   ```
3. Update `security-ci.yml` `osv-scan` job: remove `continue-on-error: true`
4. File a security review completion report confirming clean OSV scan

---

## 6. Non-negotiables

- **Never use `--no-verify`** to bypass the pre-commit hook. Bypassing is logged (via `git reflog`) and constitutes a process violation. If the hook is malfunctioning, fix the hook — do not bypass it.
- **Every gitleaks allowlist entry requires a rationale comment.** Anonymous allowlist entries will be reverted.
- **ESLint suppressions must cite the rule name + rationale.** Bare `// eslint-disable` lines are a code review failure.
- **The pre-commit hook is the first line of defence, not the only line.** CI runs TruffleHog, OSV-Scanner, and CodeQL independently.

---

## See also

- `.husky/pre-commit` — the hook script
- `.gitleaks.toml` — allowlist configuration
- `src/eslint.config.mjs` — ESLint security rule configuration
- [`../ci-security-pipeline/SKILL.md`](../ci-security-pipeline/SKILL.md) — TruffleHog/OSV/CodeQL CI layer
- [`../dynamic-security-testing/SKILL.md`](../dynamic-security-testing/SKILL.md) — DAST layer
- WU-02, WU-03, WU-04, WU-05 completion reports (S-01)
