# UI Motion & Micro-Interaction Guidelines

> **Module**: M04 (UI/UX Design & Prototyping) & M06 (Development Execution)  
> **Source**: Adapted from Disney animation principles for digital UI (`LottieFiles`), `ibelick/ui-skills`, `Jakubantalik/transitions.dev` (motion-token scale and usage-matching doctrine; values free to use, library not redistributable), `iart-ai/web-animation-skills` (`accessible-animation`, MIT — tiered reduced-motion model & WCAG 2.2.2/2.3.3 rules), `emilkowalski/skills` (`animation-performance` & `gestures`, MIT — frame-budget, jank diagnosis & direct-manipulation physics), `pbakaus/impeccable` (`animate`, Apache-2.0 — visitor-mode & hover hit-target stability), and `MengTo/Skills` (`animation-on-scroll`, MIT — one-shot scroll trigger hygiene).  
> **Objective**: Eliminate sluggish, distracting, or jittery animations; enforce physics-based, performant, and accessible motion across interfaces.

---

## 1. The 3 UI Motion Tiers (Duration Scales)

Animations must feel instantaneous and purposeful, never delaying user workflows:

| Tier | Duration Window | Use Cases | Easing Curve |
| :--- | :---: | :--- | :--- |
| **Tier 1: Micro-Interactions** | **100ms – 150ms** | Button active/tap scale, checkbox checks, icon toggle swaps, radio selections. | `ease-out` or `cubic-bezier(0.16, 1, 0.3, 1)` |
| **Tier 2: Interface Transitions** | **200ms – 250ms** | Dropdown menus, modal dialog pop-in/scale, tooltip reveals, accordion expand. | `cubic-bezier(0.16, 1, 0.3, 1)` (Fluid Out) |
| **Tier 3: Complex Choreography** | **300ms – 400ms** | Full-page slide transitions, sheet draw-ins, staggered list/grid card entrances. | `cubic-bezier(0.2, 0.8, 0.2, 1)` (Smooth Decel) |

*Rule of Thumb: for **functional** motion (the user is waiting to act) 400ms is the ceiling. Expressive one-off moments may reach 500ms — see §9 for the distinction.*

---

## 2. Hardware Performance Rules (GPU Acceleration Only)

### The Permitted Properties (Zero Layout Re-flow)
Animate **ONLY** properties handled directly by the GPU compositor thread:
* ✅ `transform: translate3d(...)` / `translateX` / `translateY`
* ✅ `transform: scale(...)`
* ✅ `transform: rotate(...)` *(for SVG elements, apply transforms on a `<g>` wrapper with `transform-box: fill-box; transform-origin: center`)*
* ✅ `opacity`

### The Banned Animated Properties
❌ **STRICTLY PROHIBITED**: Animating properties that trigger browser Layout or Paint recalculations on every frame:
* Never animate: `width`, `height`, `top`, `left`, `bottom`, `right`, `margin`, `padding`, or `border-width`.
* If a container needs to expand (e.g. accordion/modal), use CSS Grid transition (`grid-template-rows: 0fr -> 1fr`) or transform scaling with an inner inverse-transform.

---

## 3. Staggered Choreography Guidelines

When revealing lists, table rows, or dashboard statistic cards:
* **Stagger Increment**: Apply a delay of **`25ms – 35ms`** per child element.
* **Maximum Stagger Cap**: Stop staggering after **6 items** (maximum total delay: ~200ms). Items 7 and beyond must enter simultaneously with item 6. Never make a user watch 50 rows cascade down one by one. The **total** is the real constraint — see §8.3.

---

## 4. The 100th-Viewing & Distraction Defenses

Adapted from LottieFiles production motion diagnostic rules:

1. **The 100th-Viewing Test**:
   - Ask before freezing any interactive animation: *"Will the user still appreciate this on their 100th interaction, or will it feel like an annoying delay?"*
   - If an animation feels like waiting on repeated daily usage (e.g. bouncy dialog pop-ups, lengthy button spinners), reduce duration to $\le 150\text{ms}$ or replace with instantaneous state change.
2. **The 1/3 Screen Rule**:
   - At any single moment, never animate more than **one-third (33%)** of the viewport surface area simultaneously.
   - If a page has 12 cards, do not bounce all 12 at once. Animate the primary container or stagger entrance to prevent cognitive overload.
3. **Zero Linear Spatial Motion**:
   - Never use `linear` timing on physical coordinate movement (`translate`, `scale`, `rotate`). Linear spatial motion looks robotic and unnatural. Always use `ease-out` for entrances and `ease-in` for exits.

---

## 5. Platform Motion Scaling & Viewport Caps

Adapted from production context-adaptation motion scaling standards:

| Platform Viewport | Duration Modifier | Permitted Complexity | Mobile Constraints |
| :--- | :---: | :--- | :--- |
| **Desktop (≥ 1024px)** | `1.0x` (Baseline) | Full spatial translation & multi-element choreographies. | Hover states, cursor tracking, multi-column stagger. |
| **Tablet (768px – 1023px)** | `0.9x` | Standard transitions, reduce stagger count to 4. | Touch feedback < 100ms. |
| **Mobile (< 768px)** | `0.8x` (Snappy) | Minimal: Opacity + single transform axis only. | **Zero Mobile Parallax**: Parallax scrolling is strictly banned on mobile viewports. |

* **Mobile Max Displacement Rule**: Physical translation distance on screens under 600px must never exceed **20% of viewport width** (approx. 60px–80px) to prevent disorienting large-distance sweeps.

---

## 6. Mandatory Accessibility Gate (`prefers-reduced-motion` — Tiered, Not a Kill Switch)

Treat `prefers-reduced-motion: reduce` (WCAG **2.3.3** / CSS **C39**) as **tiered graceful degradation**, never a blunt kill switch. Deleting *all* animation causes disorienting teleportation and strips helpful affordances (focus rings, loading progress). Sort every animation into three tiers:

| Reduced-Motion Tier | Examples | Required Behavior Under `reduce` |
| :--- | :--- | :--- |
| **Tier 1 — Remove (Vestibular Triggers)** | Parallax, large viewport slides/translates, large scale/zoom, 3D rotation/spin, smooth-scroll hijacking (Lenis/Locomotive), scroll-pinned scenes, auto-carousels/marquees | **Remove completely** (`transform: none`, `animation: none`, do not instantiate smooth-scroll libraries) |
| **Tier 2 — Soften / Shorten** | Small card entrances, slide-ups, pop-ins, drawer/modal displacement | Strip spatial displacement and replace with a short **opacity cross-fade ≤ 200ms** (`150ms` default) |
| **Tier 3 — Always Keep** | Opacity fades, color/background shifts, focus-ring transitions, essential loading/progress indicators | **Keep** (shorten if > 300ms); these imply no self-motion and preserve orientation |

**Implementation & Runtime Guardrails**:
1. **CSS Safety Net + Targeted Overrides**: Use `0.01ms` (never `0s`) and `animation-iteration-count: 1` in any global fallback so JS waiting on `transitionend`/`animationend` still fires and infinite loops actually stop; layer explicit Tier 2/3 overrides or opt elaborate effects *in* with `@media (prefers-reduced-motion: no-preference)`.
2. **JS / Canvas / WebGL / Library Gating**: CSS media queries do not pause JS loops (GSAP, Framer Motion, Lenis, Canvas/WebGL). Gate them via `window.matchMedia('(prefers-reduced-motion: reduce)')` **with a live `change` listener** (OS toggles fire no page reload):
   - **Framer Motion**: wrap app root in `<MotionConfig reducedMotion="user">` (auto-drops transform/layout motion while keeping opacity) and use `useReducedMotion()` for custom variants (`duration: 0.15` opacity fade, not `0s` teleport).
   - **GSAP**: use `gsap.matchMedia()` so tweens and inline styles revert automatically on toggle.
   - **Smooth-scroll (Lenis, etc.)**: never instantiate when reduced; destroy and restore native scroll on live toggle.
   - **SSR safety**: never read `window.matchMedia` during server render; initialize safely and sync inside `useEffect` to avoid hydration mismatch.
3. **Auto-Playing Motion > 5s (WCAG 2.2.2 — Level A)**: Any auto-playing carousel, marquee, or looping background motion lasting > 5 seconds **must** provide a visible Pause/Stop control for **all** users (even when reduced motion is off), and muted decorative video/CSS loops must start paused or stopped when `prefers-reduced-motion: reduce` is active.
4. **Dual-State Verification**: In M07/QA, verify animations under both normal motion and emulated reduced motion (e.g. Playwright `--reduced-motion=reduce` or DevTools Rendering emulation) and compare computed `transitionDuration` / `animationName` under both preferences — identical values under both prove the stylesheet ignores reduced motion (`vercel-labs/modern-web-guidance`, Apache-2.0).

---

## 7. The Motion Token Scale (and why "match usage, not numbers")

A single motion scale beats per-component magic numbers: one place to tune, one vocabulary to reason about. The rule that makes it work is **match on usage, never on the nearest number**.

> A value is not wrong because it is 20 ms off. It is wrong when it does not fit **what the motion does**.

A `300ms` modal close maps to the *quick* token (150 ms) because both mean "modal close", even though the numbers differ. If a value's usage matches no token's usage, **leave it alone** — never force a swap because a number is close.

### 7.1 Durations

| Token | Value | Usage |
| :--- | ---: | :--- |
| `--duration-stagger` | 40 ms | per-item stagger offset |
| `--duration-micro` | 80 ms | tooltip/path delay, shake segment, large stagger |
| `--duration-quick` | 150 ms | modal/dropdown **close**, text swap, tooltip appear |
| `--duration-fast` | 250 ms | icon swap, dropdown/modal **open**, tabs sliding, page slide |
| `--duration-medium` | 350 ms | panel close, toast close |
| `--duration-slow` | 400 ms | panel open, skeleton content reveal, input clear |
| `--duration-very-slow` | 500 ms | emphasis moments: badge appear, text reveal, success check |

### 7.2 Easings

| Token | Value | Usage |
| :--- | :--- | :--- |
| `--ease-smooth-out` | `cubic-bezier(0.22, 1, 0.36, 1)` | open/close of modal, dropdown, panel; page slide; resize; position change — **the default** |
| `--ease-in-out` | `ease-in-out` | icon swap, text swap, text reveal, skeleton reveal |
| `--ease-out` | `ease-out` | tooltip open / close |
| `--ease-linear` | `linear` | shimmer, skeleton pulse, spinner — **only** these |
| `--ease-bounce` | `cubic-bezier(0.34, 1.36, 0.64, 1)` | badge pop open |
| `--ease-bounce-strong` | `cubic-bezier(0.34, 3.85, 0.64, 1)` | bouncy hover-**out** (avatar return) |

Overshoot curves belong to **entrances only**. Never bounce a close.

### 7.3 Distances, scales, blur

| Token | Value | Usage |
| :--- | ---: | :--- |
| `--distance-micro` | 4 px | text swap |
| `--distance-small` | 6 px | error shake (small segment) |
| `--distance-base` | 8 px | badge reveal, page slide, shake (large segment) |
| `--distance-medium` | 12 px | text reveal |
| `--distance-large` | 30 px | check badge appear |
| `--scale-large` | 0.96 | modal open / close |
| `--scale-medium` | 0.97 | dropdown open |
| `--scale-small` | 0.98 | tooltip open |
| `--scale-tiny` | 0.99 | dropdown close |
| `--blur-small` | 2 px | panel reveal, icon swap, text swap, skeleton reveal, number pop-in |
| `--blur-medium` | 3 px | page slide, text reveal |
| `--blur-large` | 8 px | success check open |

**Scale and blur are the *pre* values** — they always settle to `1` / `0`. A pre-scale below ~0.9 reads as a "zoom" and rarely fits UI chrome. Distance scales **down** with frequency and **up** with ceremony: an in-place text swap barely moves (4 px), a page slide travels a readable 8 px, a one-off celebratory badge can sweep 30 px. Anything over ~40 px that is not a full drawer usually reads as sluggish.

Blur softens a *swap or slide*; it is wrong on a plain fade or a colour/theme change. It can also be **missing**: a page slide with no blur lane should probably gain `--blur-medium`.

**Asset**: `templates/ui/motion-tokens.css` — the scale as a ready `:root` block.

---

## 8. Timing Rules That Numbers Alone Cannot Express

A value can be on-scale and still wrong, because **when** it happens matters as much as how long it takes.

### 8.1 Open/close asymmetry

Opening is an invitation; closing should get out of the way. **Closes are faster and quieter than opens.**

| Surface | Open | Close |
| :--- | ---: | ---: |
| Dropdown / modal | 250 ms (`--duration-fast`) | 150 ms (`--duration-quick`) |
| Panel | 400 ms (`--duration-slow`) | 350 ms (`--duration-medium`) |
| Toast | — | 350 ms (`--duration-medium`) |

**Symmetric exceptions — same duration and easing both ways; do NOT split:** page side-by-side (250 ms), tabs sliding (250 ms), accordion (250 ms), icon swap (250 ms), text swap (150 ms). These read as one reversible motion, not an open/close pair.

The **enter** phase carries the distance and blur; the exit may drop or shrink them, so a close does not fling content across the screen.

### 8.2 Hover in vs hover out

- **In:** quick and direct — `--duration-fast` or less, `--ease-smooth-out`.
- **Out:** softer and springier — the return may take longer and use `--ease-bounce-strong`, so a row settles instead of snapping.

This is the one place where the *out* is deliberately more elaborate than the *in*.

### 8.3 Stagger totals, not just offsets

- Offset: `--duration-stagger` (40 ms) per item; step up to `--duration-micro` (80 ms) for a few large items.
- **Cap the total**: offset × item count should stay under **~300 ms**, or the last item feels late. For long lists, cap the number of staggered items or shrink the offset.
- Our earlier rule (25–35 ms, max 6 items, ≈200 ms total) is the conservative end of the same principle. Both are valid; **the total is the constraint, not the per-item number.**

### 8.4 Delay discipline

- A delay is for **filtering accidental triggers** (a tooltip waits 80 ms so a passing cursor does not fire it) or **sequencing** two things (a path draw after a fade).
- **Never delay a close or a hover-out.** Dismissal must feel instant.
- If motion feels late, **trim the duration, not add a delay.** Delay does not make an animation feel faster.

---

## 9. Reconciling the duration ceiling

An earlier rule in this guide says *"if an animation takes longer than 400 ms, it is wasting the user's time."* That is **correct for interface motion and wrong as a universal law**. Resolve it by intent:

| Intent | Ceiling | Examples |
| :--- | :--- | :--- |
| **Functional** — the user is waiting to act | **≤ 400 ms** | dropdown, modal, panel, page slide, tabs, tooltip, icon/text swap |
| **Expressive** — a moment the user is meant to notice, once | **≤ 500 ms**, and only for a *single* element | success check, badge pop, celebratory number, first-paint text reveal |

A 500 ms **modal open** is a defect. A 500 ms **success check** is the point of the success check. The distinguishing test: *is the user waiting to do something, or is the interface telling them something happened?* If they are waiting, 400 ms is the ceiling and 250 ms is usually better.

Repeated-daily interactions should sit at the low end regardless of intent — see the 100th-viewing test in §4.

---

## 10. Frame-Budget, Hover Stability & Jank Diagnosis

*(Adapted from `emilkowalski/skills` `animation-performance`, MIT; `pbakaus/impeccable` `animate`, Apache-2.0; and `MengTo/Skills` `animation-on-scroll`, MIT.)*

### 10.1 Visitor Mode, Hover Stability & Scroll-Reveal Safety
- **Visitor-mode split**: On *Persuade + Experience* (marketing/landing) surfaces, prefer **one rehearsed focal sequence** over repeating generic fade-and-rise reveals on every section. On *Operate + Read* (product/app) surfaces, keep motion strictly to fast feedback, state, and continuity — zero page-load choreography.
- **Hover hit-target stability**: Never move the hovered element itself near its edge (causes pointer-leave flicker). Keep the parent stationary and animate an inner surface (`.card:hover .card-surface { transform: translateY(-2px); }`). Set hover-preview `transition-delay` on `:hover` only so hover-out exits instantaneously.
- **Default-visible & offscreen pause**: Keep content visible in the default state so failed/slow JS never leaves blank sections. For one-shot scroll reveals (`IntersectionObserver`, ~20% `threshold`, `rootMargin: '0px 0px -10% 0px'`), unobserve immediately after first reveal (`once: true`) and pause any non-essential ambient loops when offscreen or hidden.

### 10.2 Frame Budget & Compositor Rules
- **Design for 8ms (120Hz), never 16.7ms on a dev laptop**: Never judge smoothness from a fast desktop machine — verify with a DevTools Performance trace and a mid-range mobile device (CPU throttling alone does not model weak GPUs or tight memory budgets).
- **Never `transition: all`**: List exact animated properties (`transition: transform 200ms, opacity 200ms`); `all` silently animates unintended layout properties.
- **Keep busy-page motion off the main thread**: JS/`requestAnimationFrame` loops (GSAP, Framer Motion `layout`/`layoutId`, `onUpdate`, drag motion values) drop frames when the main thread is busy (route transitions, hydration, data fetching). Move animations that run alongside heavy page work to **CSS transitions/keyframes or WAAPI** (in Framer Motion < 14.2, animate full `transform` strings rather than `x`/`y` shorthands to stay compositor-accelerated).
- **Never animate through React `setState`**: Writing state inside `requestAnimationFrame`, `pointermove`, `scroll`, or drag handlers triggers a React re-render every frame — write directly to `ref.current.style` or a motion value instead.
- **Hidden `transform` & paint traps**:
  1. *Inherited CSS variables*: updating a custom property (e.g. `--swipe-amount`) on a parent every frame forces style recalculation across all descendants and degrades as list size grows — set `transform` directly on the moving node.
  2. *Animated `box-shadow` & heavy `filter: blur()`*: `box-shadow` repaints every frame — for elevated hover cards, rasterize the target shadow once on a `::after` pseudo-element at `opacity: 0` and transition only `opacity` on hover (or use `filter: drop-shadow()`); keep animated `blur()` under `20px` (`2–5px` for crossfades; heavy blur stalls Safari).
  3. *FLIP for layout/size transitions*: Never animate `width`/`height` directly or stretch text containers with raw `scaleX`; use **FLIP (First, Last, Invert, Play)** — measure start/end rects, invert with `transform`, then play back to `transform: none` on the compositor.
  4. *`will-change` last, not first*: add `will-change: transform` only **after** observing a 1px subpixel shift or measured frame drops, scoped strictly to the animating element (never on `*` or large containers).

### 10.3 Cost-Ordered Jank Diagnosis Ladder
Before editing code, name which root cause from this ordered checklist produces the dropped frames:
1. Non-composited property animated (`width`/`height`/`margin`/`padding`/`top`/`left`, `transition: all`, `box-shadow`, `border-radius`).
2. Animation runs on the main thread during navigation, hydration, or data fetch → move to CSS/WAAPI.
3. Per-frame React `setState` inside rAF/scroll/pointer/drag handler.
4. Drag/scroll jank worsens as child count grows → inherited CSS variable mutated per frame.
5. Animated `filter: blur()` > 20px or Framer Motion < 14.2 shorthands on busy frames.
6. Only if 1–5 are clean and a 1px layer-handoff shift remains → add targeted `will-change: transform`.

**Automated multi-state verification**: run `node scripts/design/capture_states.mjs --url <dev-or-staging-url> --out-dir <dir>` to capture `375x812` & `1280x800` evidence across `default`, `dark`, `reduced-motion`, and `forced-colors` (with optional `--freeze-time <sec>` for deterministic animation frames).

---

## 11. Gesture-Driven UI & Direct Manipulation Physics

*(Adapted from `emilkowalski/skills` `gestures`, MIT — applies to drawers, bottom sheets, swipe-to-dismiss cards/toasts, drag-to-reorder, and hold-to-confirm controls.)*

- **Use Proven Sheet Primitives First**: Default to `@base-ui/react/drawer` (or Vaul if already installed) for drawers/sheets (momentum, velocity dismissal, snap points, focus trap, Escape-to-close); hand-roll gestures only when no library fits.
- **Two-Phase Split (Track vs Release)**:
  - **Track phase (pointer down)**: map position **1:1 to the pointer** via a motion value or direct `transform` write — **zero easing, zero spring, zero CSS transition** (`[data-swiping] { transition: none; }`), zero React `setState` per move, and zero inherited CSS variables on parents. Apply rubber-band resistance (`dragElastic ~ 0.2`) past boundaries instead of hard stops.
  - **Release phase (pointer up)**: finish custom drags with a **velocity-seeded spring** (for CSS-only full-width edge sheets, use `cubic-bezier(0.32, 0.72, 0, 1)` at `500ms`; override small floating drawers to `~200ms`). Dismiss on **distance (~40–50%) OR velocity flick** — never distance alone. Reserve subtle bounce (`0.1–0.3`) strictly for physical drag release (zero bounce when closed via a button), and keep snap-back fast.
- **Interruptibility & Linked Values**: **Never use CSS `@keyframes`** on anything a gesture can touch (`@keyframes` restart from zero and cannot be caught mid-flight; use springs or CSS transitions only). Derive linked backdrop opacity or background scale from the single drag progress value (`useTransform`) so mid-gesture reversal never drifts them apart.
- **Spatial Consistency, Hold Asymmetry & Touch Hygiene**:
  - Dismiss along the **same axis** the element entered (e.g. slides up from bottom -> swipe down to dismiss).
  - **Hold-to-delete / hold-to-confirm is asymmetric**: use **`linear`** timing while holding (honest time elapsed) and fast `ease-out` snap-back on early release.
  - Set axis-specific `touch-action` (`touch-action: pan-x` for vertical drag), exempt nested interactive/scroll children from initiating drag, enlarge small visual hit targets with an invisible `::before` hitbox (`>= 44×44px`), gate hover styles behind `@media (hover: hover) and (pointer: fine)` (prevents phantom touch hovers), and test on a real phone.
  - **Reduced motion**: keep 1:1 direct tracking (user-produced motion), but remove fling momentum, bounce, and decorative motion on release.

---

## 12. Route & Page Transitions (View Transitions API & App Router)

- **Prefer native View Transitions API for simple fades & shared-element morphs**: Use `@view-transition { navigation: auto; }` (MPA) or guard SPA updates with `if (document.startViewTransition)` (always keeping a direct navigation fallback where unsupported), and bind matching shared elements with `view-transition-name`.
- **Next.js App Router `AnimatePresence` exit pitfall**: `layout.tsx` persists across routes while `template.tsx` remounts per navigation. Framer Motion `exit` animations silently skip unless **(a)** `AnimatePresence` stays mounted above the changing route, **(b)** its direct `motion.*` child carries `key={pathname}`, and **(c)** the outgoing subtree freezes its `LayoutRouterContext` snapshot (note: internal Next.js context import paths can shift across upgrades) so the exiting view does not flash the incoming route's content mid-exit.
- **Pacing & reduced motion**: Keep `mode="wait"` route exits brisk (`200–350ms`) so navigation never feels blocked, skip enter animation on initial load (`initial={false}`), and degrade directional slides to a brief opacity crossfade under `prefers-reduced-motion: reduce`.

---

## 13. SVG Motion Craft

- **Zero-JS stroke draw-on**: Normalize stroked paths with `pathLength="1"` and animate `stroke-dasharray: 1; stroke-dashoffset: 1 -> 0` (no `getTotalLength()` measurement needed). Confirm exported icons/illustrations use genuine strokes (`fill="none"`) rather than outlined filled shapes, which cannot draw along a centerline.
- **Morphing & motion-along-path**: Only use CSS `d: path(...)` morphing when both shapes share identical command structure and point count; for arbitrary mismatched shapes, use a dedicated path interpolator (e.g. `flubber` or GSAP `MorphSVG`). For travel along curves, prefer CSS `offset-path` + `offset-rotate: auto` before reaching for JS frame loops.
- **DOM access & SVGO hygiene**: Inline `<svg>` directly in the DOM whenever CSS or JS targets internal elements (`<img>` blocks external CSS/JS control). When running SVGO on vectors slated for animation, explicitly disable `cleanupIds`, `removeViewBox`, `mergePaths`, and `convertShapeToPath` so animation hooks, coordinate boxes, and morphable paths are not stripped.

---
