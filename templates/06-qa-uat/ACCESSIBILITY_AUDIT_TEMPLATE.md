# Accessibility Audit

> **Module**: M07 (QA & SIT) — run before M09 UAT; the same checklist applies to a Small project inside M06
> **Purpose**: Accessibility failures are cheap to fix in code and expensive to fix after launch (and legally expensive in a UU PDP / public-sector context). This is the audit, not the design guidance — the design rules live in `templates/02-design/COMPONENT_REQUIREMENTS_TEMPLATE.md`.
> **Output Location**: `docs/qa/ACCESSIBILITY_AUDIT.md`
> **Rule**: every row is PASS/FAIL with **evidence** (the exact snippet, the axe output, or a keyboard-test note). "It looks accessible" is not evidence.
> **Source**: Adapted from `ibelick/ui-skills` (MIT) — the 9-category priority model — with WCAG 2.2 AA & snapshot-mode checks from `addyosmani/web-quality-skills` (MIT), mobile/screen-reader checks from `wshobson/agents` (MIT), touch/native checks from `pbakaus/impeccable` (Apache-2.0), and SPA route-focus, roving tabindex, pre-mounted live-region, and viewport-zoom guards from `jakubkrehel/skills` (`better-accessibility`, MIT).

**Project**: [name] · **Environment**: staging / production · **Auditor**: [name] · **Date**: [YYYY-MM-DD]

---

## Priority order

| Priority | Category | Impact |
| :--: | :--- | :--- |
| 1 | Accessible names | **critical** |
| 2 | Keyboard access | **critical** |
| 3 | Focus & dialogs | **critical** |
| 4 | Semantics | high |
| 5 | Forms & errors | high |
| 6 | Announcements | medium-high |
| 7 | Contrast & states | medium |
| 8 | Media & motion | low-medium |
| 9 | Tool boundaries | **critical** |

---

## 1. Accessible names (critical)

| # | Check | Evidence | Status |
| :-: | :--- | :--- | :--: |
| 1.1 | Every interactive control has an accessible name | | [ ] |
| 1.2 | Icon-only buttons have `aria-label` or `aria-labelledby` | | [ ] |
| 1.3 | Every `input`, `select`, and `textarea` is labelled | | [ ] |
| 1.4 | Links have meaningful text (no "click here", no bare URL) and announce when opening a new window/tab (`target="_blank"`) | | [ ] |
| 1.5 | Decorative icons are `aria-hidden="true"` | | [ ] |

## 2. Keyboard access (critical)

| # | Check | Evidence | Status |
| :-: | :--- | :--- | :--: |
| 2.1 | No `div`/`span` used as a button without full keyboard support | | [ ] |
| 2.2 | Every interactive element is reachable by `Tab` | | [ ] |
| 2.3 | Focus is visible for keyboard users | | [ ] |
| 2.4 | No `tabindex` greater than `0` | | [ ] |
| 2.5 | `Escape` closes dialogs and overlays where applicable | | [ ] |
| 2.6 | **Dragging movements (WCAG 2.5.7)**: drag/sort/slider interactions offer a single-pointer alternative (e.g., move buttons or numeric input), set `touch-action` on pointer-drag surfaces, and clean up drag state on `pointercancel`/`lostpointercapture`/`blur` | | [ ] |
| 2.7 | **Target size minimum (WCAG 2.5.8)**: interactive pointer targets are at least `24×24 CSS px` (aim `44×44px` on touch surfaces); an undersized target passes the spacing exception only if a `24 CSS px` circle centered on its bounding box overlaps no other target or undersized target's circle | | [ ] |
| 2.8 | **Bypass blocks (WCAG 2.4.1)**: pages with repeated navigation provide a working "Skip to main content" link (visible on focus) targeting `<main>` | | [ ] |
| 2.9 | **SPA route-change focus & title**: client-side navigation updates `document.title` and moves focus to the new view's `<h1>` or `<main>` | | [ ] |
| 2.10 | **Composite widget keyboard model**: tabs, menus, and toolbars use roving tabindex (`0` active, `-1` others), or `aria-activedescendant` when focus must stay inside an input (combobox) | | [ ] |

## 3. Focus & dialogs (critical)

| # | Check | Evidence | Status |
| :-: | :--- | :--- | :--: |
| 3.1 | Modals trap focus while open — prefer native `<dialog>` via `showModal()` (auto-`inert` background + `Escape`); custom overlays set `inert` on the background plus `role="dialog"` and `aria-modal="true"`. Verify at runtime: accessibility snapshot lists only dialog controls, `activeElement` moves inside, background clicks are blocked, and `Escape` returns focus to trigger | | [ ] |
| 3.2 | Focus is restored to the trigger on close | | [ ] |
| 3.3 | Initial focus is set inside the dialog | | [ ] |
| 3.4 | Opening a dialog does not scroll the page unexpectedly | | [ ] |
| 3.5 | **Focus not obscured (WCAG 2.4.11)**: keyboard-focused elements are not hidden behind sticky headers, footers, or floating bars (`scroll-margin-top`/`bottom` applied) | | [ ] |
| 3.6 | **Disabled controls & hit-target integrity**: never attach tooltips to natively `disabled` controls (use adjacent text or `aria-disabled="true"` + explicit pointer/keyboard block); decorative glows/overlays set `pointer-events: none`; never place `aria-hidden="true"` on an ancestor of a focusable control | | [ ] |

## 4. Semantics (high)

| # | Check | Evidence | Status |
| :-: | :--- | :--- | :--: |
| 4.1 | Native elements (`button`, `a`, `input`) preferred over role hacks | | [ ] |
| 4.2 | If a `role` is used, its required ARIA attributes are present | | [ ] |
| 4.3 | Lists use `ul`/`ol` with `li` | | [ ] |
| 4.4 | Heading levels are not skipped | | [ ] |
| 4.5 | Tables use `th` for headers where applicable | | [ ] |
| 4.6 | **Exactly one `h1` per page**, and it is the page's real subject | | [ ] |
| 4.7 | **Headings are not used for visual size.** A section title that is small text is still a heading; a big decorative number is not. Markup follows outline, CSS follows appearance. | | [ ] |
| 4.8 | **Consistent help (WCAG 3.2.6)**: help, support, contact, or FAQ links appear in consistent relative order across pages where provided | | [ ] |

**4.6/4.7 are measurable, so measure them.** One command per route:

```bash
curl -s "$URL" | grep -o '<h[1-6]' | sort | uniq -c
```

Any page reporting `25 h1` has used the top heading level as a font-size utility. That is a defect even when the page looks correct, because a screen reader's outline becomes a list of 25 equal topics. The fix is one `h1` for the page subject and `h2`/`h3` for sections, restyled with classes. Static templates are the usual offender, because a component copied six times carries its `h1` with it.

## 5. Forms & errors (high)

| # | Check | Evidence | Status |
| :-: | :--- | :--- | :--: |
| 5.1 | Errors are linked to fields with `aria-describedby` | | [ ] |
| 5.2 | Required fields are announced | | [ ] |
| 5.3 | Invalid fields set `aria-invalid="true"` | | [ ] |
| 5.4 | Helper text is associated with its input | | [ ] |
| 5.5 | A disabled submit action explains **why** it is disabled | | [ ] |
| 5.6 | **Redundant entry (WCAG 3.3.7)**: information already entered in the same session/flow is auto-populated or selectable rather than re-typed | | [ ] |
| 5.7 | **Accessible authentication (WCAG 3.3.8)**: login flows never block password paste/autofill or require cognitive puzzles without a passkey, magic-link, or paste-friendly alternative | | [ ] |
| 5.8 | **Input purpose & predictable change (WCAG 1.3.5 / 3.2.2)**: personal/auth fields set standard `autocomplete` attributes (`name`, `email`, `tel`, etc.), and changing an input/select never triggers an unexpected navigation or auto-submit | | [ ] |

## 6. Announcements (medium-high)

| # | Check | Evidence | Status |
| :-: | :--- | :--- | :--: |
| 6.1 | **Three-mechanism announcement discipline**: `aria-describedby` for field validation; `role="status"` (polite) for non-urgent toasts/counts (never `aria-live="assertive"` on success toasts); `role="alert"` strictly for urgent untied errors. Pre-render empty polite live regions before updating text (mounting `{msg && <div role="status">}` together often fails to announce) | | [ ] |
| 6.2 | Loading states use `aria-busy` or status text | | [ ] |
| 6.3 | Toasts are **not** the only way critical information is conveyed | | [ ] |
| 6.4 | Expandable controls use `aria-expanded` and `aria-controls` | | [ ] |

## 7. Contrast & states (medium)

| # | Check | Evidence | Status |
| :-: | :--- | :--- | :--: |
| 7.1 | Text and icons meet the contrast targets (4.5:1 text / 3:1 UI) | | [ ] |
| 7.2 | Hover-only interactions have keyboard equivalents | | [ ] |
| 7.3 | Disabled states do not rely on colour alone | | [ ] |
| 7.4 | No focus outline is removed without a visible replacement | | [ ] |
| 7.5 | **Zoom, 320px reflow & text spacing (WCAG 1.4.4 / 1.4.10 / 1.4.12)**: layout survives 200% zoom, 320px width reflow without horizontal scroll, and increased text spacing (`line-height: 1.5`, `letter-spacing: 0.12em`, `word-spacing: 0.16em`); text containers use `min-height` (not fixed `height`), and viewport meta never sets `maximum-scale=1` or `user-scalable=no` | | [ ] |
| 7.6 | **Hover/focus overlays (WCAG 1.4.13)**: tooltips and popovers triggered on hover/focus are dismissible (`Escape`), hoverable, and persistent until dismissed or blurred | | [ ] |
| 7.7 | **High contrast, forced colors & reduced transparency**: UI remains legible under `prefers-contrast: more` / OS Forced Colors mode, and any translucent/blur chrome provides a solid fallback under `prefers-reduced-transparency: reduce` (or iOS `accessibilityReduceTransparency`) | | [ ] |

## 8. Media & motion (low-medium)

| # | Check | Evidence | Status |
| :-: | :--- | :--- | :--: |
| 8.1 | **Alt text by purpose**: decorative images use `alt=""`; informative images describe meaning; functional images/icon buttons describe the **action** (e.g. "Delete project", never the glyph name "Trash icon") | | [ ] |
| 8.2 | Videos with speech provide captions where relevant | | [ ] |
| 8.3 | `prefers-reduced-motion` is respected via tiered degradation (WCAG 2.3.3/C39: remove parallax/large displacement/smooth-scroll hijacking, soften small entrances to ≤200ms opacity fade, keep focus rings & essential progress; verified in both normal & `--reduced-motion=reduce` states, including JS/GSAP/Framer loops) | | [ ] |
| 8.4 | No media autoplays with sound | | [ ] |
| 8.5 | **Pause, Stop, Hide (WCAG 2.2.2 Level A)**: any auto-playing motion lasting >5s (carousel, marquee, looping video) has a visible pause/stop control for all users and starts paused under `prefers-reduced-motion: reduce` | | [ ] |

## 9. Tool boundaries (critical)

| # | Check | Evidence | Status |
| :-: | :--- | :--- | :--: |
| 9.1 | Minimal, targeted changes — no unrelated refactoring | | [ ] |
| 9.2 | No ARIA added where native semantics already solve the problem | | [ ] |
| 9.3 | No UI-library migration unless requested | | [ ] |

---

## 10. Screen-reader & native mobile pass (conditional)

Mark `N/A` with a short reason when the project has no native mobile app (aligns with M07 Step 7c) or when formal screen-reader matrix testing is out of scope for the project scale.

**Minimum screen-reader coverage (for Medium/Large/Enterprise public web or regulated apps)**: test both **Browse/Virtual** and **Focus/Forms** modes on **NVDA + Firefox/Chrome (Windows)** and **VoiceOver + Safari (macOS/iOS)**; add **TalkBack + Chrome (Android)** for mobile-heavy audiences.

| # | Check (conditional — web SR / native mobile) | Evidence | Status |
| :-: | :--- | :--- | :--: |
| 10.1 | **Screen-reader smoke walk**: primary flow, headings/landmarks, and live-region errors announce accurately in Browse and Focus/Forms modes | | [ ] |
| 10.2 | **Native mobile touch targets & spacing**: interactive controls meet platform norms (`≥44×44pt` iOS HIG / `≥48×48dp` Android Material) with `≥8dp` separation | | [ ] |
| 10.3 | **Native VoiceOver / TalkBack navigation**: swipe focus order is logical, cards group related text sensibly, decorative images are hidden, and swipe/complex gestures expose explicit accessibility actions or button alternatives | | [ ] |
| 10.4 | **Dynamic Type / `sp` text scaling**: mobile text scales cleanly up to 200% (iOS Dynamic Type / Android `sp`) without truncation or overlapping controls | | [ ] |
| 10.5 | **Native conformance, adaptivity & runtime hygiene**: iOS edge-swipe back and Android predictive Back remain intact; content clears notch/Dynamic Island/home indicator/IME keyboard insets; tablet/Split View/landscape/foldable postures adapt without stretched phone layouts; long lists are virtualized (`FlatList`/`LazyColumn`) and thumbnails do not decode full-size images | | [ ] |

---

## Automated evidence (paste raw output)

```bash
# 1. axe-core via Playwright (install once: npm i -D @axe-core/playwright)
#    Run against each route at 375px and 1440px.
npx playwright test a11y.spec.ts --reporter=list

# 2. Lighthouse accessibility category (use snapshot mode for authenticated/post-interaction views to preserve session state)
npx lighthouse https://staging.example.com --only-categories=accessibility --quiet \
  --chrome-flags="--headless" --output=json --output-path=/tmp/a11y.json
node -e "const r=require('/tmp/a11y.json');console.log('score',r.categories.accessibility.score)"

# 3. Rendered accessibility-tree check (DevTools Accessibility panel or browser MCP snapshot)
#    Verify computed accessible names, roles, states, and landmarks on rendered DOM — not static JSX alone.

# 4. Keyboard walk (manual, 5 minutes — do this by hand, not by script)
#    Tab through the primary flow: can you reach and operate every control without sticky chrome hiding focus?
#    Shift+Tab back: does focus return sensibly? Escape: does it close?
```

**Manual keyboard pass is not optional.** Automated tools catch roughly a third of real issues; the rest need a human with a keyboard.

---

## Verdict

- **Blocking failures**: [list — any critical category]
- **WCAG 2.2 AA claim**: [ ] supportable · [ ] not supportable — do not claim conformance without the manual pass
- **Ready for UAT**: [ ] yes · [ ] no
- **Notes / deliberate exceptions**: [e.g. "third-party embedded widget; vendor owns its a11y"]
