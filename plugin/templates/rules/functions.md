<!-- frame:rules/functions v0.1.0 -->

# Reusable functions & utilities registry

**Reuse as much as possible.** Before writing any helper (formatting, date math,
validation, mapping, API wrappers), check this registry, then search
`{{UTILS_LOCATIONS}}`. Only write a new utility when nothing can reasonably serve —
and don't over-generalize a helper for hypothetical callers.

## Rules

- New shared utilities are added to this registry **in the same PR** that creates
  them (name, location, one-line contract).
- Utilities are pure where possible; side effects (IO, network, DB) belong in
  clearly-named service/action modules, not in `utils`.
- Shared utilities get unit tests (see `testing.md` — pure functions are always
  tested).
- Never duplicate: if you find yourself rewriting logic that exists, import it; if
  it almost fits, extend it (with its tests) rather than forking.
- `/frame:review` flags reimplementations of anything listed here.

## Registry

| Function | Location | Contract |
|---|---|---|
| {{FUNCTION_ROWS}} | | |

<!-- ── project-specific (preserved by /frame:sync) ─────────────────────── -->

{{PROJECT_SPECIFIC}}
