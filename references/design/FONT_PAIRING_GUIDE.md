# Curated Webfont Pairing & Typography Selection Guide

> **Module**: M04 (UI/UX Design & Prototyping) — consulted during Step 0.5 (`notes.md`) and Step 1 (`DESIGN.md §3`).
> **Purpose**: Eliminate generic `Inter`/`Segoe UI` fallbacks and mismatched font weights by mapping each **Style Family** (`WEB_STYLE_MOVEMENTS_ATLAS.md`) and product domain to verified, webfont-ready pairings.

---

## 1. Font Selection Protocol (Step 0.5 → `DESIGN.md §3`)

1. **Inspect before inventing**: If the human reference has a public URL or CSS bundle, inspect computed `font-family`, `@font-face`, or `<link>` declarations and record them as `Direct` (`✅`) in `DESIGN.md §0`.
2. **Match the Style Family (`🔶 INFERENCE` when screenshot-only)**: Pick **one** pairing from §2 matching the locked Style Movement, never a generic SaaS default (`AI_DEFAULTS_REFERENCE.md`).
3. **Never write phantom weights**: Only use CSS `font-weight` values that actually exist in the loaded webfont file (for example, Satoshi on Fontshare ships `300, 400, 500, 700, 900` — **no `600`**).
4. **Enforce the 4 non-negotiables**:
   * **Explicit webfont import**: Always load via `<link>`, `@import`, or self-hosted `@font-face` (`uiux_audit.py` flags bare `Inter`/`Segoe UI`/`Arial` via `system-font-default`).
   * **Scale contrast**: Hero display `≥ 3×` body size (`clamp(...)`), body `15–16px`, reading measure `45ch–64ch`.
   * **Tabular figures (`tnum`)**: Apply `font-variant-numeric: tabular-nums` on all prices, timers, counters, and tables.
   * **Anti-zoom inputs**: Keep `<input>`, `<select>`, and `<textarea>` at `≥ 16px` across all viewports.

---

## 2. Curated Pairings by Style Family

### Family A — Editorial, Grid & Historical Modernism (`--style swiss-editorial`)

| Movement / Domain | Display Face (Weights) | Body / UI Face (Weights) | Mono / Index Face | Exemplar / Notes |
| :--- | :--- | :--- | :--- | :--- |
| **Pure Swiss Grid / Exhibition** | `Syne` (`700, 800`) | `IBM Plex Sans` (`400, 500, 600, 700`) | `IBM Plex Mono` (`400, 500, 700`) | Used in `examples/styles/swiss-editorial.html`; wide geometric display + crisp neutral sans. |
| **Editorial Broadsheet / Publishing** | `Newsreader` (`400, 500, italic`) | `Plus Jakarta Sans` (`400, 500, 600, 700`) | `IBM Plex Mono` (`400, 500`) | High-legibility longform; pair only when serif authority is needed. |
| **Botanical / Apothecary / Heritage** | `Cormorant Garamond` (`400, 500, 600, italic`) | `Bricolage Grotesque` or `Work Sans` (`400, 500, 600`) | `Courier Prime` (`400, 700`) | Transitional serif warmth for craft, print, or heritage goods. |

### Family B — Brutalist & Expressive Typography (`--style brutalist-expressive`)

| Movement / Domain | Display Face (Weights) | Body / UI Face (Weights) | Mono / Stamp Face | Exemplar / Notes |
| :--- | :--- | :--- | :--- | :--- |
| **Neo-Brutalism / Zine / Risograph** | `Archivo Black` (`400`) | `DM Sans` (`400, 500, 700`) | `Space Mono` (`400, 700`) | Used in `examples/styles/neo-brutalism.html`; heavy block display + quirky stamp mono. |
| **Kinetic Typography / Poster** | `Syne` (`800`) or `Anton` (`400`) | `Space Grotesk` (`400, 500, 700`) | `Space Mono` (`400, 700`) | Tight leading (`0.90–0.98`) for oversized viewport headlines. |

### Family C — Translucent, Atmospheric & Dark Luxury (`--style atmospheric-dark`)

| Movement / Domain | Display Face (Weights) | Body / UI Face (Weights) | Mono / Telemetry Face | Exemplar / Notes |
| :--- | :--- | :--- | :--- | :--- |
| **Dark Luxury / Chiaroscuro / Horology** | `Cormorant Garamond` (`400, 500, 600, italic`) | `Manrope` (`400, 500, 600`) | *(omit or `IBM Plex Mono` sparingly)* | Used in `examples/styles/dark-luxury-chiaroscuro.html`; quiet sculpted serif + restrained sans. |
| **Glassmorphism / Spatial Media** | `Outfit` (`400, 500, 600, 700`) | `Outfit` (`400, 500`) + `Newsreader` (`italic` kickers) | `JetBrains Mono` (`400, 500, 700`) | Used in `examples/styles/glass-aurora.html`; clean open counters stay legible over blur. |

### Family D — Tactile, Physical Craft & CAD (`--style tactile-craft`)

| Movement / Domain | Display Face (Weights) | Body / UI Face (Weights) | Mono / Instrument Face | Exemplar / Notes |
| :--- | :--- | :--- | :--- | :--- |
| **Tactile Industrial / Audio / Hardware** | `Chakra Petch` (`600, 700`) | `Barlow` (`400, 500, 600, 700`) | `Azeret Mono` (`400, 500, 700`) | Used in `examples/styles/tactile-industrial-hud.html`; chamfered tech headers + crisp lab mono. |
| **CAD Blueprint / Engineering Docs** | `Space Grotesk` (`500, 700`) | `IBM Plex Sans` (`400, 500, 600`) | `IBM Plex Mono` (`400, 500, 700`) | Clear `0`/`O` and `1`/`l` distinction for schematics and dimensions. |

### Family E — Retro, Subculture & Speculative UI (`--style retro-speculative`)

| Movement / Domain | Display Face (Weights) | Body / UI Face (Weights) | Mono / Telemetry Face | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **HUD / FUI / Cyber-Minimalism** | `Chakra Petch` (`600, 700`) or `Orbitron` (`600, 700`) | `Barlow` (`400, 500`) | `Share Tech Mono` (`400`) | Wide-tracked telemetry labels; pair `Share Tech Mono` with high-legibility sans for forms. |
| **Pixel / 8-Bit / Retro Utility** | `Silkscreen` (`400, 700`) or `Press Start 2P` (`400`) | `IBM Plex Mono` (`400, 500`) or `VT323` (`400`) | `Silkscreen` (`400`) | Keep body/form controls readable (`≥ 16px` inputs). |

### Family F — Minimal, Clean & Structured Systems (`--style minimal-organic`)

| Movement / Domain | Display Face (Weights) | Body / UI Face (Weights) | Mono / Spec Face | Exemplar / Notes |
| :--- | :--- | :--- | :--- | :--- |
| **Industrial Bento / Precision Product** | `Satoshi` (`400, 500, 700` — Fontshare) | `Satoshi` (`400, 500, 700`) | `IBM Plex Mono` (`400, 500, 600`) | Used in `examples/styles/minimal-bento.html`; avoid CSS `600` on Satoshi. |
| **Single-CDN Minimal / SaaS Workbench** | `Instrument Sans` (`400, 500, 600, 700`) | `Instrument Sans` (`400, 500, 600, 700`) | `JetBrains Mono` (`400, 500, 700`) | Best single-CDN Google Fonts alternative to Satoshi. |
| **Warm Operational SaaS / Ledger** | `Georgia` or `Fraunces` (justified in brief) | `Plus Jakarta Sans` (`400, 500, 600, 700`) | `JetBrains Mono` (`400, 500, 600, 700`) | Used in `examples/shared/css/styles.css` (SewaKarsa); solid Indonesian diacritic & currency clarity. |

---

## 3. CDN Snippets & Self-Hosting Rule

* **Google Fonts (single-CDN fast path)**:
  ```html
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Instrument+Sans:wght@400;500;600;700&family=IBM+Plex+Mono:wght@400;500;600&display=swap" rel="stylesheet">
  ```
* **Fontshare (`Satoshi`) + Google Fonts**:
  ```html
  <link rel="preconnect" href="https://api.fontshare.com">
  <link href="https://api.fontshare.com/v2/css?f[]=satoshi@400,500,700&display=swap" rel="stylesheet">
  ```
* **Offline / Strict-CSP Production Apps**: Self-host `.woff2` subsets under `public/fonts/` with `@font-face` (`font-display: swap`) as specified in `references/technical/ASSET_MANAGEMENT_GUIDE.md`.

---

## 4. Pre-Freeze Typography Checklist (M04 Step 4–5)

- [ ] Every CSS `font-family` resolves to a loaded `<link>`, `@import`, or `@font-face` (zero `system-font-default` findings in `uiux_audit.py`).
- [ ] Every `font-weight` in CSS matches an actually loaded weight in the font declaration.
- [ ] Monospace font is not cloned blindly across unrelated style directions.
- [ ] `tabular-nums` is active on tables, prices, counters, and live readouts.
- [ ] Micro-labels stay `≥ 12px` (`0.75rem`) and all form inputs stay `≥ 16px` (`1rem`).

---

## 5. Screenshot-to-Font CLI Workflow (`match_fonts.py`)

When the human drops a screenshot in `docs/design/inspiration/` (without public CSS):
1. Run `python3 scripts/design/match_fonts.py --image docs/design/inspiration/<file.png>` to infer the screenshot's visual mood and get a style-matched royalty-free pairing.
2. If you identify or suspect a commercial font name from the screenshot (e.g., `Neue Haas Grotesk`, `Gotham`, `SF Pro`, `Aeonik`, `Canela`), map it immediately to **100% royalty-free (`SIL OFL 1.1` / `Apache 2.0` / `ITF-FTL`)** equivalents:
   ```bash
   python3 scripts/design/match_fonts.py --like "Neue Haas Grotesk"
   python3 scripts/design/match_fonts.py --traits "condensed technical mono"
   python3 scripts/design/match_fonts.py --list-sources
   ```

---

## 6. 100% Royalty-Free Asset Policy (Fonts, Images, Icons, Music/Audio)

Every external or generated asset bundled into `docs/design/` or production MUST be **royalty-free & commercial-safe** (record source + license in `DESIGN.md §0`):

| Asset Category | Approved Royalty-Free Sources & Licenses | Strictly Forbidden |
| :--- | :--- | :--- |
| **Fonts** | Google Fonts (`SIL OFL 1.1` / `Apache 2.0`), Fontshare (`ITF Free Font License`), Bunny Fonts, Fontsource (`npm` OFL WOFF2) | Pirated/unlicensed commercial OTF/TTF (`Helvetica Neue`, `Gotham`, `Circular`, `SF Pro`, `Aeonik`, `Soehne` without a paid license) |
| **Images & Video** | Unsplash (`Unsplash License`), Pexels (`Pexels License`), Pixabay (`Pixabay Content License`), Wikimedia Commons (`CC0` / Public Domain only), or custom/project-owned assets | Watermarked stock (Getty, Shutterstock, iStock), unverified Pinterest/Google Image grabs |
| **Icons** | Lucide (`ISC`), Tabler (`MIT`), Heroicons (`MIT`), Phosphor (`MIT`), Remix Icon (`Apache 2.0`), or bespoke project SVGs | Unlicensed paid icon packs or mixed third-party icon rips |
| **Music & Audio / SFX** | Freesound (`CC0` filter only), Kenney Audio (`CC0`), OpenGameArt (`CC0` filter only), Mixkit Free Audio, or procedural Web Audio synthesis | Copyrighted tracks, uncredited `CC-BY` / `NC` (non-commercial) audio files |

