<!-- frame:rules/design v0.1.0 -->

# UI/UX & design practices

## Precedence order (highest wins)

1. **The project's locked brand/design file**: `{{BRAND_FILE_PATH}}`
   — colors, typography, spacing, component specs defined there are law.
2. **Consistency with existing approved UI** — match what's already shipped.
3. General best practices below.

**Any deviation — a new color, font, size, radius, or component variant not in the
brand file — must be flagged to the user for explicit approval before use.**
Never silently introduce a new design value.

## Design tokens

- Always use defined constants/tokens before reaching for a raw value:
  colors, typography, spacing, radius, shadows from `{{TOKENS_LOCATION}}`.
- Raw values are acceptable only when something is genuinely unique and no token
  fits — not as a shortcut to avoid looking one up.
- New tokens are added to the token source (with approval), never inlined.

## UX best practices

- **States**: every async view handles loading, empty, error, and success states.
  No frozen screens — long-running work never blocks the UI; show progress and
  keep the app responsive.
- **Errors are actionable**: visible, human-readable, and non-blocking where the
  user can't fix the cause (e.g. offline in the field) — degrade gracefully.
- **Feedback**: every user action gets immediate feedback (optimistic UI or
  spinner within ~100ms); destructive actions get confirmation.
- **Accessibility**: semantic elements, labels on inputs and icon buttons,
  sufficient contrast (WCAG AA), visible focus states, touch targets ≥ 44px.
- **Responsive**: verify layouts at the project's supported breakpoints/devices;
  no horizontal overflow.
- **Consistency beats novelty**: reuse existing screens' patterns for navigation,
  forms, lists, and dialogs (see `components.md`) rather than inventing variants.
- **Copy**: match the product's established tone; no placeholder text in shipped
  UI.

## Review

`/frame:review` cross-checks any new color, font size, or radius against the brand
file and flags hardcoded values that bypass tokens.

<!-- ── project-specific (preserved by /frame:sync) ─────────────────────── -->

{{PROJECT_SPECIFIC}}
