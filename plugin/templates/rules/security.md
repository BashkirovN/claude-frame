<!-- frame:rules/security v0.1.0 -->

# Security practices — STRICT

These are followed strictly. If a compromise is unavoidable, STOP and flag it to
the user for explicit approval before proceeding — never silently accept a
security trade-off.

## Secrets & credentials

- **Never commit** `.env*` files or anything containing real credentials. Only
  `*.example` files with placeholders are committed.
- **Never hardcode** URLs, keys, tokens, or connection strings in source — always
  environment variables.
- Never print, log, or echo secrets — including into error messages, CI logs, or
  debugging output.
- Server-only secrets (service-role keys, signing keys) must never reach client
  bundles. Check the client/server boundary of every new env var.

## Input & data flow

- **Validate all external input** (user forms, API payloads, webhooks, query
  params) before any async work or DB call — schema validation at the boundary.
- **Parameterized queries only.** No string-built SQL. No string-built shell
  commands from user input.
- **Ownership from the session, never the caller.** `user_id` / `author_id` / any
  privilege-bearing field is always sourced from the authenticated session, never
  from client-supplied input.
- Sanitize anything rendered as HTML; never bypass the framework's escaping
  (`dangerouslySetInnerHTML` and equivalents need explicit justification).

## Auth & access control

- Every new endpoint/route/server action declares its auth requirement explicitly;
  default is authenticated + least privilege.
- Authorization is enforced server-side (RLS, middleware, guards) — client-side
  checks are UX, not security.
- Database access-control layers (e.g. RLS policies) are never disabled or
  loosened without explicit user approval (see `.claude/rules/data-safety.md`).

## PII

- Never export, log, or display customer/user PII (names, emails, phones,
  addresses) in code output, commits, files, or debugging sessions. When querying
  real data, select only IDs and non-PII columns needed.

## Dependencies & supply chain

- New dependencies: prefer well-maintained, widely-used packages; check for known
  advisories before adding.
- Pin or lock versions; upgrades of security-relevant packages get their own PR.
- Never pipe remote scripts into a shell (`curl … | sh`).

## When a task conflicts with these rules

1. State the conflict plainly and why the rule matters here.
2. Offer the secure alternative (there almost always is one).
3. Only proceed with the compromise after the user explicitly approves it, and
   record the approval in the PR description.

<!-- ── project-specific (preserved by /frame:sync) ─────────────────────── -->

{{PROJECT_SPECIFIC}}
