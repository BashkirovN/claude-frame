# claude-frame

A project-quality framework for [Claude Code](https://code.claude.com). One public
repo that any project pulls from: an interactive `/frame:setup` scans the project,
interviews you, and generates a complete, tailored Claude Code configuration —
lean `CLAUDE.md`, per-topic rule files, a hard safety net against destructive
commands, and PR/review workflow skills.

Business specifics (pricing, scoring, brand values) never live here — they belong
to each project. This repo holds only generic rules, templates, and skills.

## Install

```
/plugin marketplace add BashkirovN/claude-frame
/plugin install frame@claude-frame
```

Then, inside any project:

```
/frame:setup
```

Skills are also invocable unprefixed (`/pr`, `/review-merge`) when the name doesn't
collide with a built-in or project command; use the `frame:` prefix when it does.

## What a project gets

```
CLAUDE.md                    # ≤150 lines: identity, stack, commands, critical invariants, rules index
.claude/
  frame.json                 # manifest: version, commands, merge policy, DB refs, guard patterns
  settings.json              # deny/ask permission lists (committed — whole team protected)
  hooks/guard.sh             # vendored safety-net hook (works without the plugin)
  rules/                     # per-topic rule files, loaded on demand, not per-session
    git.md  engineering.md  security.md  data-safety.md  testing.md  workflow.md
    design.md  components.md  functions.md          # frontend projects
    business-logic.md  project.md  docs-map.md
.github/                     # optional: PR template (rationale required), issue templates, CI skeleton
~/.claude/frame/<repo>.private.md   # private layer — loaded via import, never committed
```

`CLAUDE.md` stays small because `@import`ed files load every session; the rule
files are *pointed to* instead and read when the task calls for them. Only the
private layer uses an import (missing-file imports are skipped harmlessly for
teammates).

## Skills

| Skill | What it does |
|---|---|
| `/frame:setup` | Scan → mine local memories (with commit/private/drop triage) → interview (free-form answers, URLs, file pointers) → generate files → no-loss audit → PR. Strictly-better invariant: existing rules are reorganized and preserved, never lost. |
| `/frame:sync` | Upgrade a project to the current framework version; regenerates baselines above the `project-specific` marker, preserves everything below it. |
| `/frame:pr` | Branch + diff verification → project checks → review cycle → Conventional Commit → PR with Why / Alternatives / Why-this-approach rationale. |
| `/frame:review` | Iterative review-and-fix cycles (≥2 clean, ≤5). Fix mode on your own work; report-only on others' PRs. Checklist defers to the project's rule files. |
| `/frame:review-merge <PR#>` | Review → fix → update branch → wait for CI → approve (others' PRs only) → merge per the project's merge policy. `--admin` always requires explicit per-merge user confirmation. |

## Safety net — four layers

1. **`permissions.deny`** (committed settings.json): force-push, hard reset,
   `git clean`, branch force-delete, history rewrite, `rm -rf`, repo deletion,
   `prisma migrate reset` — hard-blocked, with direction to manual execution.
2. **`permissions.ask`**: `gh pr merge`, `git rebase`, `git push`,
   `supabase db push` — explicit prompt every time.
3. **PreToolUse guard hook** (`guard.sh`, both plugin-level and vendored into the
   project): catches what prefix matching can't — flags buried in compound
   commands, destructive SQL (`DROP`, `TRUNCATE`, `DELETE` without `WHERE`,
   RLS disabling), linked-DB resets — plus per-project patterns from
   `frame.json.guard` (e.g. a production project ref). Fail-open by design;
   layers 1–2 are the independent backstop.
4. **Vendor-native controls**, recommended by setup per stack: Supabase read-only
   scoped MCP, GitHub branch protection + fine-grained PATs, read-only DB roles,
   test-mode payment keys.

Override remains possible by editing `settings.json` / `frame.json` by hand —
deliberately manual, last-resort.

## File-size policy

| File | Target | Needs explicit approval |
|---|---|---|
| CLAUDE.md | ≤150 lines | >200 |
| Rule files | ≤120 lines | — |
| New code modules | ~500 lines | crossing 1,000 |

Existing oversized files aren't retroactively split — flagged for opportunistic
splitting when heavily touched. Generated files exempt.

## Design decisions

- **Markdown in git, no Obsidian.** Claude consumes plain markdown; wikilinks and
  vault config add nothing for agents. Open the folder in Obsidian if you like —
  nothing here prevents it.
- **Skills over bash for setup.** Only a model can interpret free-form interview
  answers, fetch links, read pointed-to files, and honor a "strictly better, never
  worse" migration invariant.
- **Rules committed per-project.** The framework is the template source; each
  project owns its generated files, so teams see rules in review and projects can
  diverge below the `project-specific` markers without losing upgradability.

## Versioning

Semver in `plugin/.claude-plugin/plugin.json`, human log in [CHANGELOG.md](CHANGELOG.md).
Projects record their installed version in `.claude/frame.json`; `/frame:sync`
bridges the gap. Update the plugin itself with `/plugin marketplace update claude-frame`.

## Repo layout

```
.claude-plugin/marketplace.json   # marketplace manifest
plugin/
  .claude-plugin/plugin.json      # the "frame" plugin
  skills/{setup,sync,pr,review,review-merge}/SKILL.md
  hooks/hooks.json + guard.sh     # PreToolUse safety net
  templates/                      # CLAUDE.md, settings, frame.json, rules/, github/
```

## License

MIT
