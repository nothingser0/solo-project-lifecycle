# Design-to-Code Fidelity Guide

> **Module**: M04 (design handoff), M06 (implementation), M07 (visual QA)
> **Purpose**: Close the gap between the design image and the shipped page, with measurements instead of opinions.
> **Source**: Principles adapted from `oil-oil/draw-ui` (no license — principles only, no text or code copied). The comparator in `scripts/design/compare_png.py` is original, written for this framework.
> **Companion**: `templates/06-qa-uat/POLISH_AUDIT_TEMPLATE.md` (surface tells) · `templates/02-design/DESIGN_TOKENS_SPEC_TEMPLATE.md` (token source of truth)

---

## 1. Three numbers that are not the same number

Most "the page doesn't match the design" arguments come from conflating these.

| Number | What it is | What it is not |
| :--- | :--- | :--- |
| **Logical viewport** | The CSS width the layout was designed against (e.g. 390px) | The pixel width of the exported image |
| **Document height** | How tall the full page is when scrolled | The viewport height |
| **Capture pixels** | The actual PNG dimensions | The CSS layout width |

A design exported at 1170×2532 for a 390×844 logical viewport is a **3× capture**, not a 1170px-wide layout. Treating 1170 as the CSS width makes every font size and spacing value three times too large, and the whole implementation is wrong in a way that looks deliberate.

**Rule**: record all three explicitly before writing any CSS. `DESIGN_SPEC.md` §3 carries the viewport; the capture scale belongs next to it.

---

## 2. Region measurement, not whole-image guessing

A whole-image difference tells you *that* something moved. It never tells you *what*. Measure named regions instead.

```json
{
  "reference": "design.png",
  "css_viewport_width": 1024,
  "regions": [
    {"name": "page-bg",   "kind": "color", "box": [20, 20, 100, 40], "inset": 2},
    {"name": "card-a",    "box": [40, 200, 280, 320]},
    {"name": "card-b",    "box": [344, 200, 280, 320]},
    {"name": "title-ink", "box": [40, 90, 420, 70], "box_type": "ink"}
  ]
}
```

| Field | Meaning |
| :--- | :--- |
| `box` | `[x, y, width, height]` in **reference pixels** — not corner coordinates |
| `kind` | `box` (geometry) or `color` (sample the area) |
| `box_type` | `element` (the box around a component) · `ink` (the visible glyphs only) · `sample` (a flat area) |
| `inset` | Pixels to pull in before sampling colour, so anti-aliased edges and text do not contaminate the sample |

**Why `ink` vs `element` matters**: a heading's element box and its visible glyphs have different geometry. If you match the glyph box but compare it to the DOM element box, you will "fix" a real font problem by shrinking the container — which breaks the layout and leaves the font wrong.

**Colour sampling discipline**: sample the interior, avoiding text, photography and highlights. Read the median *and* the 10th/90th percentiles. A wide spread means a gradient or contamination, not a token. Do not promote every sampled value into a CSS variable.

**Repeated components**: compare width and gap distributions across siblings. Small variation is one shared spec; a genuinely different ratio is a second component. Do not assume equal widths before measuring.

---

## 3. The comparison loop

```bash
# 1. Compare the render against the design, with named regions
python3 scripts/design/compare_png.py \
  --reference design.png --candidate shot.png \
  --region hero:0,0,1024,600 --region cards:40,200,584,320

# 2. Long pages: compare the shared area and report the height delta
python3 scripts/design/compare_png.py \
  --reference design.png --candidate shot.png --allow-height-difference

# 3. Machine-readable, for a round-over-round diff
python3 scripts/design/compare_png.py --reference a.png --candidate b.png --json
```

**The tool refuses to help you cheat**: it will not rescale either image. A width mismatch is a capture defect (wrong viewport, wrong DPR, wrong capture scale) and is reported as an error with exit code 2.

| Output | Meaning |
| :--- | :--- |
| `mad` | Mean absolute per-channel difference, 0–255. Robust, easy to reason about. |
| `rms` | Root mean square of the differences. Punishes large local differences more than `mad`. |
| `height_delta` | Candidate height minus reference height. Positive means the page grew. |

**What a number does not mean**: there is no universal pass threshold. A photographic hero will produce a large difference even when the layout is perfect; a flat-colour wireframe will produce a tiny one even when the type is wrong. The number *locates* the problem. You still have to look.

---

## 4. Fix in this order

When several regions are off, do not patch each one. The errors are usually one cause with many symptoms.

| Order | Fix | Why here |
| :-: | :--- | :--- |
| 1 | **Page width and container** | Every measurement below is relative to it. Fixing spacing first means redoing it. |
| 2 | **Font and line breaks** | Wrong font metrics shift every block below it. |
| 3 | **Spacing** | Once width and type are right, gaps become the only variable. |
| 4 | **Asset crop and decoration** | The last thing to move, because it absorbs the others' slack. |

**The cascade rule**: if consecutive sections are all offset in the same direction, find the **earliest** section that moved and fix that one. Adjusting every later section with a negative margin hides the cause and makes the next content change break again.

---

## 5. What code must not become

The single most common failure when reconstructing a design is shipping the design image as a background.

| Must be code | May be an image asset |
| :--- | :--- |
| Layout, cards, text, buttons, tables, filters, ordinary line icons | Logo, brand mark, complex illustration, photography, 3D or glass effects, effects CSS cannot reproduce accurately |

**The test**: select the text in the browser. If you cannot select it, it is not text. If a screenshot is the page background, the page has no accessible content, does not respond to viewport changes, cannot be translated, and fails every SEO and accessibility audit at once.

**Assets**: reuse original assets and clean crops first. Regenerate only when the original is missing or below the required resolution. Required pixels = CSS width × target DPR: a 150px-wide logo at DPR 2 needs 300 effective pixels. Whitespace does not count toward resolution, and upscaling does not restore detail.

**Never present a generated PNG or a raster wrapped in an SVG as an original vector.** A brand mark that has been "redrawn" is a different brand mark.

---

## 6. Verification is not one check

| Check | Proves | Does not prove |
| :--- | :--- | :--- |
| Pixel/region diff | Layout and colour are close at one size | Nothing about interaction, other viewports, or fonts |
| DOM measurement | Element boxes and computed styles match | That the visible glyphs match (font substitution) |
| Visual inspection at target size | The thing actually looks right | Anything about behaviour |
| Real interaction | Buttons, states, errors work | Visual fidelity |
| Cross-viewport pass | Layout survives resizing | Fidelity at any one size |

**The font trap**: a CSS `font-family` list containing the right font, plus a loaded webfont, does not prove the intended font rendered. Check the *computed* font actually used for the glyphs, or compare glyph shapes in a zoomed region. Fallback fonts are the most common silent fidelity failure, and they pass every automated check.

**The DPR trap**: a 240×80 CSS logo area needs a 480×160 device-pixel screenshot to prove anything at DPR 2. Judging it from a full-page thumbnail at 1× proves nothing about the edges.

**Capture validity** *(adapted from `pbakaus/impeccable`, Apache-2.0)*: settle or disable entrance animations before capturing (an element mid-fade reads as missing and triggers false regressions), capture full-page shots from the document top at exact logical/target DPR dimensions, and inspect every saved PNG once before diffing — blank, half-loaded, or mismatched-section captures are invalid evidence and must be recaptured, never judged.

**Second-state & stylesheet honesty** *(adapted from `jakubkrehel/skills` `explain-interface`, MIT)*: inspecting one resting desktop state hides fluid rules, theme layers, and focus styles — re-check at `375px` (fluid vs fixed), toggle theme (semantic vs primitive tokens), `Tab` for `:focus-visible`, and capture `getAnimations()` during reveal rather than at rest. If a cross-origin stylesheet blocks `sheet.cssRules`, fetch it raw or report it as unread instead of silently skipping it.

### 6.1 Forensic Effect & Reference Reconstruction Discipline *(adapted from `Jane-xiaoer/claude-skill-web-clone`, MIT)*

When reconstructing complex interactive layouts, canvas/SVG filters, or shader motion from a visual benchmark:
- **Evidence grading**: label every reconstructed technical fact as **`SOURCE`** (direct source line, computed CSS, DOM/runtime capture), **`PARTIAL`** (identifier/slice needing confirmation), or **`GUESS`** (visual approximation/magic constant). Treat unlabelled claims as `GUESS` and upgrade to `SOURCE` before copying into code.
- **No-compensation**: never tweak brightness, animation speed, negative margins, or noise constants just to "make it look close" while masking a real timing, coordinate, or state bug.
- **Baseline-first gate**: reproduce the minimal verifiable behavior (`RAW REPLAY`) and pass visual/frame comparison **before** refactoring into modular production components.

### 6.2 Section-by-Section Lock Loop & Honest Token Extraction *(adapted from `INSANE0777/awwwards-skills` `awwwards-section-loop` & `awwwards-design-md`, MIT)*

When rebuilding a multi-section page or extracting reference tokens into `DESIGN.md`:
- **Plan -> Build -> Gate -> Lock -> Next (never whole-page in one pass)**: map top-to-bottom section bands first. Split collapsed giant bands (`> 5,000px`) by explicit section selectors (class/id -> `role` -> semantic tag as last resort; a missed selector is a selector bug, not a missing section). Treat shared-canvas / WebGL or transform-virtual scroll pages as **one atomic unit** instead of slicing by DOM bands.
- **Local section gate before locking**: finish each section completely (zero placeholder blocks) and gate it locally before moving on — compare section height (`±2%`), child rects/column counts, center-pinned reference vs build screenshots, and section-scoped computed styles/motion. A whole-page aggregate score cannot isolate section N.
- **Lock & explicit re-open + final coherence pass**: once section N passes, lock it; never silently fudge a locked section while building later sections (re-open explicitly -> fix -> re-gate -> re-lock). After the final section locks, run a whole-page desktop + `390×844` mobile coherence pass (shared spacing rhythm, header continuity, unified easing family, and mobile-only added/removed/reordered bands).
- **Observed vs Inferred vs Proposed token honesty**: classify every extracted design value as **`observed`** (computed style, DOM rect, screenshot), **`inferred`** (derived grouping/role), or **`proposed`** (project recommendation). Never claim recovered original source token names, asset reuse rights, or unobserved hover/dark/mobile states; never merge independently aggregated font properties into a heading tuple unless verified on a single captured node; always record **Coverage, Limitations & Unresolved Details** instead of filling gaps with guesses.

### 6.3 Design-File-to-Project Token Mapping & Scope Discipline *(adapted from `jakubkrehel/skills` `build-design` & `Atharvsinh-codez/skills` `design-to-code`, MIT)*

When implementing UI from a Figma file or design frame against an existing codebase:
- **Conflict Authority Order**: resolve clashes strictly in order: (1) explicit user requirements -> (2) authorized supplied content/assets -> (3) observable pixels/behavior in the authoritative reference -> (4) secondary viewport/state references -> (5) existing design system/repo conventions -> (6) surface-track defaults (*keep marketing/campaign furniture out of authenticated product dashboards*) -> (7) smallest reversible inference. Label every material decision as `Observed`, `Inferred`, or `Substituted`.
- **Strict Value Mapping Ladder**: map bound design variables/styles -> exact matching project token; raw value matching a token -> that token; raw value with no token -> nearest existing token reported as *rounded* (**stop and ask** whenever rounding shifts spacing/size by `> 2px` or lands on a different color step — never invent arbitrary `w-[343px]` utilities or raw hex overrides); component instance -> existing project component (or plain inline markup + flagged deviation if absent); one-off layer group -> plain inline markup, never a premature new component file.
- **Two Roles for Generated Imagery & Sensitive-Flow Safety**: separate *art-direction references* (temporary layout/rhythm study — never shipped as a page/background) from *production assets* (standalone hero art/photo/texture stripped of page copy, buttons, nav chrome, device frames, and watermarks; canonical copy always renders as real HTML). On auth, checkout, payment, or account-recovery reconstructions, never build deceptive credential-capture surfaces — keep them inert or clearly mocked unless wired to an authorized backend.
- **Diff, State & Conflict Discipline**: implement **only** the frames, breakpoints, and states the design actually draws (leave undrawn states on component defaults and list them under **Missing states**); touch zero neighboring files ("while I was here" cleanups introduce unintended regressions); explicitly list prop-fed **Unwired** UI (pending backend) and **Domain conflicts** (e.g. a design spec failing contrast) rather than silently altering the design.

---

## 7. Report honestly

State separately:

- **Verified**: regions measured, viewports tested, interactions exercised.
- **Inferred**: values read off a design image where no source file exists.
- **Not verified**: anything you did not actually run.

Never convert a difference score into a "fidelity percentage". It sounds precise and means nothing, and it invites an argument about the number instead of the design. Report the region, the delta, and the cause.

Differences caused by photography, substitute fonts, or a missing brand master are **not defects to be closed** — they are conditions to be stated.
