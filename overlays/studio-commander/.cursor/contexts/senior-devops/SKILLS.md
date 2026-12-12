# Senior DevOps — Skills

## Operational Skills

| Skill | File | Use when… |
|---|---|---|
| `devops-auth` | `.cursor/skills/devops-auth/SKILL.md` | Need to authenticate az, gh, or kubectl before any platform operation |
| `devops-status` | `.cursor/skills/devops-status/SKILL.md` | Checking health of any or all deployments (all 4 apps) |
| `devops-deploy-frontend` | `.cursor/skills/devops-deploy-frontend/SKILL.md` | Deploying the **SC Frontend SPA** (`staging.studiocommander.app`) |
| `devops-deploy-dashboard-frontend` | `.cursor/skills/devops-deploy-dashboard-frontend/SKILL.md` | Deploying the **Dashboard Frontend SPA** (`dash.studiocommander.info`) |
| `devops-deploy-api` | `.cursor/skills/devops-deploy-api/SKILL.md` | Deploying the Dashboard API or New Day API |
| `devops-logs` | `.cursor/skills/devops-logs/SKILL.md` | Viewing logs, diagnosing crashes, CrashLoopBackOff |
| `devops-rollback` | `.cursor/skills/devops-rollback/SKILL.md` | Rolling back a Helm release to a previous revision |
| `devops-db` | `.cursor/skills/devops-db/SKILL.md` | Connecting to PostgreSQL, running queries, checking schema |

---

## Security & Posture Audit Skills

These skills run scheduled or on-demand posture reviews across GitHub, Azure, AKS, and the container supply chain. Any **CRITICAL** finding engages the Security Manager persona.

| Skill | Activation phrases | Description |
|---|---|---|
| `github-org-audit` | "audit github org", "audit github users", "github 2fa audit", "review github access" | GitHub org posture: 2FA enforcement, public repos, member access, stale users |
| `github-repo-hardening` | "audit repo hardening", "check branch protection", "review workflow permissions" | Repo-level controls: branch protection, workflow permissions, CODEOWNERS, signed commits |
| `container-image-scanning` | "scan container images", "trivy scan", "image vulnerability scan", "ACR image scan" | Trivy scan of production images in ACR (`scstgafe87ea2`); routes Critical CVEs to Security Manager |
| `cluster-posture-review` | "cluster posture", "review AKS security", "check network policy", "audit cluster RBAC" | AKS posture: PSS, PDB, NetworkPolicy completeness, RBAC, pod security standards |
| `azure-posture-review` | "azure posture", "review azure security", "defender for cloud", "check key vault rotation" | Azure hardening: Defender for Cloud, diagnostics, Key Vault rotation, resource locks |
| `deployment-resilience-review` | "resilience review", "check replica count", "review HPA", "audit readiness probes" | Deployment resilience: replicaCount, HPA, rollback automation, readiness/liveness probes |
| `disaster-recovery-drill` | "DR drill", "disaster recovery drill", "run DR test", "RTO RPO validation" | DR drill: cluster bootstrap, DB restore from backup, DNS failover, end-to-end smoke |
| `routine-audit-cadence` | "run monthly audit", "audit cadence", "run all audits", "run due audits" | Orchestrator: runs all due audits and produces a consolidated monthly posture report |

> Skill files for security audits live at `.cursor/contexts/senior-devops/skills/<skill-name>/SKILL.md`. When authoring a new skill, follow the pattern in `devops-auth` and `devops-status` in `.cursor/skills/`.

---

## Routing Note

- Operational requests (deploy, logs, status, rollback, db) → use the Operational Skills table above.
- Security / audit requests → use the Security & Posture Audit Skills table.
- Ambiguous requests → use `general-guidance` (in-context improvisation, then document as a new skill if repeated).
- Any audit returning a CRITICAL finding → immediately notify user and engage `senior-security-manager` persona.

---

## Activation Sequence

1. Load `senior-devops.mdc` rule (persona activation)
2. Read `docs/devops/platform-system-map.md` (platform facts — hostnames, namespaces, IDs)
3. Read this `SKILLS.md` (route to the right skill)
4. Read the specific skill file for the task
5. Execute — never act from memory on hostnames, namespaces, or secret names
