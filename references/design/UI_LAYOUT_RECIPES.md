# UI Layout Recipes & Website Architecture Patterns

> **Purpose**: Concrete structural blueprints for common web & SaaS screen archetypes so prototypes and production UIs avoid generic 3-card hero slop and maintain clear visual hierarchy.
> **Usage**: Load during **M04 · UI/UX & Prototyping** when designing `SITEMAP.md` and `docs/design/screens/<role>/`.

---

## 1. SaaS Landing & Marketing Page

- **Above the Fold (`100vh` max)**: Asymmetric 2-column split (value proposition + primary CTA + single trust signal on left; real interactive product preview or live metric frame on right). Avoid centered generic gradient blobs.
- **Social Proof Strip**: 4–6 monochrome client logos or 1 concrete quantitative outcome (`"2,400+ invoices settled/month"`).
- **Problem → Mechanism → Outcome**: 3-step horizontal flow showing *before/after* workflow, not generic icon grids.
- **Pricing Section**: 2–3 tiers max, monthly/annual toggle, clear feature delta, 1 highlighted recommended plan, FAQ accordion below.
- **Footer**: Compact 3–4 columns (Product, Legal/UU PDP, Support, Status) — zero dead `#` links.

---

## 2. B2B Dashboard & Admin Shell

- **Shell Geometry**: Fixed left sidebar (`240px` desktop, collapsible drawer `<1024px`) + sticky topbar (`56px` height with breadcrumb, search trigger, user menu) + fluid main canvas (`max-w-[1440px]`, `24px` padding).
- **KPI Row**: Max 4 cards in 1 row (`grid-cols-1 sm:grid-cols-2 lg:grid-cols-4`). Each card shows: Label, Primary Metric (`tabular-nums`), Delta vs previous period, and 1 micro-sparkline or context line.
- **Primary Work Surface**: Split 2/3 main chart or active queue + 1/3 recent activity/alerts feed.
- **Density Rule**: Never nest cards inside cards more than 2 levels deep; use `1px solid var(--border)` instead of heavy drop shadows.

---

## 3. Dense Data Table / Inventory / POS View

- **Toolbar**: Search input (`debounce 250ms`), 2–3 custom dropdown filters (never raw `<select>`), primary "+ Create" button aligned right.
- **Table Anatomy**: Sticky header, `tabular-nums` for all numbers/IDR currency, right-aligned numeric columns, single-line truncated text with tooltip, row hover highlight, and explicit row actions menu (`...`).
- **States Required**:
  - **Loading**: Skeleton rows matching exact column widths (no spinner-only blank page).
  - **Empty (First-use)**: Illustration/icon + clear explanation + primary CTA.
  - **Empty (Filtered)**: `"No matching records"` + `"Reset filters"` button.
  - **Bulk Action Bar**: Appears only when `selectedCount > 0` (floating bottom bar or inline toolbar).

---

## 4. Multi-Step Checkout / Payment Flow (Midtrans / Xendit / QRIS)

- **Layout**: 2-column checkout (`60%` active step form on left, `40%` sticky order summary on right; stacked on mobile with collapsible summary).
- **Stepper**: Clear 3-step indicator (`1. Details → 2. Payment Method → 3. Confirmation`).
- **Payment State Machine**:
  - `PENDING` (QRIS code + countdown timer + manual `"Check Payment Status"` button)
  - `PAID` (Receipt summary + downloadable PDF/print + redirect CTA)
  - `EXPIRED / FAILED` (Clear reason + 1-click `"Retry Payment"` without re-entering form data).

---

## 5. Auth & Onboarding Flow

- **Auth Screen**: Centered `400px` card on clean neutral/subtle-grid canvas (or 50/50 split with product testimonial). Email + password with show/hide toggle, inline validation, loading state on submit button (`disabled` + spinner to prevent double-submit).
- **First-Run Empty Workspace**: Never drop a new user into an empty `0`-row table without guidance — show a 3-step checklist banner (`1. Configure profile → 2. Add first item → 3. Invite/test`) that dismisses once completed.

---

## 6. Mobile & Touch Breakpoint Guardrails

- Minimum tap target: `44x44px` for all buttons, tabs, and table row triggers.
- Tables on `<640px`: convert to stacked summary cards or allow horizontal scroll with sticky first column.
- Modals on `<640px`: render as bottom sheets (`rounded-t-2xl`) rather than cramped centered boxes.
