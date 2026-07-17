---
name: setup
description: Interactive framework setup — scans the project, mines local Claude memories, interviews the user, and generates a complete tailored Claude Code configuration (CLAUDE.md, rule files, safety net, manifest). Also used to re-run/upgrade an existing installation.
---

# /frame:setup — install the frame framework into this project

You are installing the claude-frame quality framework. The outcome is a committed,
project-tailored configuration: a lean `CLAUDE.md`, per-topic rule files in
`.claude/rules/`, a hard safety net, and a `.claude/frame.json` manifest.

**Prime directive — strictly better, never worse.** If this project already has any
setup (CLAUDE.md, commands/skills, settings, hooks, memories), your job is to
*reorganize and preserve*, not replace. No original rule may be lost or weakened
without the user explicitly approving it.

Templates live in `${CLAUDE_PLUGIN_ROOT}/templates/`. Placeholders are `{{LIKE_THIS}}`.

## Phase 0 — Scope warning

This is a token-heavy, interactive task (typically 30–60 minutes of session time).
Tell the user the scope and confirm they want to proceed now.

## Phase 1 — Scan (before asking anything)

Inventory the project so the interview confirms findings instead of asking cold:

1. **Stack & commands**: package.json / lockfiles / pyproject.toml etc. → language,
   framework, package manager, lint/typecheck/test/build commands, test runner.
2. **Structure**: top-level layout, UI component dirs, utils dirs, migrations dir.
3. **Existing Claude setup**: CLAUDE.md, CLAUDE.local.md, `.claude/` (commands,
   skills, settings.json, hooks, rules), `.mcp.json`. Read all of it.
4. **GitHub side**: `.github/` (PR template, issue templates, workflows), branch
   protection if `gh api repos/{owner}/{repo}/branches/<default>/protection` is
   accessible, CI deploy triggers (what does merging to default branch run?).
5. **Database**: migration files, ORM/client config, env var names hinting at
   prod/test environments (never read actual secret values).
6. **Docs**: README, docs/ — note candidate entries for `docs-map.md`, brand/design
   files, business-logic docs.
7. **Reuse candidates**: shared component dirs and utility modules → candidate rows
   for `components.md` / `functions.md` registries (top ~15 each by usage, not an
   exhaustive dump).

## Phase 2 — Mine local Claude memories

Everything the framework generates will be **committed and pushed**, so nothing
moves from memory to repo without explicit triage.

1. Read the project's memory directory: `~/.claude/projects/<encoded-project-path>/memory/`
   (the encoding replaces `/` with `-`; find it by listing `~/.claude/projects/` and
   matching the current path). Read `MEMORY.md` and each memory file. Also read
   `CLAUDE.local.md` if present.
2. Extract candidate durable facts (conventions, gotchas, decisions, preferences).
   Skip session-specific noise.
3. Present them in a numbered list and have the user sort each into:
   - **commit** → goes into the appropriate rule file;
   - **private** → goes into the private layer (Phase 4);
   - **drop** → discarded.
   Offer sensible defaults per fact (e.g. anything mentioning people, money
   negotiations, or non-public strategy defaults to **private**).

## Phase 3 — Interview

Go topic by topic. For each: present what the scan found, ask the user to confirm
or correct. **Answers are free-form** — the user may reply with text, a URL (fetch
it), or a local file path (read it). Use AskUserQuestion for closed choices and
plain conversation for open ones. Topics:

1. Project identity: description, goals, audience, trajectory, constraints, team &
   roles (→ `project.md`).
2. Merge policy: `solo-auto` vs `human-approval`; is `--admin` ever acceptable
   (default no) (→ `frame.json`, `git.md`).
3. Database: provider, prod vs test identifiers, migration flow, what deploys on
   merge (→ `data-safety.md`, `frame.json.guard` — add prod refs as `askPatterns`
   or `denyPatterns`).
4. Business logic: where do critical values live (existing doc? interview them?)
   (→ `business-logic.md`).
5. Design (frontend projects only): brand file location, token source
   (→ `design.md`).
6. Docs: business documents, dashboards, external links (→ `docs-map.md`).
7. Vendor safety: based on detected stack, recommend vendor-native AI-safety
   features (Supabase read-only/scoped MCP, GitHub branch protection + fine-grained
   PATs, read-only DB roles, test-mode payment keys). Record accepted ones
   (→ `data-safety.md` "Status" line; offer to apply `.mcp.json` changes).
8. GitHub extras: offer PR template / issue templates / CI skeleton from
   `templates/github/` — only what's missing; never overwrite existing ones without
   showing a diff and getting approval.

## Phase 4 — Generate

On a **fresh branch** (`chore/frame-setup`), never on the default branch:

1. `.claude/rules/*.md` from `templates/rules/` — fill placeholders; skip
   `design.md`/`components.md` for projects with no frontend. Migrated original
   rules go under the `<!-- ── project-specific -->` marker of the matching file,
   **verbatim** unless the user approved rewording.
2. `CLAUDE.md` from `CLAUDE.template.md` — ≤150 lines target, 200 hard cap. If an
   existing CLAUDE.md exists: its content is redistributed into rule files; only
   identity/stack/commands/critical-invariants stay in CLAUDE.md. Keep the private
   import line.
3. `.claude/frame.json` from `frame.template.json` — fill everything gathered.
4. `.claude/settings.json` from `settings.template.json` — **merge** with any
   existing settings (union of deny/ask lists; never drop an existing permission
   without approval).
5. `.claude/hooks/guard.sh` — copy from `${CLAUDE_PLUGIN_ROOT}/hooks/guard.sh` and
   `chmod +x`, so the safety net also protects teammates who don't have the plugin.
6. **Private layer**: create `~/.claude/frame/<repo-slug>.private.md` (repo-slug =
   repository name, lowercase). Seed it with the facts triaged **private** in
   Phase 2, organized under headings. This file is never committed; the CLAUDE.md
   import line loads it only on machines where it exists.
7. Existing `.claude/commands/*` that overlap frame skills (e.g. a local
   `review.md`): ask the user — keep as project override (project commands win over
   plugin skills), or retire in favor of the frame version. Never delete silently.
8. `.github/` extras accepted in Phase 3.

**Conflict rule:** wherever an original rule contradicts a framework default,
present both versions and let the user pick. Existing *stricter* rules win by
default.

## Phase 5 — No-loss audit & PR

1. Produce a mapping table: every original rule/command/permission → its new
   location (or "kept in place"). Explicitly list anything NOT carried over, with
   reasons. Get user sign-off.
2. Verify: CLAUDE.md ≤200 lines; every rule file ≤120 lines (baseline part); all
   JSON files parse; guard.sh executable; no placeholder `{{…}}` left unfilled.
3. Commit (Conventional Commits), push the branch, open a PR using the rationale
   format from `workflow.md`. Do not merge — leave that to the project's merge
   policy.
