# UI Generation Prompt: [SCREEN_ID] — [SCREEN_TITLE]

> **Purpose**: Standalone generation prompt to copy-paste into AI prototyping tools (v0.dev, Google Stitch, Bolt.new, Claude Artifacts) or feed to an autonomous frontend agent.
> **Source Documents**: `docs/specs/DESIGN_SPEC.md` and `docs/harness-root/DESIGN.md`
> **Artifact Storage**: Save exported code/components into `docs/design/screens/[screen-id-lowercase]/`

---

## 1. Screen Identity & Business Context
- **Screen ID**: [SCREEN_ID] (e.g., SCR-01, SCR-04)
- **Screen Title**: [SCREEN_TITLE] (e.g., Public Landing Page, Operational Workspace, Deal Detail)
- **URL Route**: `[URL_ROUTE]` (e.g., `/`, `/dashboard`, `/pos`, `/deals/:id`)
- **Feature Code**: `[FEATURE_ID]` (mapped to `SCOPE_STATEMENT.md` F-xx)
- **Access Roles**: [Allowed Roles, e.g., Public, All Authenticated, Manager Only]
- **User Story & Purpose**: [As a role, I want to action, so that outcome]

---

## 2. Design System Tokens & Anti-Slop Guardrails
*(Strictly adhere to semantic tokens from `DESIGN.md`; zero arbitrary unmapped colors)*

- **Typography** *(sourced from `DESIGN.md` — never default blindly to `Inter`)*:
  - Primary Display & UI Font: `[PRIMARY_TYPEFACE from DESIGN.md]` (enforce `font-variant-numeric: tabular-nums` for currency, dates, and metrics).
  - Monospace Font: `[MONO_TYPEFACE from DESIGN.md]` for invoice codes, hashes, and SKU identifiers.
- **Color Palette & Semantic Triad** *(replace with calibrated hex tokens from `DESIGN.md`, NOT default `#FFFFFF`/`#09090B`/`#E4E4E7` zinc boilerplate)*:
  - Background Canvas: `bg-[CANVAS_HEX]` / Surface Card: `bg-[SURFACE_HEX] border border-[BORDER_HEX]`
  - Primary Brand Accent: `[ACCENT_HEX]` (verified ≥ 4.5:1 text contrast on canvas/button)
  - Interactive Form Borders: `[INPUT_BORDER_HEX]` (strict ≥ 3.0:1 non-text contrast against card background)
  - Text Hierarchy: `[INK_PRIMARY_HEX]` (≥ 7:1) / `[INK_MUTED_HEX]` (≥ 4.5:1)
  - Status Indicators: Use semantic triads (`--success`, `--warning`, `--destructive`, `--info`) with text/icon labels, never color dots alone.
  - Transaction Convention: Normal business expenses/deductions use neutral badges with arithmetic signs (`-Rp` or `-$`), NEVER destructive red styling.
- **Form Ergonomics & Anti-Zoom**:
  - All form inputs (`<input>`, `<select>`, `<textarea>`) MUST specify `text-base` (`16px`) universally across all viewports to prevent iOS Safari auto-zoom.
  - Submit Buttons: Anti-disabled pristine state (button remains enabled in pristine state; clicking triggers validation with auto-focus to first invalid field).
- **Touch Targets**:
  - All interactive tap targets (buttons, steppers, icon triggers) MUST meet minimum ≥ 44px × 44px (`h-11 min-w-11`).
- **Visual Anti-Slop Directives**:
  - NEVER use emoticons or raw OS emojis in the UI; ALWAYS use cohesive SVG icons (e.g. Lucide / Heroicons).
  - FOR MEDIA CARDS: 100% of product, room, or banner cards MUST contain real image fills / photo layers. Empty solid-color rectangles or pastel placeholder boxes are STRICTLY FORBIDDEN.
  - FOR USER AVATARS: Always use circular frames with photo image fills or curated photo assets. NEVER use flat monochrome 2-letter initials circles (`DP`, `SR`, `AF`).
  - NO purple/neon gradients, NO glassmorphism backdrop blur, NO drop shadows > shadow-md.
  - NO cliché pill badges (`[✨ AI Powered]`, `[🚀 Next Gen]`) or fake testimonials ("Jane Doe, VP at TechCorp").
  - ZERO "Lorem ipsum", "John Doe", "Jane Doe", "Product 1/2", or `example.com` placeholder slop: generate authentic, domain-realistic localized copy and entities.
  - ZERO dead links (`href="#"`) or inert buttons: every interactive button, menu item, and trigger MUST be wired to an authentic modal, popover, or state transition.
- **Reusable Prototype Architecture**:
  - Link every component/screen to shared `docs/design/shared/css/styles.css` (`../../shared/css/styles.css` from `screens/<role>/`) and `docs/design/shared/js/app.js`.
  - Place each role in its dedicated folder (`docs/design/screens/public/`, `user/`, `staff/`, `admin/`) — zero `#role-switcher` DOM hacks, zero inline `<style>` or `style="..."` visual overrides, zero `transition-all`, zero nested cards.
  - Match the craft bar demonstrated in `templates/02-design/references/prototype-output/examples/`.

---

## 3. Layout Structure & Responsive Breakpoints

### 3.1 Adaptive Layout Structure
- **Desktop & Tablet (≥ 768px)**:
  - [Describe desktop layout: e.g. Fixed sidebar 240–260px, sticky topbar 64px, dual-panel split canvas, or centered grid max-w-7xl]
- **Mobile Viewports (< 768px)**:
  - Sticky top header (56px) + bottom navigation bar (64px).
  - Data tables MUST reflow into stacked cards with key-value pairs (prevent unstyled horizontal scrollbars).

---

## 4. Mandatory 5-State Matrix Implementation
*(Every data-driven screen must implement and handle all 5 states)*

1. **Idle / Default**: Full rendered interface populated with realistic domain data (locale-appropriate entities, zero "Product A" placeholders).
2. **Loading Skeleton**: Structural skeleton blocks (`animate-pulse bg-zinc-200 dark:bg-zinc-800`) matching exact card/table row geometry.
3. **Empty State**: Centered illustration / icon, descriptive empty explanation, and primary action button (CTA).
4. **Inline Field Errors**: Descriptive ≥ 13px red error messages (`text-destructive`) programmatically linked via `aria-describedby`.
5. **Success Feedback**: Immediate visual confirmation toast or status badge transition.
