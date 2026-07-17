<!-- frame:rules/git v0.1.0 -->

# Git practices

## ⚠️ Non-negotiable safety checks — before EVERY commit, branch, push, and merge

No exceptions, no "it's just one line":

1. **Verify the branch, per repo.** Run `git branch --show-current` + `git status`
   immediately before acting. A persisted shell `cd` does NOT guarantee the repo or
   branch you assume. After any multi-repo command or `cd`, re-verify. "Back on main"
   is only real once confirmed in *that* repo.
2. **Verify the contents.** Before committing, inspect `git status --short` +
   `git diff --stat` and confirm ONLY intended changes are staged. Before creating a
   branch, know what HEAD you're branching from — a branch cut from a feature branch
   silently carries that feature's unmerged commits.
3. **Before any merge** — especially any `--admin` merge — run
   `gh pr diff <n> --name-only` and confirm the file list matches the PR's stated
   purpose. If a `docs`/`chore` PR touches code or migrations, STOP and investigate.
4. **Know what a merge deploys.** If merging to the default branch triggers
   deployment (CI deploy, migration push, OTA update), never fast-track a merge
   without intending a deploy and having verified the diff.

> Cautionary tale (real incident, 2026-06-20, susty-mobile): a branch accidentally
> cut from a feature branch was `--admin`-squashed as a "chore(docs)" PR, dumping an
> unmerged feature onto main and auto-deploying a migration + UI to production.
> Skipping checks 1–3 is what caused it.

## Branch discipline

- **Start clean.** Begin new issue work only from an up-to-date default branch with a
  clean working tree, unless continuing existing work genuinely makes sense — state
  why when deviating.
- Branch naming: `feat/`, `fix/`, `chore/`, `docs/`, `test/` prefix + short
  description, matching the commit type.
- If an issue tracker is used, assign the issue to yourself before writing code.
- After opening a PR, return to the default branch so the next task starts clean.
- Push all commits before ending a session (`git log origin/<branch>..HEAD` must be
  empty). Never leave fix commits local.

## Commits

- **Conventional Commits**: `feat:`, `fix:`, `chore:`, `docs:`, `test:`, `refactor:`.
- No `Co-Authored-By:` lines, no AI-attribution footers in commits or PR bodies.
- Run the project's lint/typecheck/test commands (see `.claude/frame.json`) before
  committing.
- Commit related changes together; don't mix unrelated work in one commit.

## Merging — policy for this project

- **Merge mode**: `{{MERGE_MODE}}` (authoritative copy in `.claude/frame.json`).
  - `human-approval`: PRs merge only after required human approval + green CI, by a
    human (or after explicit human sign-off). Never auto-merge, never `--admin`.
  - `solo-auto`: Claude may merge its own PRs after green CI and a completed
    `/frame:review` cycle — but `--admin` still requires explicit in-session user
    confirmation, every time.
- Destructive git operations (force push, hard reset, branch force-delete, history
  rewrite) are blocked by the safety net. If one is genuinely required, explain why
  and direct the user to run it manually.

<!-- ── project-specific (preserved by /frame:sync) ─────────────────────── -->

{{PROJECT_SPECIFIC}}
