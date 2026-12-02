# Anti-Vibe-Code Polish Audit (`docs/qa/POLISH_AUDIT.md`)

> **Purpose**: Catch the 33 tells that make a shipped project read as AI-generated. Run this **on the deployed staging URL** (not in the IDE) before M07 sign-off and again on production in M10 PVT.
> **Why it exists**: Functional gates pass, but the product still *looks* vibe-coded. These are the highest-signal cheap checks.
> **Rule**: every row is PASS/FAIL with **evidence** (screenshot path, command output, or URL). "Looks fine" is not evidence.

**Project**: [name] · **Environment**: staging / production · **Auditor**: [name] · **Date**: [YYYY-MM-DD]

---

## A. First Impression (run on a real phone, not devtools)

| # | Tell | Check | Evidence | Status |
|:--:|:--|:--|:--|:--:|
| 1 | **Horizontal scroll on mobile** | `document.documentElement.scrollWidth > window.innerWidth` on every route at 375px. No sideways scroll on any page. | | [ ] |
| 2 | **No favicon** | `/favicon.ico` returns 200; tab shows brand mark, not the framework default or blank. | | [ ] |
| 3 | **No meta description** | `<meta name="description">` present, unique per route, 120–160 chars. | | [ ] |
| 4 | **No custom 404** | Visit `/this-page-does-not-exist`. Renders branded 404 with a route back — not the framework default. | | [ ] |
| 5 | **Huge uncompressed images** | No image > 300 KB; hero ≤ 500 KB. Served as WebP/AVIF, `width`/`height` set (no layout shift). | | [ ] |
| 6 | **Generic stock hero** | Hero is product-specific (real UI screenshot, domain illustration, or brand composition) — not a smiling-people stock photo. | | [ ] |
| 7 | **No loading states** | Every data-driven view shows a skeleton/spinner; no blank flash or frozen UI on slow 3G (throttle to Slow 4G). | | [ ] |
| 8 | **Random spacing** | All margins/paddings come from the spacing scale (4/8/12/16/24/32/48). No `mt-[13px]` one-offs. | | [ ] |
| 9 | **Default Tailwind blue** | No unstyled `blue-500`/`indigo-600` defaults. Primary = `[BRAND_HEX]` from `DESIGN.md`. | | [ ] |
| 10 | **Expired / wrong copyright** | Footer year = current year (or `© 2024–2026` range). No 2024-only, no placeholder `[Year]`. | | [ ] |

---

## B. Sharing, Navigation & Content

| # | Tell | Check | Evidence | Status |
|:--:|:--|:--|:--|:--:|
| 11 | **No preview image when shared** | Paste the URL into WhatsApp/Slack/X. Card shows `og:image` (1200×630), `og:title`, `og:description`. Validate via the platform debugger. | | [ ] |
| 12 | **Broken links** | Crawl the deployed site (`lychee`/`linkinator`/manual). Zero 404s in nav, footer, CTAs, legal pages. | | [ ] |
| 13 | **Default page title** | Every route has a specific `<title>` (`Dashboard — Acme`), not `Create Next App` / `Vite + React` / `localhost`. | | [ ] |
| 14 | **Placeholder text left in** | Zero occurrences of lorem ipsum, `Product A`, `[Your Company]`, `test@example.com`, `TODO`, `Coming soon`. | | [ ] |
| 15 | **Console errors** | DevTools console clean on every route: no red errors, no 404 asset requests, no React hydration/key warnings. | | [ ] |
| 16 | **No hover states** | Every button/link/card has a visible hover **and** `:focus-visible` state. Nothing feels inert. | | [ ] |
| 17 | **No empty states** | Every list/table has a designed empty state (icon + explanation + primary CTA) — not a bare "No data" or blank box. | | [ ] |
| 18 | **Three different fonts** | ≤ 2 font families (one UI + optionally one mono). No 3+ families, no unstyled system fallback mixed with brand font. | | [ ] |
| 19 | **Forms with no error messages** | Submit each form empty and with invalid input → inline, specific, ≥13px, `aria-describedby`-linked error text. No silent failure. | | [ ] |
| 20 | **Buttons that go nowhere** | Click every button. Zero `href="#"`, zero dead handlers, zero "coming soon" toasts on primary actions. | | [ ] |

---

## B2. Code-Quality Tells (grep the diff, not the browser)

| # | Tell | Check | Evidence | Status |
|:--:|:--|:--|:--|:--:|
| 21 | **AI-slop comments** | Every added comment earns its place: no `// Increment counter` narration, no `// TODO: implement later` stubs, no commented-out dead code. | | [ ] |
| 22 | **Race condition on shared state** | For each mutation of stock/balance/counter/booking/status: is it inside a transaction with a row lock, unique constraint, or compare-and-swap? Is the webhook idempotent (dedupes on provider event ID)? Double-click submit — does it create two records? | | [ ] |
| 23 | **Cliché eyebrow badge / AI pill** | No decorative capsule pills above H1 (`[ ✨ AI Powered ]`, `[ Next-Gen ]`, `[ Beta ]`) with thin glowing borders. Headline goes straight to clear domain capability. | | [ ] |
| 24 | **Fabricated stats & testimonials** | Zero invented metrics ("10,000+ users", "99.9% uptime", "500M queries") and zero fake avatar testimonials. Real evidence only. | | [ ] |
| 24b | **AI writing shape (not just words)** | Rendered copy is free of the **structural** tells: contrast reveals ("Not X. Y."), negation lists, rhetorical-question-then-answer, colon reveals, tidy closers, wisdom-shaped sentences, self-narration, and "in today's fast-paced world" openers. Cap check: no more than one fragment drumbeat and one reflexive three per section. Full list + self-check: `references/design/AI_WRITING_TELLS.md`. | | [ ] |
| 25 | **Purple-to-blue gradient text** | No generic `bg-gradient-to-r from-blue-600 to-purple-600` text clips. Typography styling uses solid contrast tokens from `DESIGN.md`. | | [ ] |
| 26 | **Leaked spec IDs & slot placeholders** | Zero internal spec IDs (`SCR-01`, `SCR-02`) or technical placeholder text (`[WASM Canvas slot]`, `[slot]`, `[placeholder]`) leaking into rendered UI. View layer contains customer-facing domain copy only. | | [ ] |
| 27 | **Raw emoji / emoticons in place of icons** | Zero raw OS emoji used as action/nav icons. Standardized SVG icon system (e.g. Lucide React) used consistently. | | [ ] |
| 28 | **Layout deviation from inspiration** | Rendered layout faithfully reflects spatial hierarchy, padding density, and navigation structure from `docs/design/inspiration/` and `DESIGN.md`. | | [ ] |
| 29 | **Media & 3D layout shift (CLS)** | Image/media assets are modern formats (WebP/AVIF, <500KB). 3D/canvas slots have fixed aspect-ratio containers to prevent Cumulative Layout Shift. | | [ ] |
| 30 | **Base64 bloat in database** | Uploaded media files use object storage/CDN URLs. Zero raw base64 data URLs stored in relational database columns. | | [ ] |
| 31 | **Theme flashing (FOUC)** | Dark/Light mode toggle does not flash unstyled white background on page reload (inline `<script>` / `color-scheme` guard in `<head>`). | | [ ] |
| 32 | **Unbounded rate limiting on auth/upload** | Auth login, OTP requests, and media uploads enforce visible rate limiting or cooldowns to protect against brute force and billing spikes. | | [ ] |
| 33 | **Failed load disguised as empty state** | Force a 500/network failure on list/detail endpoints → shows concrete error copy + Retry action, never the "No data yet" empty state. | | [ ] |
| 34 | **Page-scoped aggregate totals** | Summary counters/KPIs above paginated lists query full filtered totals from backend aggregates, never `.length` of the active page slice. | | [ ] |
| 35 | **Calm-white slop & nested containers** | Passes *Cover-the-logo* & *Count-the-containers* (`AI_DEFAULTS_REFERENCE.md` §3.1): zero card-inside-card nesting, zero boilerplate `icon-tile`/`tracked-caps-label`, and URL holds filter/tab state on Back/refresh. | | [ ] |
| 36 | **200% zoom, keyboard reach & reduced motion** | Tested across `375 / 768 / 1280 / 1920` and 200% browser zoom with no clipped actions; Tab reaches all controls (zero `clickable-div`); `prefers-reduced-motion` respected. | | [ ] |

---

## C. Automated Evidence (paste raw output)

```bash
# 1. Dead links + asset 404s
npx linkinator https://staging.example.com --recurse --skip "mailto:*"

# 2. Page weight / image budget
npx lighthouse https://staging.example.com --preset=desktop --only-categories=performance --quiet --chrome-flags="--headless"

# 3. Metadata + OG tags present
curl -s https://staging.example.com | grep -E "og:image|<title>|meta name=\"description\"|favicon"

# 4. AI-slop comments in the diff (narrating + stub comments; TOD[O] avoids this file's own lint)
git diff origin/main...HEAD -- '*.ts' '*.tsx' '*.js' '*.py' '*.go' '*.php' '*.rb' \
  | grep -E "^\+.*(//|#)\s*(Import |Get the |Set the |Increment |Initialize |Create a |This (function|method|is)|TOD[O]:? (implement|add)|Add your logic)" \
  && echo "⚠️ SLOP COMMENTS FOUND" || echo "✅ no narrating/stub comments"

# 5. Unprotected read-modify-write (transaction-aware: tracks BEGIN/COMMIT + FOR UPDATE state)
awk '/UPDATE .*(stock|balance|qty|quantity|count|version)/ { if (!lock) print FILENAME":"FNR": "$0 } \
     { if (/FOR UPDATE|version =|BEGIN/) lock=1; if (/COMMIT|ROLLBACK/) lock=0 }' \
     $(find . -name "*.sql" -o -name "*.ts" -o -name "*.py" -o -name "*.php" | grep -v node_modules)
# No output = every mutation sits inside a locked transaction. Any printed line = investigate.

# 6. Static UI/UX anti-slop, accessibility & motion scan (web/mobile source)
python3 scripts/design/uiux_audit.py src/ --mode app --fail-on noticeable
```

**Lighthouse budget (record actual)**: Performance ≥ 85 · Best Practices ≥ 95 · SEO ≥ 95 · no console errors.
Actual: Perf [ ] · BP [ ] · SEO [ ]

**Performance**: `Not profiled.` *(Default when only reading code/dev/simulator; simulator and debug builds are not speed evidence. When profiled, record device, release/profile build, tool, and numbers.)*

---

## D. Verdict

- **Tells found**: [X] / 37
- **Rubric Score (`/24`, prefix `~` if estimated from code without runtime check)**:
  `Task path [ ]/4` · `Truth [ ]/4` · `Platform fit [ ]/4` · `States & input [ ]/4` · `Access [ ]/4` · `Specificity [ ]/4`
- **Blocking tells (must fix before sign-off)**: 1, 2, 4, 5, 7, 11, 13, 14, 15, 19, 20 (broken experience / leaked placeholder), **22 (unprotected race condition)**, **23, 24, 24b, 25 (AI slop tells, including structural copy shape)**, **26, 27, 28 (spec leaks, emoji icons, layout deviation)**, **29, 30, 31, 32 (media/3D layout shift, database base64 bloat, FOUC theme flash, unbounded rate limits)**, and **33, 34, 36 (error disguised as empty, page-only totals, keyboard/zoom traps)**.
- **Non-blocking but logged**: 21 (slop comments), 35 (calm-white polish), and the remaining polish rows.
- **Not checked (never mark skipped checks as PASS)**: [list untested viewports, devices, or flows]
- **Non-blocking polish (fix before M10 or log as post-launch)**: the remainder.

**Conclusion**: [ ] READY (0 blocking tells) · [ ] NOT READY ([X] blocking tells open)

**Signed off by**: [name] · **Date**: [YYYY-MM-DD]

---

> **Re-run requirement**: rows 1–25 MUST be re-verified on the **production domain** during M10 PVT. Staging-only verification is insufficient — CDN, minification, and env differences surface new tells (especially 5, 11, 15).

---

## E. The Three-Proof Rule (for every finding you report)

A polish audit produces *candidates*, not findings. Most false positives come from treating one of these as proof when it is only a hint: repetition, a similar-looking token, or a file sitting near another file.

Keep a candidate **only when all three proofs exist**:

| Proof | What it establishes | What it is NOT |
| :--- | :--- | :--- |
| **1. Contract** | A binding decision governs this property and scope — a rule in `DESIGN.md`, an explicit design decision, or a direct contradiction in user-facing content within the same task. | "Prefer", "generally", a similar name, an omission, or the absence of an exception. |
| **2. Runtime** | The cited owner, value, or behaviour actually reaches the affected surface through the traced path: rendering, imports, props, resolved config, CSS inheritance, or a generated artifact the page loads. | Two files sharing a name, two tokens that look alike, or being in the same folder. |
| **3. Correction** | One specific change the evidence requires. If it depends on an existing token/primitive/exemplar, name it exactly. | Alternatives, a range of options, or a fix that requires inventing product intent. |

### What source evidence can and cannot prove

| Source can prove | Source **cannot** prove |
| :--- | :--- |
| Token, typography, colour, spacing, layout, copy, component-variant, and responsive-presentation violations | Whether a behaviour works |
| Explicit design-contract breaches | Hierarchy, prominence, density, clarity, discoverability, usability, perceived coherence |

The right-hand column needs **rendered or user evidence** — a screenshot, a recording, or a real person. Claiming a hierarchy problem from source alone is guessing with confidence.

### Falsify before you report

Before adding a row, re-open every cited source and try to **disprove** your own candidate. Delete it when:

- the problem does not exactly match the cited implementation
- the rule does not govern that property and that surface
- counter-evidence shows the difference is valid or deliberate
- the evidence supports several possible corrections
- another finding describes the same root problem (merge, do not duplicate)

**Cap the list at three findings.** Order by confidence, user impact, reach, and cost to fix. A short list of proven defects beats a long list of suspicions — and an audit that reports "no supported findings" is a valid, useful result.

> Source: adapted from `ibelick/ui-skills` (MIT) — the three-proof gate from its read-only `improve-ui` audit.
