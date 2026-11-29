# COMPONENT_REQUIREMENTS.md — Small Path (LITE)

> Target: ≥1000B. Lean inventory: primitives + composites only. No component library spec.
> ⛔ Produce only AFTER Step 0.5: a human-supplied reference exists in `docs/design/inspiration/`.

## Primitives

| Component | Canonical Class & Variants | Notes |
| :--- | :--- | :--- |
| Button | `.btn` + active variants (`.btn-primary`, `.btn-outline`, `.btn-secondary`, `.btn-ghost`, `.btn-destructive`) | ≥44px touch target; composites reuse ONLY variants listed here |
| Input | `.input` (text, numeric, password) | 16px font (iOS zoom guard); zero per-composite bg/border overrides |
| Select | `.select-popover` / `.form-select` | Consistent surface & border tokens |
| Badge / status | `.badge` + `.badge-success`, `.badge-warning`, `.badge-destructive` | non-color indicator required |

## Composites

| Component | Composed of (Reuses Primitives) | Used on |
| :--- | :--- | :--- |
| DataTable | table + pagination (`Button .btn .btn-outline` / `.btn-primary`) + `EmptyState` | SCR-00X |
| FormCard | `Input (.input)` + `Select` + `Button (.btn .btn-primary)` + inline errors | SCR-00X |
| Toast | `Badge (.badge)` + message + dismiss (`Button .btn .btn-ghost`) | global |

## Accessibility (WCAG 2.2 AA)

| Rule | Requirement |
| :--- | :--- |
| Text contrast | ≥ 4.5:1 body, ≥ 3:1 large text and UI borders |
| Touch targets | ≥ 44px on mobile, ≥ 36px on desktop |
| Focus | Every interactive element has a visible `:focus-visible` ring — never `outline: none` without a replacement |
| Inputs | ≥ 16px font size on mobile (below that, iOS zooms on focus) |
| Labels | Every input has a `<label>`; placeholder text is never the only label |
| Semantics | Real `<button>`/`<a>` elements — a clickable `<div>` is not a control |
| Motion | Respect `prefers-reduced-motion` |
| Images | Meaningful images have `alt`; decorative ones use `alt=""` |

## Rules (enforced)

- States per interactive component: default, hover, focus, disabled, loading.
- Primitive Composition Lock: Composites and screens MUST reuse Primitive classes (`.btn .btn-*`, `.input`, `.select-popover`, `.badge`) verbatim — never invent ad-hoc button colors or custom input/select fills inside a composite.
- Monetary inputs: `inputmode="numeric"` + live thousand separators (never `<input type="number">`).
- Icons: one family only; jangan pernah menggunakan emoticon/emoji, selalu gunakan icons (SVG).
- No glassmorphism, shadows ≤4px.
