<!-- frame:rules/components v0.1.0 -->

# Reusable components registry

**Reuse as much as possible.** Before building any UI element, check this registry,
then search the codebase. Only create a new component when nothing here can
reasonably serve — and don't force generalization that leads to overengineering:
a component used once with speculative props is worse than two simple ones.

## Rules

- New shared components are added to this registry **in the same PR** that creates
  them (name, location, one-line purpose, key props).
- Prefer extending an existing component with a prop over forking it — unless the
  extension muddies its single responsibility.
- One-off, page-specific pieces stay local to their page; promote to shared only on
  the second real use.
- `/frame:review` flags reimplementations of anything listed here.

## Registry

| Component | Location | Purpose / key props |
|---|---|---|
| {{COMPONENT_ROWS}} | | |

<!-- ── project-specific (preserved by /frame:sync) ─────────────────────── -->

{{PROJECT_SPECIFIC}}
