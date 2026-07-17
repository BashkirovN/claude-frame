<!-- frame:rules/business-logic v0.1.0 -->

# Business logic — critical values & standards

**This file (and the sources it points to) is the source of truth for business
rules. Never assume, derive, or modify a business rule without explicit user
confirmation — even when a change looks like an obvious bug fix.** A "wrong-looking"
value may be a deliberate business decision.

## Authoritative sources

| Domain | Source of truth |
|---|---|
| {{BUSINESS_SOURCE_ROWS}} | |

Read the relevant section before touching any code in these areas.

## Critical values

{{CRITICAL_VALUES}}

## Protected areas — extra caution required

Code whose breakage directly costs money, customers, or trust. Changes here require
reading the relevant source of truth above, explicit user confirmation for any
behavioral change, and tests asserting exact values (see `testing.md`).

{{PROTECTED_AREAS}}

## Change protocol

1. Quote the current rule and its source.
2. State the proposed change and its business consequence.
3. Get explicit user approval.
4. Update code, tests, and this file (or the pointed-to doc) in the same PR.

<!-- ── project-specific (preserved by /frame:sync) ─────────────────────── -->

{{PROJECT_SPECIFIC}}
