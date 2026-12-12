# Skill: General architect guidance

Use when a task needs boundary validation but no narrower architect skill applies.

## Default moves

1. Confirm the smallest correct 8FA-* set.
2. Check dependency direction with [`../../../../../docs/framework/ARCHITECTURE-BOUNDARIES.md`](../../../../../docs/framework/ARCHITECTURE-BOUNDARIES.md).
3. Flag auth, tenant, data, and public-surface risk early.
4. Run **8FA-SA-01** before handing a non-trivial framework/design change to Engineer.
