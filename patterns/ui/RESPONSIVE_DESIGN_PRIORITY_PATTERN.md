# Responsive Design Priority Pattern: Mobile-First vs. Desktop-First

> **Module**: M04 (UI/UX Prototyping) & M06 (Development Execution)  
> **Source**: Curated responsive precedence rules + structural layout, shrink/overflow, container-query, and RTL/i18n expansion guardrails adapted from `jakubkrehel/skills` (`better-layout`, MIT).  
> **Scope**: Authoritative engineering rules determining viewport design and implementation precedence to prevent layout reflow regressions, inverted CSS overrides, and mobile ergonomics failures.

---

## 1. The Core Architectural Decision Rule

Selecting whether to design and implement **Mobile-First** or **Desktop-First** depends strictly on **User Input Density & Primary Task Context**, never developer convenience.

```text
[ Project Archetype Evaluation ]
               │
   ┌───────────┴───────────┐
   ▼                       ▼
High Density Canvas /   Standard Vertical Content /
Dense Data Table /      Consumer Web /
Complex Desktop Ops     SaaS Marketing / Portals
   │                       │
   ▼                       ▼
DESKTOP-FIRST           MOBILE-FIRST
(Design Precedence)     (Universal Default)
```

---

## 2. Decision Matrix by Software Archetype

| Archetype / Use Case | Design Precedence | Implementation (Code) Rule | Why This Strategy |
| :--- | :---: | :---: | :--- |
| **Consumer Apps, E-Commerce, Landing Pages, Blogs, Social** | **Mobile-First** | Tailwind Base (`w-full flex-col`) $\to$ `md:`/`lg:` expansion. | $\ge 70\%$ of end users browse on smartphones; forces ruthless content prioritization. |
| **SaaS Productivity & Management (Bookmarks, Notes, Task Lists)** | **Mobile-First** | Mobile Drawer/Bottom Nav $\to$ Persistent Desktop Sidebar (`lg:flex`). | Mobile use is frequent on-the-go; desktop expands into multi-pane layout. |
| **Accounting, Financial Ledgers, Dense ERP (TataBuku, FreePajak)** | **Desktop-First (Conceptual)** | Desktop Table $\to$ Mobile Stacked Key-Value Cards (`<table className="hidden md:table">`). | Core workflow requires wide monitors (10–15 columns); mobile serves as quick status checker. |
| **Interactive Canvases & Creative Tools (Whiteboards, Diagramming)** | **Desktop-First** | Fixed Desktop Stage $\to$ Mobile Read-Only / Zoom-Pan Viewport. | Precise multi-pointer / stylus manipulation requires large viewport canvas. |

---

## 3. Implementation Rules (Tailwind & CSS Execution)

### Rule A: The Mobile-First CSS Default (Zero Min-Width Overrides)
Tailwind CSS is fundamentally designed as mobile-first:
* Unprefixed utilities target mobile viewports (`320px–639px`).
* Media query prefixes (`sm:`, `md:`, `lg:`, `xl:`) strictly apply `min-width` expansions.
* ❌ **Prohibited Antipattern**: Writing desktop CSS by default and attempting to override with `max-md:` or `max-sm:` hacks. This causes bloated stylesheets and fragile cascading bugs.

### Rule B: Desktop Table to Mobile Card Reflow
When dealing with data-dense tables on mobile screens ($<640\text{px}$):
1. **Never Allow Unconstrained Horizontal Scroll**: Horizontal scrolling hides action buttons and critical status pills off-screen.
2. **Reflow into Stacked Cards**: Use dual-layout markup or CSS subgrid to transform table rows into compact cards on mobile viewports:
   ```tsx
   {/* Mobile Card View (< md) */}
   <div className="grid grid-cols-1 gap-3 md:hidden">
     {records.map((item) => (
       <div key={item.id} className="p-4 rounded-lg border border-border bg-card">
         <div className="flex justify-between font-semibold">
           <span>{item.title}</span>
           <StatusBadge status={item.status} />
         </div>
         <p className="text-sm text-muted-foreground mt-1">{item.details}</p>
       </div>
     ))}
   </div>

   {/* Desktop Table View (>= md) */}
   <table className="hidden md:table w-full">
     {/* Full data headers and rows */}
   </table>
   ```

### Rule C: Mobile Ergonomics Guardrails (Non-Negotiable)
1. **16px Minimum Input Font**: Form inputs MUST use at least `text-base` ($16\text{px}$) on mobile to prevent iOS Safari from automatically triggering disruptive viewport zooming.
2. **44px $\times$ 44px Minimum Tap Targets**: All buttons, links, and icon toggles must have at least $44\text{px}$ physical touch boundaries (`min-h-[44px] min-w-[44px]`).
3. **Zero Mobile Parallax**: Parallax scroll effects and heavy mouse-tracking animations are strictly disabled on viewports $<768\text{px}$ to conserve GPU memory and battery life.

---

## 4. Structural Layout, Shrink & Overflow Guardrails

### Grouping, Order & Overflow Cues
- **Group with space first (2× rule)**: gap between groups ≥ 2× gap within a group (e.g., `8px` inside → `≥16px` between); use background shapes second and divider lines last. Keep **1 primary action per view** and tuck `>3` secondary actions into a menu.
- **Borderless clearance**: leave `≥12px` between adjacent bordered/filled controls and `≥24px` between visible glyphs of borderless text/icon controls.
- **Visual order = DOM order**: never reorder meaningful content out of source sequence with CSS `order`, `row-reverse`, or arbitrary grid placement (breaks keyboard and screen-reader traversal).
- **Hint at hidden content**: off-screen horizontal strips must show a visible cue (e.g., next item peeking `16–32px` past the scroll edge or an explicit disclosure/scroll control).
- **Plan for translation growth**: short 1-word labels expand most when translated — size text containers with `max-width` / `min-height` (never fixed `width`/`height`) and allow rows to wrap.

### High-Frequency CSS Layout Bug Traps

| Bug Pattern | Required Fix |
| :--- | :--- |
| `grid-template-columns: … 1fr` on tracks with text or wide tables | Use `minmax(0, 1fr)` so long URLs/IDs cannot blow out the grid track |
| `truncate` / `overflow-wrap` on a flex child with no `min-width: 0` | Add `min-width: 0` on the flex child |
| `rounded-full` avatar, `<svg>` icon, or checkbox inside a flex row | Add `flex-shrink: 0` on the flex item so tight rows cannot squash circles into capsules |
| `width: 100vw` | Use `width: 100%` (`100vw` includes the desktop scrollbar and causes horizontal overflow) |
| `height: 100vh` on a full-height mobile pane | Use `100dvh` (and keep bottom actions in stable chrome because virtual keyboards resize only the visual viewport) |
| `@media (max-width: …)` inside a reusable component | Prefer `@container` on the parent — and give any flex/inline-block/absolute `container-type: inline-size` host a definite width so size containment does not collapse it to `0` |
| `env(safe-area-inset-*)` without `viewport-fit=cover` | Add `viewport-fit=cover` to `<meta name="viewport">`, otherwise insets resolve to `0`; pair physical `left`/`right` with `safe-area-inset-left/right` (plus `[dir="rtl"]` override) while using logical `*-inline-start/end` and `scroll-padding-block-start` everywhere else |

---

## 5. Context & Input-Method Adaptation Guardrails

*(Adapted from `pbakaus/impeccable` `adapt`, Apache-2.0 — adaptation is rethinking the experience for the target context, not scaling pixels.)*

- **Detect input capability, not just viewport width**: Touch laptops and keyboard-attached tablets break width-only assumptions. Combine content-driven breakpoints (`clamp()` + `min-width`) with capability queries — `@media (pointer: coarse)` for generous touch spacing vs `(pointer: fine)` for dense desktop controls, and `@media (hover: hover)` vs `(hover: none)` so essential functionality never depends on hover.
- **Adapt layout patterns per surface context**:
  - *Phone*: single-column thumb-zone controls, bottom sheets over cramped dropdowns, progressive disclosure (never hide core functionality behind `display: none` — hidden DOM/media still downloads).
  - *Tablet*: 2-column / master-detail layouts that adapt to portrait vs landscape and support both touch and pointer.
  - *Desktop*: enforce container `max-width` ceilings so layouts never stretch unreadable across ultrawide/4K displays; surface hover previews, keyboard shortcuts, and multi-column tables.
  - *Print (`@media print`)*: strip nav/footer/interactive chrome, use logical page breaks, and expand hidden sections/full URLs.
  - *Transactional Email*: `<= 600px` single-column, inline CSS, table-safe layout, obvious button CTAs, zero hover dependence.
- **Dual-axis verification for custom touch controls**: For custom sliders, drag handles, and horizontal strips, verify both **(a)** primary tap/drag completes end-to-end and **(b)** swiping along the page's orthogonal scroll axis scrolls the page without accidentally activating the control. State the evidence source explicitly (*emulated viewport / synthesized touch + browser engine / physical device*) — screenshots prove layout, never gesture behavior.
