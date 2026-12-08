# Web Design Style Movements Atlas (Non-Slop Reference)

> **Module**: M04 Step 0.5–1 (UI/UX Design & Prototyping) — loaded ONLY when locking the project's aesthetic movement from `docs/design/inspiration/`.
> **Core Principle**: AI slop happens when every product collapses into **one generic SaaS look** (white rounded cards + hairline zinc borders + safe Inter copy) OR fakes a style with surface clichés. Authentic design locks **one primary style movement** (plus at most one subtle accent movement) and implements its **true structural physics** (grid, corner radius, borders, shadows, typography, motion, and material texture) without sacrificing accessibility or truthfulness.

---

## 1. Universal Floor & 6 Anti-Slop Pillars (Applies to EVERY Style Movement)

Regardless of whether the style is Neo-Brutalism, Pixel Art, Chiaroscuro, or Swiss Grid, **never waive**:
1. **Keyboard & Semantics**: Interactive controls use `<button>` / `<a href>` (zero `clickable-div`), visible `:focus-visible` indicator fitting the style's ink/accent, real `<label>`/`aria-label`, `alt` on images, and zero pinch-zoom lock (`zoom-disabled`).
2. **Contrast & Legibility**: Primary copy and actions meet WCAG AA (≥4.5:1 normal text, ≥3:1 large text/borders) even over glass blur, chiaroscuro spotlights, or vaporwave gradients.
3. **Motion Safety**: Every animation honors `@media (prefers-reduced-motion: reduce)` and animates compositor properties (`transform`, `opacity`) — except intentional stepped 8-bit/stop-motion `steps(...)` where reduced-motion disables movement cleanly.
4. **Honesty & Domain Copy**: Zero fabricated stats (`invented-stat`), zero placeholder slop (`Lorem ipsum`), zero leaked internal IDs (`SCR-xx`), and **zero meta-UI copy** explaining your own CSS (never write *"frosted glass without purple gradients"* or *"no SaaS cards here"* in user-facing UI!).

### 1.1 The 5 Craft Pillars That Separate Real Design from AI Slop

| Pillar | What AI Slop Looks Like | Mandatory Real Craft Standard |
| :--- | :--- | :--- |
| **1. Color** | Uncalibrated Tailwind `zinc`/`slate`/`#FFFFFF` wash, `#000` blackouts, or **rainbow card walls** (4+ competing saturated card colors like yellow+blue+mint+pink on one screen) | **60-30-10 pigment ratio**: 60% temperature-tinted ground (warm paper, deep espresso, abyssal teal), 30% structural contrast plane, **10% single decisive accent**. Neutrals must share the palette undertone. |
| **2. Typography** | Silent fallback to `Inter`, `Segoe UI`, `Arial`, or cloning `Plus Jakarta Sans + Georgia` across unrelated styles without loading real webfonts | Load **real style-matched webfonts** (`<link>` / `@import` / `@font-face`). Pair intentional display vs body/mono voices (e.g. `Syne + IBM Plex`, `Cormorant Garamond + Manrope`, `Chakra Petch + IBM Plex Mono`, `Outfit + Newsreader`), ≥3× hero-to-body scale, `45–64ch` reading measure, and `tabular-nums`. |
| **3. Layout** | Cloning the exact same skeleton on every page: `[Navbar] -> [2-col Hero: text left + card right] -> [3 equal cards below]` | Lock a **domain-authentic spatial architecture**: Broadsheet 12-col table grid, Asymmetric Zine/Poster collage, Full-viewport Hardware Workbench, Centered Editorial Monograph + Plate, Spatial Media-Stage + Floating Dock, or Asymmetric Bento (1 dominant anchor). |
| **4. Background** | Dead flat single-hex background OR generic 3-blob pastel `radial-gradient` aurora on an empty page | Build **material depth**: paper/film `feTurbulence` grain overlay, dual-scale CAD coordinate grid + registration marks, directional chiaroscuro light falloff + vignette, Ben-Day halftone screen, or **real visual subject/illustration** behind `backdrop-filter: blur()`. |
| **5. Assets, Images & Icons** | Text-only boxes on visual products, stick-figure `<svg><circle><path>` placeholder avatars, bare `<span>` CSS shapes pretending to be art, or forcing Lucide `1.75px` icons into brutalist/pixel/luxury UIs | Ship **real domain photography or bespoke multi-layered SVG artwork/schematics** in proper `aspect-ratio` + `object-fit` frames. Match **1 cohesive SVG icon style** to the movement (`1px` sharp hairline for Swiss/Luxury, `2.5px` chunky ink for Neo-Brutalist, hardware LEDs/dials for Tactile). |

---

## 2. The 6 Style Families & Exact CSS Grammar

Each family maps directly to `--style <profile>` in `scripts/design/uiux_audit.py` (or `"style"` inside `.uiux-audit.json`) so style-authentic techniques are **never falsely flagged as slop**.

### Family A — Editorial, Grid & Historical Modernism (`--style swiss-editorial`)
Covers: **Editorial & Swiss Style**, **International Typographic Style (Pure Swiss Grid)**, **Bauhaus**, **Flat Bauhaus Geometric**, **Constructivism**, **Art Deco**, **Mid-Century Modern**, **Art Nouveau**, **Woodcut / Engraving Style**, **Botanical / Apothecary Vintage**.

| Style | Surface, Border & Corner Physics | Typography & Layout Grammar | Authentic Craft vs Fake AI Slop |
| :--- | :--- | :--- | :--- |
| **Swiss Grid / ITS** | Crisp `#F4F3EE` or `#FFFFFF` paper; `0px` corners; strict `1px`/`2px` black hairline rules dividing columns | Grotesk display (`Helvetica Neue` / `Plus Jakarta` / tight tracking) + exposed grid numbers (`01`, `02`), asymmetric multi-column whitespace | **Real**: visible rule lines build hierarchy without card boxes. **Fake**: rounded SaaS cards pretending to be Swiss via red badges. |
| **Bauhaus / Constructivism** | Warm paper ground + primary red/cobalt/ochre (`#D62828`, `#003049`, `#F77F00`), stark circles/arcs/triangles as structural dividers | Bold geometric display, diagonal/stacked blocks (Constructivism), `0px` rectangular containers + `9999px` pure circles | **Real**: shapes carry layout tension & navigation. **Fake**: random floating CSS circles behind boring form inputs. |
| **Art Deco** | Deep obsidian/emerald (`#0B1310`) + brushed brass rules (`#C8A45D`), stepped/chamfered `clip-path` corners (`polygon(...)`) | Symmetrical centered display headers, tall geometric hairline proportions, double-line frames | **Real**: architectural stepped borders & metallic hairlines. **Fake**: stock gold gradient background + Inter. |
| **Mid-Century Modern** | Warm cream, mustard, olive, burnt sienna; organic kidney curves mixed with clean wooden-furniture proportions | Warm humanist/geometric sans + crisp asymmetric 2-pane split layouts | **Real**: warm muted pigment balance + clean photography/vector cutaways. |
| **Art Nouveau / Botanical Vintage / Woodcut** | Parchment `#F5EFE2`, sepia/forest ink `#232B23`, fine engraved border frames (`double` / SVG filigree corners) | High-contrast transitional serif (`Georgia` / `Playfair` / `Cormorant`), dense engraved crosshatching (`repeating-linear-gradient`) & apothecary label tables | **Real**: genuine hairline label borders, botanical plates, quiet serif index. **Fake**: modern UI drop shadows on beige cards. |

---

### Family B — Brutalist, Experimental & Expressive Typography (`--style brutalist-expressive`)
Covers: **Neo-Brutalism**, **Anti-Design**, **Kinetic Typography**, **Kinetic Brutalist Typography**, **Acid Graphics**, **Zine / Punk Collage**, **Scrapbook / Collage**, **Dadaism Collage**, **Pop Art / Comic Book**, **Cubism Web Design**, **Op Art (Optical Illusion)**, **Memphis Design**, **Maximalism**.

| Style | Surface, Border & Corner Physics | Typography & Layout Grammar | Authentic Craft vs Fake AI Slop |
| :--- | :--- | :--- | :--- |
| **Neo-Brutalism** | High-contrast solid paper (`#FFFDF5` or `#F4F4F0`), `0px` radius (or stark pill stamps), `2px–3px solid #111`, **hard offset shadow** `4px 4px 0 #111` | Heavy grotesk + monospace specs/stamps; interactive buttons **physically depress** (`transform: translate(3px, 3px); box-shadow: 1px 1px 0 #111`) on hover/active | **Real**: flat solid pigment blocks + crisp tactile press physics. **Fake**: blinding neon yellow on every div + blurry box shadows. |
| **Kinetic / Kinetic Brutalist Type** | Minimal canvas dominated by **oversized viewport-scaled typography** (`clamp(3rem, 11vw, 10rem)`), tight leading (`0.9`) | Scrolling marquee bands, variable weight/stretch hover, inverted high-contrast sticky nav strips | **Real**: typography IS the architecture; zero tiny card clutter. **Fake**: generic hero + tiny `marquee` sticker. |
| **Anti-Design / Dadaism / Zine Collage** | Deliberately clashing grid offsets, exposed HTML table/link rawness, rotated paper cutouts (`rotate(-1.5deg)`), tape strips | Mixed monospace, distorted/cutout serif, stamped zine labels while keeping tab order intact | **Real**: purposeful hierarchy chaos with crisp keyboard usability. **Fake**: unreadable low-contrast text overlap. |
| **Pop Art / Comic / Memphis** | Halftone dot texture (`radial-gradient(#111 1px, transparent 1px)`), thick ink outlines, speech-bubble tails, squiggle/zigzag SVG accents | Bold comic/condensed display headlines, Ben-Day primary blocks, crisp high-contrast captions | **Real**: restrained comic panels organizing real sections. |
| **Acid Graphics / Op Art / Cubism / Maximalism** | Chrome/acid-lime/ink contrasts, tight geometric stripe interference (`repeating-linear-gradient` for Op Art), angular sliced planes (`clip-path` for Cubism) | Liquid chrome/stretched display headings layered carefully over dark/chalk canvases with explicit readable scrims behind body copy | **Real**: art direction in hero/section bands paired with clean scannable action controls. |

---

### Family C — Translucent, Atmospheric & Dark Editorial (`--style atmospheric-dark`)
Covers: **Glassmorphism & Frost UI**, **Aurora UI**, **Grainy Gradient**, **Holographic / Iridescent UI**, **Liquid / Fluid Design**, **Frutiger Aero**, **Generative Shader Art**, **Duotone**, **Dark Mode**, **Dark Luxury (Quiet Luxury)**, **Chiaroscuro**.

| Style | Surface, Border & Corner Physics | Typography & Layout Grammar | Authentic Craft vs Fake AI Slop |
| :--- | :--- | :--- | :--- |
| **Glassmorphism & Frost UI / Frutiger Aero** | Layered colorful/aquatic or editorial backdrop + translucent frost panels (`backdrop-filter: blur(18px) saturate(140%)`), **1px specular top/left rim** (`rgba(255,255,255,0.45)`) | Crisp dark-on-light-frost or white-on-deep-frost (always ≥4.5:1 contrast over underlying orbs). Frutiger Aero adds glossy pill highlights, sky/water translucency & tactile 3D orbs | **Real**: blur reveals depth behind floating panels & bars while text cards remain opaque enough to read. **Fake**: muddy low-contrast text over random purple blobs (`slop-gradient`). |
| **Aurora / Grainy Gradient / Holographic / Liquid** | Multi-stop smooth radial mesh + subtle SVG noise grain overlay (`opacity: 0.04–0.08`) or organic `border-radius` fluid blobs | Clean grotesk or sharp serif floating on spacious air; holographic iridescent hairline borders (`conic-gradient` mask) | **Real**: controlled tonal palette (e.g. sea-glass teal + amber dusk, NOT generic purple-pink-blue AI default). |
| **Dark Luxury / Chiaroscuro / Dark Mode** | Deep obsidian (`#0B0A09`, zero flat `#000` wash), hairline champagne/bone dividers (`1px solid rgba(255,255,255,0.12)`), dramatic chiaroscuro spotlight gradients | Tall sculpted serif headlines + generous quiet padding (`64px–112px` section rhythm), zero heavy card boxes | **Real**: restraint, negative space, crisp material warmth. **Fake**: glowing neon purple shadows on generic dark SaaS cards. |
| **Duotone & Generative Shader Art** | Two-ink photographic/vector contrast (`mix-blend-mode` + duotone LUT colors) or subtle procedural canvas backdrop bounded behind hero | Asymmetric editorial captions, crisp single primary CTA | **Real**: strictly two calibrated inks (`--ink-a`, `--ink-b`) that unify photos and UI chrome. |

> **Glassmorphism Production, Perf & Accessibility Guardrails**: Always pair `backdrop-filter` with `-webkit-backdrop-filter` (Safari), place glass over an actual layered backdrop (never a flat solid color), and add subtle `feTurbulence` grain (`opacity <= 0.06`) to eliminate blur banding. **Performance**: never nest `backdrop-filter` over another `backdrop-filter` (quadratic re-blur cost), cap simultaneous glass panels and blur radii (`<= 40px`), avoid animating blur radius on janky paths (animate `transform`/`background`/`box-shadow`), and restrict SVG `feDisplacementMap` liquid refraction to at most one hero surface. **Non-negotiable fallbacks**: ship `@media (prefers-reduced-transparency: reduce)` (solid opaque surface, no blur/grain), `@media (prefers-reduced-motion: reduce)` (stop refraction/sweeps), `@supports not (backdrop-filter: blur(1px))` (opaque-enough fill), and verify `>= 4.5:1` text contrast against the **brightest** part of the underlying backdrop (add a subtle scrim if needed). **Ready-to-import CSS**: `templates/ui/glass-and-elevation.css`.

---

### Family D — Tactile, Physical Craft & Dimensional (`--style tactile-craft`)
Covers: **Skeuomorphism**, **Neumorphism**, **Claymorphism**, **Tactile Industrial**, **Papercraft / Layered Paper Cut**, **Origami / Folded Paper UI**, **Stop-Motion / Claymation Craft**, **Watercolor / Painterly UI**, **Stained Glass / Mosaic UI**, **Architectural Drafting / CAD UI**, **Wireframe / Blueprint**, **Isometric**, **Low Poly**, **Voxel Art**, **3D & Immersive**, **Scrollytelling**.

| Style | Surface, Border & Corner Physics | Typography & Layout Grammar | Authentic Craft vs Fake AI Slop |
| :--- | :--- | :--- | :--- |
| **Tactile Industrial / Skeuomorphism** | Brushed matte chassis (`#E6E4DF` or anodized `#1D2022`), **beveled specular edge** (`inset 0 1px 0 rgba(255,255,255,0.7), 0 2px 4px rgba(0,0,0,0.2)`), recessed LCD wells, rotary/toggle hardware controls | Condensed technical grotesk + `tabular-nums` LED/LCD readouts, amber/emerald status LEDs paired with physical text labels | **Real**: Teenage-Engineering / Braun physical control affordances (press travel, recessed grooves). **Fake**: glowing sci-fi gradients without hardware logic. |
| **Neumorphism & Claymorphism** | **Neumorphism**: same-hue soft extruded surface (`±8px` light/dark dual shadows) — **always add visible focus ring & inner border** for AA contrast. **Claymorphism**: puffy inflated matte 3D pills (`border-radius: 28px`, inner highlight + soft drop shadow) | Friendly rounded/geometric sans, generous spacing so soft shadows never collide | **Real**: reserve Neumorphism/Claymorphism for tactile widgets/cards, keep inputs & CTAs high-contrast. |
| **CAD / Blueprint / Wireframe** | Blueprint cyan `#0B3D91` + crisp `#E8F4FF` rules, OR pale vellum `#F8F7F2` CAD grid with `background-image` hairline coordinate lines, crosshair `+` corner ticks | Engineering monospace labels, dimension arrows (`<-- 240mm -->`), exact coordinates & scale legends | **Real**: structured technical specifications & interactive inspectable diagrams. |
| **Papercraft / Origami / Watercolor / Stained Glass** | Layered paper shadows (`box-shadow` stacked depths), angled folded crease planes (`linear-gradient(135deg, ...)` + `clip-path`), watercolor SVG edge filters, or leaded mosaic grid seams | Editorial or storybook typography with clean high-contrast readable paper slips on top of textured craft backgrounds | **Real**: tactile craft layer stays cleanly behind readable foreground slips. |
| **Isometric / Low Poly / Voxel / 3D / Scrollytelling** | Clean isometric `skew/rotate` planes or `templates/ui/scroll-scrub-engine.js` sticky stage choreography with clear scroll progress | Concise narrative beats synced to scroll frames, always providing skip/static fallback under `prefers-reduced-motion` | **Real**: dimensional objects illustrate product state, never block basic scrolling or tasks. |

---

### Family E — Retro, Subculture & Speculative UI (`--style retro-speculative`)
Covers: **Retro / Y2K**, **Cybersigilism & Chrome Y2K**, **Vaporwave**, **Cyberpunk / Sci-Fi**, **Cyber-Minimalism**, **HUD / FUI (Fantasy User Interface)**, **Glitch Art**, **Pixel Art (8-Bit / 16-Bit)**, **Steampunk**, **Psychedelic / Groovy 70s**.

| Style | Surface, Border & Corner Physics | Typography & Layout Grammar | Authentic Craft vs Fake AI Slop |
| :--- | :--- | :--- | :--- |
| **HUD / FUI / Cyberpunk / Cyber-Minimalism** | Deep carbon void `#070B0E`, chamfered corners (`clip-path: polygon(...)`), razor `1px` cyan/amber telemetry lines, targeting brackets `[ ... ]` | Tight monospace telemetry headers + wide-tracked micro labels (justified by cockpit ergonomics!) + live readout strips | **Real**: functional data hierarchy & crisp legibility (Cyber-Minimalism trims neon noise to 1 sharp accent). **Fake**: unreadable glowing cyan blur walls. |
| **Pixel Art (8-Bit / 16-Bit)** | `0px` radius, **stepped pixel borders** (`box-shadow` staircase trick, never `border-radius`), chunky hard 1-bit drop shadow, `image-rendering: pixelated` | Bitmap/pixel display headers + high-legibility crisp monospace/sans for long body copy (keep ≥16px inputs) | **Real**: authentic pixel grid alignment (`4px`/`8px` increments) + crisp retro inventory/dialogue UI. |
| **Retro Y2K / Chrome / Vaporwave / Cybersigilism** | Classic bevel Windows-95/Aqua gray or metallic silver gradients (`linear-gradient(180deg, #F5F7FA, #C9D2DC)`), glossy gel buttons, wireframe horizon grids, or thorny monochrome sigil SVGs | Y2K condensed display + classic UI dialogs/windows with real working close/tab controls | **Real**: cohesive era window chrome & chrome/pastel balance. |
| **Steampunk / Groovy 70s** | **Steampunk**: riveted brass frames, warm mahogany/parchment, clockwork gauge dials. **70s**: warm avocado/burnt-orange/cream sweeping curves & chunky rounded display serif | Period-authentic display headings balanced with readable modern body sizes | **Real**: restrained ornamental framing around clean core tasks. |

---

### Family F — Minimal, Clean, Biophilic & Structured Systems (`--style minimal-organic`)
Covers: **Minimalis**, **Corporate/Clean**, **Flat Design**, **Monochrome (Black & White)**, **Japandi / Wabi-Sabi**, **Line Art / Monoline**, **Organic/Biophilic**, **Biomorphic Design**, **Solarpunk**, **Cottagecore**, **Bento Grid**.

| Style | Surface, Border & Corner Physics | Typography & Layout Grammar | Authentic Craft vs Fake AI Slop |
| :--- | :--- | :--- | :--- |
| **Monochrome (B&W) / Flat Design / Line Art** | Pure paper `#FFFFFF` + obsidian `#0E0E0E` (zero grey-mud blur), depth via crisp `1px` line weight or solid contrast flip, consistent monoline SVG weight (`1.5px`) | High-contrast display/sans scale with deliberate asymmetry; Flat Design uses clean solid blocks without drop shadows | **Real**: zero crutch gradients/shadows; typography & spacing carry 100% of hierarchy. |
| **Japandi / Wabi-Sabi** | Warm raw linen `#F3EFE7`, clay/slate ink `#2A2824`, generous quiet breathing space, asymmetric imperfect vertical flow, hairline bamboo/stone tones | Quiet humanist typography, unhurried vertical rhythm, zero badge spam or dense KPI boxes | **Real**: deliberate emptiness & natural pigment calm without dashboard clutter. |
| **Organic / Biophilic / Biomorphic / Solarpunk / Cottagecore** | Soft asymmetric pill/pebble curves (`border-radius: 32% 68% 60% 40%` subtle framing), warm moss/sunlight/terracotta tones (**Solarpunk**: bright clean botanical + glass solar hardware; **Cottagecore**: linen + pressed-flower botanical frames) | Warm serif + humanist sans, sunlit contrast (avoid muddy dark gray), real photography/botanical vector plates | **Real**: biological flow & warm light paired with clear modern usability. |
| **Bento Grid / Corporate Clean** | Clean asymmetric modular grid (`grid-template-columns` with intentional span contrasts `2fr 1fr`, NOT uniform 4 equal squares), custom brand tokens from `DESIGN.md` | Clear visual hierarchy where hero cell holds 2× weight of utility cells; **never** default to `Inter` + `#FFFFFF` + zinc-200 + blue CTA ("calm white slop") | **Real**: varied cell proportions + domain-specific widgets (maps, charts, live receipts) instead of text+icon-tile repetition. |

---

## 3. Style-Selection Protocol for M04 Step 0.5–1

When the human drops inspiration in `docs/design/inspiration/` (or picks a style direction):
1. **Name the Style Movement** explicitly in `notes.md` and `DESIGN.md §0.1` (`Style Movement: <Primary> [+ optional Secondary]`, e.g., `Neo-Brutalism`, `International Typographic Style`, `Tactile Industrial`, `Glassmorphism & Frost UI`, `Dark Luxury`, `CAD Blueprint`, etc.).
2. **Adopt that movement's true CSS physics** — do NOT quietly normalize everything back into white rounded SaaS cards (`border-radius: 12px; border: 1px solid #e4e4e7; box-shadow: 0 1px 2px`).
3. **Configure `--style` / `.uiux-audit.json`**: pass `--style <profile>` (or set `"style": "<profile>"` in `.uiux-audit.json`) so `uiux_audit.py` respects deliberate style choices (e.g., gradients in `atmospheric-dark` / `retro-speculative`, `backdrop-filter` in `glassmorphism`, tracked uppercase metadata in `swiss-editorial` / `hud-fui` / `cad-blueprint`, hard offset shadows in `brutalist-expressive`).
4. **Never combine contradictory physics blindly** (e.g., soft neumorphic pillows mixed with `0px` Swiss hairlines and 8-bit pixel borders on the same card).
