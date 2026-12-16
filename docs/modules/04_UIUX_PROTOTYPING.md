# Module 04: UI/UX Design & Prototyping

> **Templates to copy**: `templates/02-design/` (SITEMAP, COMPONENT_REQUIREMENTS, DESIGN_SPEC, STATE_COPY, SCREEN_PROMPT) · `templates/02-design/references/inspiration-template/NOTES_TEMPLATE.md` (→ `docs/design/inspiration/notes.md`) · Golden prototype bar: `templates/02-design/references/prototype-output/examples/`
> **Optional refs** (do NOT preload): `WEB_STYLE_MOVEMENTS_ATLAS.md` (70+ style movements -> `--style` audit), `FONT_PAIRING_GUIDE.md`, `LOGO_DESIGN_CRAFT_GUIDE.md`, `DESIGN_TO_CODE_FIDELITY_GUIDE.md`, `UI_MOTION_GUIDELINES.md` in `references/design/`.

> **Pushback applies here**: if the human asks for a design flourish that breaks the reference DNA, accessibility or the approved inventory, say so before building it — protocol in `references/process/ANTI_YES_MAN.md`.

This module translates `SCOPE_STATEMENT.md` (+ valid SOW, or M03 waived for Solo SaaS) into 7 authoritative design artifacts that serve as the UI source of truth: `docs/specs/SITEMAP.md`, `docs/specs/COMPONENT_REQUIREMENTS.md`, `docs/specs/LOGO_DESIGN_BRIEF.md`, `docs/design/inspiration/notes.md`, `./DESIGN.md` (live at project root), `docs/specs/STATE_COPY.md`, and `docs/specs/DESIGN_SPEC.md`.

In addition, it produces vector SVG assets in `docs/design/brand/`, an interactive reusable component showcase in `docs/design/components/index.html` (reviewed & ACC'd by the human first), and a 100% complete interactive prototype organized cleanly into role subfolders (`docs/design/screens/<role>/`) sharing global CSS and JS.

**Step 0.5 is the module's front door (all scales).** No logo, no component inventory, no `DESIGN.md` — nothing visual — may be produced until the **human** has placed at least one reference (multiple references encouraged) in `docs/design/inspiration/`. An agent-authored `notes.md` is analysis output, never the reference itself; a benchmark with no corresponding reference file is fabrication. If the folder holds no human-supplied file: **STOP AND ASK, END TURN** (`STOP 0.5` below).

**Scale calibration** (from `docs/pm/PROJECT_STATE.md` / `PROJECT_LITE.md`): **Small (M04-LITE)** — run the standalone LITE runbook [`variants/04_UIUX_LITE.md`](variants/04_UIUX_LITE.md) instead of this one. **Medium / Large / Enterprise (Phased Build)** — full artifacts ≥2000B, logo ≥200B, 5-state matrix on all screens (per wave on Phased Build). **Enterprise (Non-Delegable)** — redirect to Advisory Series (`A00–A04`, Phase `A02`).


## 1. Execution cycle (Stages 1–4)

```text
INPUT: SCOPE_STATEMENT.md + valid SOW (or M03 waived for Solo SaaS)

================================================================================
STAGE 1: INSPIRATION, BRAND IDENTITY & DESIGN TOKENS
================================================================================
0.5  INSPIRATION INTAKE & ROOT HARNESS -- first, blocking, every scale
     Human places >=1 reference in docs/design/inspiration/ (screenshots, brand board, clip, links.md).
     Live Root Harness: Ensure `./AGENTS.md` exists at project root (copied from templates/04-dev-execution/AGENTS_TEMPLATE.md
       during init-project; upgraded with locked stack rules in M06 STEP 2) so the coding agent automatically
       reads anti-slop rules, layout shell contracts, and showcase parity mandates on every turn.
     Static screenshots only -> the human must state the intended dynamic effects in this turn.
     STOP 0.5: no human-supplied file in that folder -> END TURN and ask. Do not create
       LOGO_DESIGN_BRIEF, assets/logo, SITEMAP, COMPONENT_REQUIREMENTS or DESIGN.md before it exists.
     Color Sampling: Run python3 scripts/design/extract_palette.py <ref_image> to sample exact canvas,
       card, primary accent, and text hex values into notes.md. Zero LLM guessing of hex codes.
     Font Matching (Royalty-Free): Run python3 scripts/design/match_fonts.py --image <ref_image> (and
       --like "<font>" or --style <style>) to lock SIL OFL / Apache 2.0 Google Fonts or Fontshare pairs.
     Extract grid zones, layout shell archetype (top-nav vs sidebar), and component anatomy.
     Provenance goes in DESIGN.md 0: OK observed or INFERRED; a CAPTCHA/paywall page is recorded as a
       limitation, never bypassed. Output: inspiration/notes.md + exactly one primary benchmark, locked
       layout shell archetype (top-nav vs sidebar), and 4-6 benchmark signature organisms (§3-4).
     UI is code, not pictures: only photography, 3D art and brand marks may live in asset files.
0A   LOGO_DESIGN_BRIEF.md (<=2KB) -- philosophy, mark symbolism & inspiration palette alignment + SVG
     set in docs/design/brand/: logo.svg, favicon.svg (or logo-icon.svg), logo-horizontal.svg, logo-dark.svg.
     Type as outlines, no raster <image>, no <foreignObject>, explicit viewBox. Verify with svg_audit.py.
0B   SITEMAP.md -- Makro/Meso/Mikro IA per role (SCR-PUB/USR/STF/MGR/ADM-NN):
     Makro: URL, F-xx, SHELL-*, RBAC matrix & redirects; Meso: desktop/mobile nav, OVL-* overlays &
     user journeys; Mikro: URL query state, element triggers, breadcrumbs & unique <title>.
0C   COMPONENT_REQUIREMENTS.md -- 3-tier inventory (primitives / composites / domain) at WCAG 2.2 AA:
     verbatim porting of 4-6 benchmark signature organisms from notes.md §4 into §3.3; custom `.select-popover`
     (no raw `<select>`); FormField inline error >=13px & >=4.5:1 with first-invalid focus (submit never disabled
     pristine); debounced SubmitButton; `inputmode="numeric"` for currency; <640px table-to-card reflow; z-50 modal /
     z-55 popover / z-60 non-dismissing error/offline toast; search+filter toolbar; EmptyState with CTA.
1    DESIGN.md at project root (./DESIGN.md) -- provenance log, layout shell tokens (--layout-shell: top-nav | sidebar),
     5-line Direction (no "clean/modern/premium", see AI_DEFAULTS_REFERENCE.md), type scale (16px mobile inputs,
     tabular-nums), semantic triad, 4px spacing, z-index, one icon set, and Accepted Waivers.
     STOP & END TURN (Checkpoint 1): Present benchmark selection, locked layout shell, and 4-6 signature organisms
     table to human; wait for confirmation.

================================================================================
STAGE 2: ASSET STAGING & MASTER COMPONENTS SHOWCASE
================================================================================
1A   MEDIA ASSET & ICON STAGING (Zero-Search Handoff to M06)
     - 100% Royalty-Free License Gate: fonts (SIL OFL/Apache/Fontshare ITF-FTL), media (Unsplash/Pexels/CC0/owned),
       1 cohesive SVG icon family (Lucide/Tabler/Heroicons), and audio (CC0/Mixkit/Web Audio) must permit commercial use
       (match_fonts.py --list-sources). Zero emoji or stick-figure placeholders.
     - Curated Domain Visuals: real photos or bespoke SVG plates in assets/media/ (aspect-ratio + object-fit). Blank
       boxes, text-only card walls, or monochrome initial avatars are FORBIDDEN.
1B   REUSABLE COMPONENT SHOWCASE (Component-by-Component Build & 100% ACC Mandate)
     Build docs/design/components/index.html (linked to shared styles.css + app.js) strictly COMPONENT-BY-COMPONENT
     matching CMP-01..NN: (1) §3.1 Primitives -> (2) §3.2 Composites -> (3) §3.3 Benchmark Organisms. Never bulk dump.
     Primitive Composition Lock: CMP-10..NN MUST compose CMP-01..09 classes verbatim (.btn .btn-*, .input, .textarea,
     .select-popover, .badge); zero ad-hoc button/input overrides (add & ACC new variants in CMP-01..09 first).
     Re-inspect inspiration/ per component; render inline field Error, confirm modal + undo toast, mobile-safe
     modals (max-height: 90dvh; overflow-y: auto). STOP & END TURN per tier/batch for ACC before screens.
1C   STATE COPY & INITIAL DESIGN SPEC (Lock Copy & Anatomy BEFORE Screen Assembly)
     Author docs/specs/STATE_COPY.md (first-use / user-cleared / no-results empty states, layered error+retry, success,
     confirm/undo policy) and draft Screen Section Anatomy + 5-state matrix in DESIGN_SPEC.md (mobile
     scroll-padding-bottom >=96px) BEFORE building HTML screens.

================================================================================
STAGE 3: HIGH-FIDELITY SCREEN ASSEMBLY & WIREFLOW SCENARIOS
================================================================================
2    HIGH-FIDELITY PROTOTYPE SCREENS (Max 1–2 Screens/Turn; Never Bulk Dump)
     - Scope: Solo SaaS/Small/Internal = 2–4 Key/Signature Screens (CRUD routes built in M06 from Showcase);
       Client (Medium/Large) = all unique/primary SITEMAP screens so Design Freeze prevents late UAT rework.
     - Lock style (WEB_STYLE_MOVEMENTS_ATLAS.md), tokens (design-picker.js), and layout (UI_LAYOUT_RECIPES.md) first.
     - Build 1–2 screens in docs/design/screens/<role>/ (no runtime role switcher), linked to shared/css/styles.css
       and shared/js/app.js, reusing CMP-01..NN classes verbatim -> run uiux_audit.py -> STOP & END TURN for ACC.
     - High-fidelity & Visual DNA: zero gray wireframes, placeholder slop (Lorem ipsum, John/Jane Doe, example.com),
       alert/confirm/prompt, SCR-/REQ-/M06-/FSD- leaks, or dead href="#". Use CSS Grid timelines, 60-30-10 tinted
       palette, imported webfonts, real media + circular portrait avatars, <=1 primary action/card, structured SVG/CSS
       charts, and locale-consistent numbers (tabular-nums).
     - Interactive & A11y basics: [data-state-trigger] 5-state toggles, working app.js micro-flows (pristine submit ->
       inline error + focus; delete -> confirm modal/undo toast; [data-theme] toggle if dual-theme), <768px mobile
       nav with zero horizontal overflow at 375px, <html lang>, charset, unique <title>, resolving rel="icon",
       img alt, label[for], and no unguarded min-width:0.
2.5  WIREFLOW INTERACTION RUNBOOKS -- docs/specs/wireflows/SCENARIOS_WFxx.md per wireflow screen (behavioral test
     runbooks, NOT drawings): baseline fixture, happy path, sad path (inline validation), domain exceptions
     (offline/timeout/zero results), and RBAC errors. Sunny-day-only wireflows are PROHIBITED.

================================================================================
STAGE 4: STATE COVERAGE, AUDIT & DESIGN FREEZE
================================================================================
3    DESIGN_SPEC.md & STATE_COPY.md Reconciliation: sync sad-path states, edge cases, and copy back before freeze.
4    Run uiux_audit.py on docs/design/components/ and docs/design/screens/ --fix (Windows: uiux-audit.ps1 -Fix).
5    Walkthrough + Browser Interactive QA + Design Freeze: inspect at 1440px & 375px (loaded webfonts, Tab/Shift+Tab/
     Enter/Space/Esc, light & dark themes if defined); score 5 Visual Review dimensions 0-2 in DESIGN_SPEC.md; human
     signs. Conversion flows (landing/signup/paywall) also review offer clarity, friction, trust, hesitation.

OUTPUT: 7 artifacts + staged assets + component showcase + high-fidelity screens + wireflow runbooks -> M05
```

**Full-detail cycle** (the same steps with every original clause) lives in
[`deep-dives/04_UIUX_PROTOTYPING.md`](deep-dives/04_UIUX_PROTOTYPING.md) — open it only when a step
above is ambiguous.

### M04-LITE Pragmatic Rules (Scale: Small)
1. Placeholder initials SVG allowed at `docs/design/brand/logo.svg` (or `assets/logo/logo.svg`, monogram 1–2 letters, brand accent, ≥50 bytes).
2. 1 real web/dashboard benchmark is enough (Linear, Vercel, TailwindUI, Stripe) with reason + colors in `notes.md`.
3. Full 5-state matrix only for 1–3 main data screens; secondary screens need default state only (`components/index.html` & `wireflows/` optional/recommended).
4. All 7 spec/design artifacts still required, proportional and concise (1–2 pages per document).

**Step 0C & 0.5 gates**: Step 0C requires 100% nomenclature parity, Anti-Disabled Pristine, keyboard-verified focus, and `<640px` table-to-card reflow. Step 0.5 requires `docs/design/inspiration/` to hold ≥1 human-supplied file cited by `notes.md` (`validate-gate.sh M04` and `M06` enforce this).

## 2. Outputs
7 artifacts (`LOGO_DESIGN_BRIEF.md`, `SITEMAP.md`, `COMPONENT_REQUIREMENTS.md`, `inspiration/notes.md`, `./DESIGN.md`, `docs/specs/DESIGN_SPEC.md` [never root], `STATE_COPY.md`), vector SVGs in `docs/design/brand/`, `assets/media/`, interactive `docs/design/components/index.html`, `docs/specs/wireflows/SCENARIOS_WFxx.md`, and `docs/design/screens/<role>/` sharing `shared/css/styles.css` + `shared/js/app.js`.
Viewport Precedence: apply [`patterns/ui/RESPONSIVE_DESIGN_PRIORITY_PATTERN.md`](../../patterns/ui/RESPONSIVE_DESIGN_PRIORITY_PATTERN.md) (Mobile-First default; Desktop-First only for dense ERP/canvas tools with mobile card reflow).

## 3. Gate Exit Criteria [GATE] — BLOCKING

**Pre-conditions (Step 0.5, every scale)**
- [ ] `docs/design/inspiration/` holds ≥1 **human-supplied** file (not `notes.md`/`README.md`/`NOTES_TEMPLATE.md`/dotfile), and `notes.md` cites a filename that exists there (≥200B, with the selected benchmark, logo hex extraction and palette decisions).
- [ ] `docs/design/brand/` (or `assets/logo/`) holds production vector SVGs (`logo.svg`, `favicon.svg` or `logo-icon.svg`, `logo-horizontal.svg`, `logo-dark.svg`) ≥50B Small-LITE / ≥200B Medium+, referenced by `DESIGN.md`.
- [ ] `scripts/design/svg_audit.py <primary logo>` reports **zero FAIL** (`<text>`, raster `<image>`, `<foreignObject>`, missing `viewBox`). WARN/INFO are advisory: fix or state why deliberate. A `.svg` that does not parse is a rejected placeholder.

**Mandatory files**
- [ ] `docs/specs/COMPONENT_REQUIREMENTS.md` ≥1000B (3-tier inventory + WCAG).
- [ ] `docs/specs/LOGO_DESIGN_BRIEF.md` ≥500B and ≤2KB.
- [ ] `docs/specs/SITEMAP.md` ≥1000B Small / ≥2000B Medium+ (Makro/Meso/Mikro IA, Navigation & RBAC).
- [ ] `./DESIGN.md` at project root ≥1000B (type scale, semantic triad, z-index, spacing).
- [ ] `docs/specs/DESIGN_SPEC.md` ≥1000B Small / ≥2000B Medium+ (per-screen anatomy, 5-state + motion + destructive confirm) + `docs/specs/STATE_COPY.md` (first-use / user-cleared / no-results empty states & layered error copy).
- [ ] All staged fonts, photos/video, SVG icons (1 cohesive family), and audio are 100% royalty-free (`match_fonts.py --list-sources`).
- [ ] Component showcase `docs/design/components/index.html` created **and** ACC'd before screen assembly (including inline Error state, confirm/undo toast, and mobile-safe `max-height: 90dvh` modals).
- [ ] `docs/specs/wireflows/` covers happy path, validation and domain-exception runbooks per wireflow screen.
- [ ] `docs/design/screens/<role>/` covers **2–4 Key/Signature Screens** on Solo SaaS/Small/Internal (CRUD routes built in M06 from Component Showcase) OR **all unique/primary SITEMAP routes** on Client (Medium/Large), per role, no runtime switcher; `<head>` complete (`charset`, unique `<title>`, resolving `rel="icon"`), working `[data-state-trigger]` 5-state toggles, interactive micro-flows (validation/confirm/undo), and `<768px` nav with zero horizontal overflow at `375px`.

**Computed, not self-approved**
- [ ] WCAG contrast on DESIGN.md tokens, light and dark: primary text ≥7.0:1; secondary, placeholder and status ≥4.5:1; input borders ≥3:1.
- [ ] Non-colour state indicators; 16px mobile inputs; ≥44px touch targets; defined z-index layers; reduced-motion support; visible keyboard focus; no `will-change` outside active animation.
- [ ] `focus-visible:ring-2` on every interactive element (zero unstyled `outline: none`); data tables reflow to stacked cards under 640px.
- [ ] Every mutating form button declares a pending state (`disabled={isSubmitting}` + spinner + text transition) with UI debounce.
- [ ] Components & screens link `docs/design/shared/css/styles.css` and `shared/js/app.js`; zero inline `<style>`, zero ad-hoc control overrides, and `CMP-10..NN` reuse `CMP-01..09` classes/variants verbatim.
- [ ] Zero placeholder slop (`Lorem ipsum`, `John Doe`, `Jane Doe`, `example.com`, dead `href="#"`) in screens/wireflows; 100% domain-realistic data.
- [ ] Component showcase (`docs/design/components/index.html`) is 100% interactive via shared `app.js` (dialogs, popovers, tabs, toasts; zero inert elements).

**Design Freeze (blocking, recorded in `DESIGN_SPEC.md`)**
- [ ] Browser Interactive QA passed at `1440px` desktop & `375px` mobile (loaded webfonts, `Tab`/`Shift+Tab`/`Enter`/`Space`/`Esc` keyboard navigation, and light/dark parity if dual-theme tokens exist).
- [ ] Approver name (Client PIC, or the human user on solo work) + date `YYYY-MM-DD` + "Approved via [channel]". The AI agent is never a valid approver.

Optional (client projects): ≥2 usability iterations × 5+ users, SUS ≥70; prototype URL or Figma link.

## 4. Gate Invocation & Continue Rules

**MANDATORY**: execute the validator, paste its EXACT terminal output (no hardcoded checklists). If it exits `❌ Gate validation FAILED`, fix artifacts and re-run — do NOT declare completion.
```
./scripts/gates/validate-gate.sh M04
```
(Windows: `./scripts/gates/validate-gate.ps1 M04`)

Only after the human has recorded **Design Freeze sign-off** in `docs/specs/DESIGN_SPEC.md` (Approver name + date + channel; never agent-signed) AND `validate-gate.sh M04` exits `0` (`✅ Gate validation PASSED`), present the handoff summary. Before sign-off is recorded, **STOP AND END TURN** so the human can review the prototype and sign Design Freeze. Once Design Freeze is signed and M04 passes: Small/Solo SaaS may proceed to M05; Client projects wait for explicit approval ("Design approved" / "Proceed to Module 05"). If the user requests changes: regenerate affected files and re-run the gate. On approval, carry `DESIGN.md` + `DESIGN_SPEC.md` forward as references for Module 05 (Architecture & FSD).
