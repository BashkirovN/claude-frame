# Changelog

All notable changes to the frame plugin. `/frame:sync` reads this file to explain
what changed between a project's installed version (`.claude/frame.json`) and the
current plugin version.

Format: [Keep a Changelog](https://keepachangelog.com). Versions follow semver:
- **major** — breaking changes to generated file structure or frame.json schema
- **minor** — new rules, skills, guard patterns, or template sections
- **patch** — wording fixes, doc updates

## [0.1.0] — 2026-07-17

### Added
- Initial release: marketplace + `frame` plugin.
- Skills: `/frame:setup`, `/frame:sync`, `/frame:pr`, `/frame:review`, `/frame:review-merge`.
- PreToolUse safety-net hook (`guard.sh`) blocking destructive git/DB/filesystem commands.
- Rule templates: git, engineering, security, data-safety, testing, design, components,
  functions, business-logic, project, docs-map, workflow.
- Templates: CLAUDE.md, settings.json (deny/ask permissions), frame.json manifest,
  GitHub PR/issue templates, CI skeleton.
