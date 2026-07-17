<!-- frame:rules/testing v0.1.0 -->

# Testing philosophy

**Risk-focused coverage** — test what hurts the business if it breaks. Don't test
glue code or thin wrappers.

## Principles

- **Real over mock.** Prefer testing real logic with meaningful assertions over
  verifying that mocks were called. A test that passes when the implementation is
  broken is worse than no test.
- **No shallow tests.** Don't test that a function calls another function — test
  that the *outcome* is correct. If a test's only assertion is
  `expect(mockFn).toHaveBeenCalled()`, it isn't catching real bugs.
- **Bug-first.** When you find a bug in production code, report it and suggest a
  fix. Never design a test to mirror a bug.
- **Never write tests just to hit a coverage number.** If new code is glue that
  doesn't warrant tests, say so rather than padding.

## What must be tested

- Money, scores, and core domain math — with real values; assert exact amounts.
- Customer-facing content (emails, SMS, notifications) — assert actual strings.
- Data transformations (form → record, record → UI) — assert no fields lost or
  corrupted.
- State machines (status transitions, availability) — guards and side effects per
  transition.
- Pure functions — always, with edge cases; cheapest and most valuable tests.
- Auth boundaries — the unauthenticated/unauthorized path.
- Error paths — DB errors, missing data, validation failures; state cleanup
  (loading flags reset, stale errors cleared).

## What doesn't need testing

- Thin pass-throughs (an action that just calls one query).
- Component rendering — cover critical user flows with E2E instead.
- Third-party library behavior.
- One-line wrappers.

## Test quality checklist — ask before writing any test

1. Would this test fail if the implementation had a real bug?
2. Does it test a business rule, not just code structure?
3. Are assertions on *values* (amounts, strings, flags), not call counts?
4. Does it cover an edge case or boundary, not just the happy path?

## When to run what

- During development: targeted tests only (`{{TEST_TARGETED_CMD}}`).
- Before committing / opening a PR: full suite (`{{TEST_CMD}}`).
- E2E (if present): before major deploys only.
- When adding or modifying business logic, server actions, or API routes: add or
  update the corresponding tests in the same PR.

<!-- ── project-specific (preserved by /frame:sync) ─────────────────────── -->

{{PROJECT_SPECIFIC}}
