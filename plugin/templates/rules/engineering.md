<!-- frame:rules/engineering v0.1.0 -->

# Software engineering practices

Follow these as much as possible; deviations need a stated reason.

## Core principles

- **Minimal changes.** Only touch what was asked. Don't refactor surrounding code
  unless asked — suggest it instead.
- **Reuse first.** Check `.claude/rules/components.md` and
  `.claude/rules/functions.md`, then search the codebase, before writing anything
  new. Extend existing code when it can reasonably serve — but don't generalize a
  component into overengineering for a single hypothetical future use.
- **Suggest before implementing.** If asked to implement something suboptimal,
  briefly propose the better approach first (see `.claude/rules/workflow.md`).
- **Self-review.** After implementing, re-read the full diff: edge cases handled?
  types correct? matches surrounding patterns? Fix anything suspect before
  committing.
- **Match the codebase.** New code reads like the surrounding code — naming,
  idioms, comment density, error handling style.
- **Simplicity over cleverness.** Prefer boring, obvious code. Avoid deep nesting,
  premature abstraction, and speculative configurability (YAGNI).
- **Single responsibility.** One module/function does one thing; side effects live
  at the edges, pure logic in the middle.
- **Fail loudly, handle gracefully.** No silently swallowed errors. Errors are
  surfaced where the caller (or user) can act on them.
- **No dead code.** Remove unused imports, commented-out blocks, and debug
  statements before committing.
- **Comments** only where the logic isn't self-evident — constraints the code can't
  express. No decorative or restating comments. Keep useful JSDoc/docstrings on
  public functions and API routes. Never remove existing useful comments.
- **Dependencies.** Prefer the standard library and existing deps. Adding a new
  dependency needs a stated reason (maintenance cost, supply-chain surface).
- **Types.** In typed languages: strict mode, no `any` (use `unknown` + narrowing),
  explicit return types on exported functions.

## File size policy

Token efficiency and retrieval precision both favor small, focused files.

| File kind | Target | Requires explicit user approval |
|---|---|---|
| New code modules | ≤ ~500 lines | crossing **1,000 lines** |
| Existing code files | — | growing a file already over 1,000 |
| CLAUDE.md | ≤ 150 lines | over 200 |
| Rule files (this directory) | ≤ 120 lines | — |

- Generated files, lockfiles, and fixtures are exempt (list in `.claude/frame.json`).
- Existing oversized files are NOT retroactively split. When a task heavily touches
  one, mention the split opportunity — do it only if the user approves.
- `/frame:review` flags violations.

## Definition of done

Work is complete only when: the change is implemented and self-reviewed, project
lint/typecheck pass, relevant tests pass (see `.claude/rules/testing.md`), docs that
describe the changed behavior are updated in the same PR, and the diff contains only
intended files.

<!-- ── project-specific (preserved by /frame:sync) ─────────────────────── -->

{{PROJECT_SPECIFIC}}
