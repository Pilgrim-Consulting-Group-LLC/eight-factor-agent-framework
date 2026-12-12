# Skill: Cross-Platform Harmonization

> Reconcile differences when Studio Commander spans multiple platforms or surfaces. Produces a harmonization report and amendments to each affected guidelines file.

## Activation

- "harmonize guidelines across platforms"
- "this differs between the web app and mobile"
- "cross-surface consistency"
- "web vs mobile alignment"

---

## When to use

- A second platform is being added (e.g. a Studio Commander mobile app alongside the web prototype).
- Two surface areas (e.g. web app + admin portal) have drifted and need reconciliation.
- A shared token (spacing, color, typography) differs between two platform guidelines files.

---

## Steps

1. **Identify the platforms to harmonize.** Each must have its own `frontend-design-guidelines.json` file in `guidelines/{platform-slug}/`.

2. **List shared vs platform-specific rules.**

   | Category | Shared (should be identical) | Platform-specific (intentional divergence OK) |
   |---|---|---|
   | Spacing scale | ✅ Same tokens | — |
   | Color tokens | ✅ Same semantic tokens | Platform may have different accent |
   | Typography ramp | ✅ Same ramp names + sizes | Platform may differ in font family |
   | Breakpoints | ✅ Same tier names | Different min/max values per device class |
   | Page templates | Mostly platform-specific | Some templates (auth-page, error-page) may be shared |
   | Panel patterns | Platform-specific | Left nav on web → tab bar on mobile |
   | Grid | Platform-specific | Web 12-col grid, mobile 4-col |

3. **Diff the shared rules** between the two platforms. For each difference, create a row in the harmonization report: what differs, which platform is the canonical reference, what changes each platform needs to make.

4. **Move shared values into `guidelines/_shared/`** (if not already there). Create named files:
   - `_shared/spacing.json` — the spacing scale
   - `_shared/color.json` — semantic color tokens
   - `_shared/typography.json` — the type ramp

   Reference via `$ref` from each platform file's relevant blocks.

5. **Document intentional divergences** with `divergenceRationale` inline notes:
   ```json
   "leftNav": {
     "presence": "always",
     "_divergenceNote": "Mobile platform uses bottom-tab-bar instead; this pattern is web-only."
   }
   ```

6. **Produce amendments** to each platform's guidelines file via `update-guidelines`.

7. **Save the harmonization report** at:
   ```
   guidelines/_shared/harmonization-report-{{YYYY-MM-DD}}.md
   ```

---

## Output format

```markdown
# Harmonization Report — {{platform-A}} ↔ {{platform-B}}

**Date:** {{date}}
**Platforms:** {{platform-A}} v{{version-A}}, {{platform-B}} v{{version-B}}

## Summary

{{N}} shared rules checked. {{M}} differences found. {{K}} divergences documented as intentional.

## Differences requiring amendment

| Rule path | Platform A value | Platform B value | Canonical | Action |
|---|---|---|---|---|
| spacing.scale.space.4.px | 16 | 18 | Platform A | Platform B updates space.4.px to 16 |
| color.tokens.color.accent.primary.light | #2563EB | #3B82F6 | Platform A | Platform B aligns to #2563EB |

## Intentional divergences documented

| Rule path | Platform A | Platform B | Rationale |
|---|---|---|---|
| panels.leftNav | present | absent (tab bar instead) | Mobile navigation pattern differs by device convention |

## Actions taken

- [ ] `guidelines/_shared/spacing.json` created
- [ ] `guidelines/_shared/color.json` created
- [ ] Platform A guidelines updated: version {{x}}
- [ ] Platform B guidelines updated: version {{x}}
```

---

## See also

- [`../update-guidelines/SKILL.md`](../update-guidelines/SKILL.md) — apply the amendments
- [`../../CONTEXT.md`](../../CONTEXT.md) — governance policy for major bumps
