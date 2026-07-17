---
name: pr
description: Take the current work from branch check to an opened pull request — verify branch and diff, run project checks, commit with Conventional Commits, push, and open a PR with the rationale format. Use when work is ready to become a PR.
---

# /frame:pr — ship the current work as a pull request

Read `.claude/rules/git.md` and `.claude/rules/workflow.md` first; get project
commands and merge policy from `.claude/frame.json`.

## Step 1 — Verify where you are

- `git branch --show-current` + `git status` in THIS repo.
- On the default branch with changes? Create `feat|fix|chore|docs|test/<short-desc>`
  now, and confirm what HEAD you're branching from (`git log -1 --oneline`,
  up-to-date with origin).
- On a feature branch? Confirm it's the right one for this work and check what it
  was cut from (`git log --oneline origin/<default>..HEAD` — commits that aren't
  yours mean the branch carries someone else's work: STOP and sort it out).
- If this work closes an issue, assign it to yourself (`gh issue edit <n>
  --add-assignee "@me"`) if not already done.

## Step 2 — Verify the contents

- `git status --short` + `git diff --stat`: ONLY intended files. Investigate
  anything unexpected (generated files, lockfiles, unrelated edits) before staging.
- Check file-size caps (`engineering.md`): flag any file crossing 1,000 lines.

## Step 3 — Run the checks

Run the project's lint, typecheck, and test commands from `frame.json`. Fix
failures before continuing. For large test suites, targeted tests during iteration,
full suite before the PR.

## Step 4 — Review before publishing

Run the `/frame:review` cycle on the branch (fix mode). Do not open the PR until a
full review cycle reports zero issues.

## Step 5 — Commit & push

- Conventional Commits message; no AI-attribution footers.
- Push and verify nothing is left unpushed: `git log origin/<branch>..HEAD`.

## Step 6 — Open the PR

- Title ≤ 70 chars, conventional prefix.
- Body follows the repo's PR template if present, and per `workflow.md` must
  include for non-trivial changes: **Why**, **Alternatives considered**, **Why this
  approach** — plus summary bullets, `Closes #<issue>`, and a test plan. You judge
  triviality; when in doubt, include a one-line rationale.
- Apply labels/assignees/reviewers per project convention (see `git.md`
  project-specific section). Never request a review from the PR author.

## Step 7 — Land back clean

- Return to the default branch so the next task starts clean.
- Report: PR link, what it contains, CI status, and what happens next under the
  project's merge policy. Do NOT merge — that's `/frame:review-merge` or a human,
  per policy.
