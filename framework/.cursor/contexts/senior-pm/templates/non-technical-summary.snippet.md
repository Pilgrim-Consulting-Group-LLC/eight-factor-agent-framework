<!--
Layer: Agnostic
Purpose: Mandatory opening section for every plan-style PM artifact (project-background, project-plan, risk-management-plan, security-plan, quality-plan, sprint-plan).

Authoring guidelines:
- Audience is a non-technical stakeholder (Product, Sales, Customer Success, executive sponsor).
- No code, schemas, framework names, file paths, or 8FA-* shard IDs in this section.
- Six prompt headings are non-negotiable. Every plan-style document must answer all six in this order, in plain language. Two to four sentences each.
- This section is the first numbered or unnumbered heading in the document. Anything more technical lives below it.
- Use the literal include directive `{{INCLUDE: ../../contexts/8fa-senior-pm/templates/non-technical-summary.snippet.md}}` near the top of the consuming template (path adjusted for relative depth). Authors then replace the include with the rendered six-paragraph block in the actual artifact.

8figure-specific notes:
- "Who it serves" should distinguish customers from internal users (Product, Customer Success, Sales) when both are affected.
- "What we are asking" must name the decision the reader is being asked to make or the resource the reader is being asked to commit. Vague asks fail this section.
-->

## Executive summary (non-technical)

**What this is.**
<2–4 sentences naming what the artifact covers in plain language. No jargon.>

**Why it matters.**
<2–4 sentences naming the business problem this solves or the risk this addresses. Reference customer impact, revenue, compliance, or operational pain — not implementation detail.>

**Who it serves.**
<2–4 sentences naming the customers and internal users (Product, Customer Success, Sales, Engineering, etc.) who are affected. Distinguish between customers and internal teams when both are involved.>

**What changes.**
<2–4 sentences describing what will be different when this work lands. Speak to outcomes the reader can observe — a new behavior, a removed friction, a faster path, a covered risk.>

**What we are asking.**
<2–4 sentences naming the decision, sign-off, resource, or schedule commitment being requested from the reader. If no ask, say so explicitly.>

**What follows.**
<2–4 sentences pointing to the next section of this artifact, the related artifacts in the same project package, and the next milestone or sprint where this material is acted on.>
