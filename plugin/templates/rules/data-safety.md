<!-- frame:rules/data-safety v0.1.0 -->

# Database & data safety — MANDATORY

The safety net (`.claude/settings.json` deny/ask lists + `.claude/hooks/guard.sh`)
hard-blocks destructive commands. These rules cover what automation can't.

## Production identifiers

| Environment | Identifier | Notes |
|---|---|---|
| Production | `{{PROD_DB_REF}}` | {{PROD_DB_NOTES}} |
| Test / local | `{{TEST_DB_REF}}` | safe for any operation |

**Before any query against a live database: state which environment you are
targeting and verify the identifier.** Confusing environments causes data loss.

## Never-rules for production (no exceptions without explicit user approval)

1. **NEVER** run `DELETE`, `TRUNCATE`, or `DROP` on production tables.
2. **NEVER** run `UPDATE` or `INSERT` on production without approval of the exact
   query.
3. **NEVER** modify schemas (ALTER TABLE, add/drop columns, change types) outside
   the project's migration flow.
4. **NEVER** disable or modify RLS policies, triggers, or functions on production.
5. **NEVER** expose PII in output, commits, or logs (see `security.md`).
6. Read-only SELECTs for debugging are allowed — only the columns needed, no full
   PII rows.
7. If a destructive action is genuinely required: write the exact statement, explain
   the consequence, and direct the user to execute it manually. Working around the
   safety net is never the answer.

## Migration flow for this project

{{MIGRATION_FLOW_DESCRIPTION}}

- One migration file per change; never edit an applied migration.
- Migration timestamps/order: verify against the default branch before opening a PR
  (a stale timestamp breaks deploys).
- Schema change, regenerated types, and dependent code ship together in one PR.

## Vendor-native AI safety (recommended setup)

Use the safety features your vendors provide — they are stronger than prompt rules:

- **Supabase**: run the MCP server **read-only** and project-scoped
  (`--read-only --project-ref <test-ref>`); point tooling at a dev branch or test
  project, never prod; keep the service-role key out of any Claude-reachable env.
- **GitHub**: branch protection on the default branch (required reviews + CI);
  fine-grained PATs scoped to the repos and permissions actually needed.
- **Postgres/other DBs**: give agent tooling a read-only role; reserve write roles
  for migrations run by CI.
- **Payment/messaging providers (Stripe, Twilio, …)**: test-mode keys in all dev
  environments; live keys only in production secret stores.

Status in this project: {{VENDOR_SAFETY_STATUS}}

<!-- ── project-specific (preserved by /frame:sync) ─────────────────────── -->

{{PROJECT_SPECIFIC}}
