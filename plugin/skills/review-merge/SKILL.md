---
name: review-merge
description: Full pipeline for a specified PR — review, fix, update with the base branch, wait for CI, approve where applicable, and merge according to the project's merge policy. Usage - /frame:review-merge <PR number>.
---

# /frame:review-merge <PR#> — review, fix, and land a pull request

Requires a PR number in `$ARGUMENTS`. Read `.claude/rules/git.md` and the
`mergePolicy` in `.claude/frame.json` **first** — they gate everything below.

## Policy gate

- `mergePolicy.mode` is `human-approval` → you may review, fix, update, and wait
  for CI, but **merging is out of bounds**. Say so up front, do the pre-merge work,
  and hand the merge to a human.
- `mergePolicy.mode` is `solo-auto` → you may merge after the pipeline passes.
- `--admin` (bypassing branch protection): only if `mergePolicy.adminMergeAllowed`
  is true, AND CI is green or provably stuck-not-failing, AND the user explicitly
  confirms **this specific merge** in this session. The safety net will prompt on
  the command — that prompt is the confirmation point, never something to work
  around.

## Pipeline

1. **Inspect.** `gh pr view $ARGUMENTS --json state,author,title,body,baseRefName,headRefName`.
   Not OPEN → report and stop. Then the git-safety check from `git.md`:
   `gh pr diff $ARGUMENTS --name-only` — the file list must match the PR's stated
   purpose; a `docs`/`chore` PR touching code or migrations means STOP and
   investigate. Know what merging deploys (see `data-safety.md`).
2. **Review & fix.** Run the `/frame:review` cycle. Own PR (or teammate's where
   fixes are welcome — ask if unclear): fix and commit on the PR branch. Someone
   else's PR in report-only context: post/report findings and stop unless issues
   are trivial and you're invited to fix.
3. **Update with base.** If behind: `gh pr update-branch $ARGUMENTS`, or rebase
   locally if the project prefers rebase (`git.md` project-specific section) —
   note that rebase triggers an approval prompt by design. Re-run local checks
   after updating; resolve conflicts carefully and re-review anything touched by
   conflict resolution.
4. **Wait for CI.** `gh pr checks $ARGUMENTS --watch`. Failures → diagnose and fix
   (back to step 2), never merge around a red check. Report progress if the wait
   is long.
5. **Approve** — only applicable when the PR author is someone else
   (GitHub forbids self-approval): if the review cycle ended clean, submit the
   approval with a short summary of what was verified
   (`gh pr review $ARGUMENTS --approve --body …`). Never approve work you
   haven't fully reviewed.
6. **Merge** per policy: squash-merge by default (`gh pr merge $ARGUMENTS
   --squash`), or the project's configured strategy. `--admin` only through the
   gate above. After merging: confirm branch deletion per project convention,
   verify any deploy that the merge triggers has started/succeeded, and report
   the outcome.
7. **Land back clean.** Return to the default branch, pull, and confirm a clean
   working tree.

If anything in the pipeline feels off — diff doesn't match the story, CI is flaky
in a way that hides a real failure, the PR closes an issue only partially — stop
and surface it rather than pushing through. Landing a bad merge is far more
expensive than pausing one.
