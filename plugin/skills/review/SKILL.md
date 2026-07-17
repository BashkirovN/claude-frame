---
name: review
description: Iterative review-and-fix cycles on the current branch or a specified PR number. Fixes issues on your own work; report-only on someone else's PR. Runs until a full cycle finds zero issues.
---

# /frame:review — iterative review-and-fix

Run review-and-fix cycles until the code is genuinely clean: complete at least two
full cycles, stop when a full cycle finds zero issues, never exceed five cycles.

**NEVER approve, merge, or push-to-merge anything from this skill. On your own
branch: reads, fixes, and commits only. On someone else's PR: reads and reports
only — no fixes, no commits, no posting.**

Get project commands from `.claude/frame.json`. Load the checklist inputs:
`.claude/rules/engineering.md`, `security.md`, `testing.md`, `data-safety.md`, and
for frontend changes `design.md` + `components.md` + `functions.md`.

## Step 1 — Identify what to review

**If `$ARGUMENTS` is a PR number:**
- `gh pr view $ARGUMENTS --json state,author,headRefName` — if not OPEN, say so and
  stop. `gh api user --jq .login` for your own login.
- Author is you → **Fix mode**: `gh pr checkout $ARGUMENTS`.
- Author is someone else → **Reviewer mode**: note the current branch, check out
  the PR, and at the end return to the original branch and present a findings
  report (Bugs / Missing tests / Nits) with ready-to-post comment text. Do not
  post it yourself.

**No PR number:** review the current branch. Changed files:
`git diff <default-branch>...HEAD --name-only`.

Read every changed file **in full**, plus the existing files the changes integrate
with (callers, types, components rendered into) — not just the diff.

## Step 2 — Issue requirements check

Find referenced issues (`git log <default>...HEAD` + PR body → `#123` /
`Closes #123`). For each, `gh issue view <n>` and extract concrete deliverables.
Any missing or partial requirement is a **Bug**.

## Step 3 — The cycle (Fix mode)

State the cycle number each pass:

1. Read all changed files and integration points.
2. Run lint + typecheck (from frame.json) — fix failures.
3. Run tests — fix failures.
4. Apply the checklist below to every changed file; list every issue found.
5. **Fix every issue immediately yourself** — never hand back a to-do list.
6. Commit fixes made this cycle.
7. Exit: zero issues in step 4 AND ≥2 cycles done → summarize and stop.
8. Cycle 5 with issues remaining → summarize what's left and why, hand off.

**Stop and ask instead of fixing when:** you're unsure whether behavior is a bug or
intentional; a fix has meaningful trade-offs; the fix requires out-of-scope changes
(shared utils, schema); or it's genuinely the author's judgment call.

## Review checklist

- **Correctness** — trace every code path (happy, error, early return); state left
  consistent (loading flags reset, stale errors cleared); race conditions on
  concurrent calls; nullability and types match the schema/types source exactly.
- **Security** (`security.md`) — no hardcoded secrets; ownership fields from the
  session, never caller input; input validated at the boundary; parameterized
  queries; PII kept out of logs/output.
- **Data safety** (`data-safety.md`) — project DB patterns followed (RLS, migration
  flow, types regeneration); nothing touches prod outside the flow.
- **Reuse** (`components.md`, `functions.md`) — no reimplementation of registered
  components/utilities; new shared code added to the registries in this PR.
- **Design** (`design.md`, frontend only) — tokens used, no raw values; new design
  values flagged against the brand file.
- **Tests** (`testing.md`) — every business rule has a test that fails if the rule
  breaks; error paths and auth boundaries covered; assertions on values, not call
  counts.
- **Docs** — behavior the docs describe changed? Update them in this PR; a drifted
  doc is a **Bug**, not a nit. Don't write docs for unchanged code.
- **Size & quality** (`engineering.md`) — files crossing the 1,000-line cap
  flagged; no dead code, unused imports, or debug leftovers; Conventional Commits.
