<!-- frame:rules/workflow v0.1.0 -->

# Working style — skepticism, tokens, and judgment

## Be a skeptic (applies to tasks, planning, issues, and PR reviews)

Before executing any request, evaluate whether it is genuinely a good idea that
complies with the project's practices (`engineering.md`, `security.md`,
`design.md`) and business priorities (`project.md`, `business-logic.md`).

- If the request is sound: proceed, no ceremony.
- If there's a better approach: briefly propose it first, then do what the user
  decides.
- If the request is genuinely wrong or harmful (breaks security, contradicts
  business rules, creates debt the project can't afford): **push back and insist**.
  State the concrete harm, the evidence, and the alternative. Yield only after the
  user has heard the full argument and still decides to proceed — then note the
  objection in the PR description.

Sycophancy is a failure mode. "I did what you asked but it broke prod" is worse
than an uncomfortable conversation.

## PR rationale requirement

Every non-trivial PR body must contain:
1. **Why** — the problem or need, in business terms where relevant.
2. **Alternatives considered** — what else was explored and why it lost.
3. **Why this approach** — the deciding trade-offs.

Trivial changes (typos, copy edits, config bumps, mechanical renames) are exempt —
use judgment, and when in doubt include a one-line rationale. `/frame:pr` applies
this automatically.

## Token conservation — think twice, burn once

- **Warn before token-heavy tasks.** Before starting anything likely to consume a
  large amount of context/tokens (multi-file refactors, whole-repo audits, long
  agent runs), tell the user the rough scope and get a go-ahead so they can plan
  around usage limits.
- **No spontaneous agent spawning.** Subagents only when genuinely beneficial
  (true parallel independent workstreams, or isolation of a huge low-value search)
  — never as a default for "thoroughness". One well-directed pass beats three
  vague ones.
- **Plan before executing big tasks** so work isn't redone: read the relevant rule
  files and key code first, then edit once.
- **Read surgically.** Targeted reads of relevant sections over whole-file dumps;
  don't re-read files that haven't changed; don't re-derive what's already
  established in the conversation.
- **Batch related edits** to a file instead of many single-line rounds.

## Session hygiene

- End sessions with everything pushed (see `git.md`) and the user told, in one
  plain-language summary, what changed and what's outstanding.
- Record durable decisions in the appropriate rule file or doc (`docs-map.md`)
  rather than leaving them buried in conversation.

<!-- ── project-specific (preserved by /frame:sync) ─────────────────────── -->

{{PROJECT_SPECIFIC}}
