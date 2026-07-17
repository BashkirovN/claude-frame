---
name: sync
description: Update a project's frame-generated files to the currently installed framework version, preserving all project-specific content. Run after the frame plugin updates.
---

# /frame:sync — upgrade this project to the current framework version

1. **Version check.** Read `frameVersion` from `.claude/frame.json` and the current
   plugin version from `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json`. If equal,
   report "already up to date" and stop. If `.claude/frame.json` is missing, tell
   the user to run `/frame:setup` instead and stop.
2. **What changed.** Read `${CLAUDE_PLUGIN_ROOT}/../CHANGELOG.md` (falling back to
   fetching it from https://github.com/BashkirovN/claude-frame) and summarize the
   entries between the two versions for the user before touching anything.
3. **Regenerate baselines only.** On a fresh branch (`chore/frame-sync-<version>`):
   - For each file in `.claude/rules/` that has a `<!-- frame:rules/<name> vX -->`
     header: replace everything **above** the
     `<!-- ── project-specific (preserved by /frame:sync) ── -->` marker with the
     new template baseline, re-filling the same placeholders from `.claude/frame.json`
     and the old file's values. Everything below the marker is preserved byte-for-byte.
   - A rule file without the marker or header is user-managed — leave it alone and
     note it in the report.
   - `CLAUDE.md`: same marker logic. Keep it within the size cap.
   - `.claude/hooks/guard.sh`: replace with the new plugin copy (`chmod +x`) — it is
     framework-owned. If the project modified it, show the diff and ask first.
   - `.claude/settings.json`: add any NEW deny/ask entries from the template; never
     remove existing entries.
4. **Manifest.** Update `frameVersion` (and any new schema fields, defaulted) in
   `.claude/frame.json`.
5. **Report & PR.** Show a per-file summary of what changed. Verify no
   project-specific content was altered (diff below markers must be empty). Commit,
   push, open a PR per the project's workflow. Do not merge.

If a template changed in a way that conflicts with project-specific content (e.g. a
baseline now covers something the project stated differently), surface the conflict
and let the user pick — stricter wins by default.
