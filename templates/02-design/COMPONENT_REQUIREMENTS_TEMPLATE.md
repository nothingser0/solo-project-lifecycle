# Component Requirements & UI Pattern Analysis (WCAG 2.2 AA)

> **Purpose**: Map `SCOPE_STATEMENT.md` features and `SITEMAP.md` routes to concrete UI interaction patterns, atomic primitives, and composite components BEFORE drafting `DESIGN.md`.
> **Standard**: Strict WCAG 2.2 Level AA compliance, anti-slop nomenclature parity, and domain-grounded interaction states.
> **Architecture Reference**: Aligns directly with `patterns/ui/UI_COMPONENT_TAXONOMY.md` (Primitives, Standard Composites, Domain Organisms) and `patterns/ui/MOTION_DESIGN_TAXONOMY.md`.
> **Anti-Slop Law**: You are building an APPLICATION, NOT a standalone public component library. Inventory ONLY components that map directly to in-scope P0/P1 features. Zero speculative components, zero 3D/physics toys, zero unrequested chatbot panels. The component showcase (`docs/design/components/index.html`) MUST be 100% interactive (functional modal triggers, popover dropdowns, tabs, toast notifications via shared `app.js`); zero inert/zombie HTML showcases.
> **Output**: `docs/specs/COMPONENT_REQUIREMENTS.md`

---

## 1. Metadata & Scope Alignment

- **Project**: [Project Name]
- **Date**: [YYYY-MM-DD]
- **Author / Designer**: [Your Name]
- **Scope Reference**: `docs/pm/SCOPE_STATEMENT.md` (v1.0)
- **Sitemap Reference**: `docs/specs/SITEMAP.md` (v1.0)
- **Accessibility Target**: **WCAG 2.2 Level AA** (Tested & Mathematically Verified)
- **Scope Alignment Affirmation**:
  - [ ] All features analyzed below are strictly in-scope (P0/P1) in `SCOPE_STATEMENT.md`.
  - [ ] Zero unrequested "nice-to-have" components added without direct feature justification.

---

## 2. Feature → UI Pattern Mapping & Domain Edge Cases

*Map each in-scope feature to interaction patterns. Every named component MUST match 100% with the inventory in Section 3.*

### Feature 1: [Feature Name, e.g., POS Cashier Checkout / Employee Check-In]
- **Scope ID**: [e.g., F-04]
- **User Story**: As a [role], I want to [action], so that [benefit].
- **Role Access & Permissions**:
  - **Allowed Roles**: [e.g., Cashier (Operator), Store Manager, Owner]
  - **UI State per Role**:
    - Operator: Full access to cashier workflow; discount > 15% triggers supervisor approval.
    - Store Manager: Full access; can approve discount overrides and view shift total.
    - Customer: No access (route forbidden).
- **UI Patterns Needed**:
  - [Pattern 1, e.g., Split dual-panel catalog & cart layout]
  - [Pattern 2, e.g., Quick SKU/Barcode search with autofocus]
  - [Pattern 3, e.g., Modal confirmation for payment execution]
- **User Interaction Sequence**:
  1. User triggers action → System provides immediate visual/tactile feedback.
  2. User inputs data → System performs inline validation on blur.
  3. User submits → Primary button enters loading state, action executes, success toast/modal fires.
- **Edge Cases & Domain Scenarios**:
  - **Empty State**: [e.g., Cart is empty → show illustration + "Scan barcode or tap product to start"]
  - **Error State (Screen-Level)**: [e.g., Network/API failure → show alert card with retry CTA]
  - **Domain Exception Mitigation**: [e.g., If system stock reaches 0 but physical goods exist on shelf → provide warning badge with supervisor override rather than rigidly blocking cashier queue]
- **Key Components Used**:
  - `Button`, `Input`, `SearchInput`, `Card`, `Table`, `Modal`, `Toast`, `Badge`, `PermissionGate`, `SupervisorOverrideModal` (Names must match Section 3 exactly)

---

### Feature 2: [Feature Name, e.g., Stock Opname & Adjustment / Leave Request]
- **Scope ID**: [e.g., F-03]
- **User Story**: As a [role], I want to [action], so that [benefit].
- **Role Access & Permissions**:
  - **Allowed Roles**: [e.g., Staff / Operator, Manager, Auditor]
  - **UI State per Role**:
    - Staff: Blind physical count form only (expected inventory count hidden).
    - Manager: Discrepancy report + two-person approval drawer for adjustments > Rp 1.000.000.
    - Read-Only Auditor: View-only history log; submit/approve buttons hidden.
- **UI Patterns Needed**:
  - [Pattern 1, e.g., Form with blind physical count input]
  - [Pattern 2, e.g., Discrepancy indicator badge with arithmetic sign]
  - [Pattern 3, e.g., Two-person review drawer for adjustments > threshold]
- **Domain Edge Cases**:
  - [e.g., Blind count pattern prevents bias by hiding expected quantities until count is submitted]
- **Key Components Used**:
  - `FormField`, `Input`, `Select`, `Badge`, `ConfirmDialog`, `Toast`

---

## 3. Official Component Inventory (Strict Three-Tier Categorization & Sequential CMP IDs)

*Consolidated, deduplicated inventory. Every component used in Section 2 must be tabulated here with a permanent sequential identifier (`CMP-01` to `CMP-NN`).*

> **MANDATE: Component-by-Component Build, Primitive Composition Lock & Human ACC**:
> 1. **Zero Bulk Dumping**: Generating all components in a single monolithic write_file is strictly prohibited. The agent MUST construct components sequentially (`CMP-01` -> `CMP-02` -> ...).
> 2. **Per-Component Showcase**: Each component must be rendered with all states (Default, Hover, Active tactile scale `0.98`, Focus-visible `ring-2`, Disabled, Loading spinner) in `docs/design/components/index.html` (or modular `cmp-xx-[name].html`) using shared classes in `docs/design/shared/css/styles.css`.
> 3. **Blocking Stop & ACC**: After finishing each component (or tier batch), the agent MUST halt (`STOP & END TURN`) and ask for human review. The human tests hover/active interactions in the browser and provides written `ACC`.
> 4. **100% Showcase Parity**: ALL components inventoried below (§3.1 Primitives, §3.2 Standard Composites, and §3.3 Benchmark/Domain Organisms) MUST be rendered as functionally interactive instances before any prototype screen (`docs/design/screens/`) can be assembled. Generating a hollow showcase of only 5–6 basic form elements while omitting the rest of the requirements is STRICTLY FORBIDDEN as incomplete AI slop.
> 5. **Primitive Composition Lock (Zero Ad-Hoc Re-Styling)**: Before writing any Composite (`CMP-10..20`) or Organism (`CMP-21+`) in a new turn, the agent MUST re-read `docs/design/shared/css/styles.css` and `CMP-01..09`. Every button, input, textarea, select/popover, badge, icon, and avatar inside `CMP-10..NN` MUST reuse the exact CSS classes and markup from `CMP-01..09` cited in its `Composition Structure` column. Inventing unapproved button colors (e.g. an arbitrary gray button in `CMP-12` when `CMP-01` only defines white/outline and primary) or custom input/select background fills is STRICTLY FORBIDDEN. If a composite genuinely needs a new variant, add and obtain human `ACC` for it in `CMP-01..09` first.

### 3.1 Primitives (Atomic Components)

| CMP ID | Component Name | Canonical Classes & Variants | Interactive States | Usage Justification |
|:------:|:---------------|:-----------------------------|:-------------------|:--------------------|
| `CMP-01` | `Button` | `.btn` + active variants only: `.btn-primary`, `.btn-secondary`, `.btn-outline`, `.btn-ghost`, `.btn-destructive`, `.btn-inverse` (`.btn-sm` modifier) | default, hover, active (`scale-[0.98]`), focus, disabled, loading | Form actions, dialog triggers, checkout submission, table pagination |
| `CMP-02` | `Input` | `.input` (text, email, password, search, numeric) | default, hover, focus (`ring-2`), error, disabled | Data entry across all forms; uses `inputmode="numeric"` for currency |
| `CMP-03` | `Textarea` | `.textarea` (standard) | default, hover, focus, error, disabled | Notes, adjustment reasons, address fields |
| `CMP-04` | `Select / PopoverMenu` | `.select-popover` + `.select-trigger` (custom floating popover; zero raw native select) | closed, open, focused, selected, disabled | Categories, units, floor filter pickers; requires rounded-2xl container & shadow-xl |
| `CMP-05` | `Badge` | `.badge` + `.badge-neutral`, `.badge-success`, `.badge-warning`, `.badge-destructive`, `.badge-info` | default, interactive hover (optional) | Status flags, stock levels, role indicators |
| `CMP-06` | `Checkbox / Switch` | `.checkbox`, `.switch` | unchecked, checked, indeterminate, disabled | Multi-item selection, agreement terms, feature toggles |
| `CMP-07` | `LoadingSpinner`| `.spinner` — sm (16px), md (24px), lg (32px) | animated spin | Async indicators, submit buttons |
| `CMP-08` | `Icon` | `.icon` — Lucide SVG (standardized family, stroke-1.75) | default | Visual cues paired with text (never color alone, zero emoji) |
| `CMP-09` | `Avatar` | `.avatar` — photo circular, counter badge | default, ring offset | Tenant, staff, and admin identity representation |

### 3.2 Standard Composites

| CMP ID | Component Name | Composition Structure (Composed CMPs) | Usage Justification |
|:------:|:---------------|:--------------------------------------|:--------------------|
| `CMP-10` | `FormField` | Label (`.form-label`) + `CMP-02` (`.input`) / `CMP-03` (`.textarea`) / `CMP-04` (`.select-popover`) + Error (`.form-error` ≥13px) + Hint | Standardized form wrapper with accessible aria associations |
| `CMP-11` | `Card` | `.card` (CardHeader + CardTitle + CardContent + CardFooter; footer actions use `CMP-01`, status uses `CMP-05`) | Content containers, dashboard metric tiles, list cards |
| `CMP-12` | `Table` | `.table-container` (TableHeader + TableBody + TableRow + TableCell + TablePagination using `CMP-01 .btn .btn-sm .btn-outline` / `.btn-primary`, `CMP-05 .badge`, `CMP-08 .icon`) | Tabular data records; reflows to stacked cards on mobile (<640px) |
| `CMP-13` | `Modal` | `.modal-dialog` (DialogBackdrop z-40 + DialogContent z-50 + DialogClose via `CMP-01 .btn .btn-ghost` + `CMP-08 .icon`) | Focused interactive overlays with focus-trap and Esc handler |
| `CMP-14` | `ConfirmDialog`| `CMP-13` (`Modal`) + `CMP-08` (`.icon`) + Title + Description + `CMP-01` (`.btn-outline` Cancel / `.btn-destructive` Confirm) | Destruction / void confirmations |
| `CMP-15` | `Toast` | `.toast` (ToastContainer z-60 + ToastItem triad tokens + `CMP-08 .icon` + Close via `CMP-01 .btn .btn-ghost` or optional `CMP-01 .btn-outline` Retry) | Action feedback; error & offline toasts have NO auto-dismiss |
| `CMP-16` | `EmptyState` | `.empty-state` (`CMP-08 .icon` / Illustration + Heading + Description + `CMP-01 .btn-primary` CTA) | Rendered when collections contain 0 records |
| `CMP-17` | `SearchInput` | `CMP-02` (`.input`) + `CMP-08` (`.icon` search) + ClearButton (`CMP-01 .btn .btn-ghost`) | Filterable headers, product lookup |
| `CMP-18` | `PermissionGate` | Role/Permission wrapper around any `CMP-xx` | Client-side visual gating aligned with RBAC rules |
| `CMP-19` | `SupervisorOverrideModal` | `CMP-13` (`Modal`) + `CMP-10` (`FormField` + `CMP-02 .input` PIN + `CMP-03 .textarea` Reason) + `CMP-01` (`.btn-outline` / `.btn-primary`) | Manager overrides for privileged actions exceeding operator limits |
| `CMP-20` | `AuditActionBadge` | `CMP-05` (`.badge`) + Tooltip (Author, Timestamp, IP) | Displays identity & role for high-liability modifications |

### 3.3 Benchmark Signature Organisms & Domain Composites (MANDATORY PORTING)

> **MANDATE: Benchmark Transfer**: Every Benchmark Signature Organism identified in `docs/design/inspiration/notes.md` (§4) MUST be explicitly listed below with its composition structure and interaction states.
> Generating a component showcase (`docs/design/components/index.html`) that only renders generic form primitives (buttons, inputs, tables) while omitting the benchmark's signature visual organisms is STRICTLY FORBIDDEN as AI slop.

| CMP ID | Component Name | Source / Benchmark Organism | Composition Structure & Interaction (Composed CMPs) |
|:------:|:---------------|:----------------------------|:----------------------------------------------------|
| `CMP-21` | `[SignatureOrganism1]` | `notes.md` §4 Organism 1 (e.g., `HeroMetricBanner`) | `CMP-11` (`.card-hero`) + `CMP-05` (`.badge`) + MediaThumbnail + `CMP-01` (`.btn .btn-inverse` / `.btn-primary` CTA) |
| `CMP-22` | `[SignatureOrganism2]` | `notes.md` §4 Organism 2 (e.g., `RadialProgressGauge`) | SVG Radial Gauge / Segmented Progress + Center Metric + `CMP-05` (`.badge`) |
| `CMP-23` | `[SignatureOrganism3]` | `notes.md` §4 Organism 3 (e.g., `NavPillFilterBar`) | NavPillsContainer + `.nav-pill` ActivePillButton (rounded-full) + `CMP-05` (`.badge`) |
| `CMP-24` | `[SignatureOrganism4]` | `notes.md` §4 Organism 4 (e.g., `MediaPropertyCard`) | `CMP-11` (`.card-property`) + MediaContainer (16:10) + `CMP-05` (`.badge`) + Title + SpecGrid + PriceTag + `CMP-01` CTA |
| `CMP-25` | `[DomainOrganism1]` | Domain-Specific (e.g., `POSCartDock`) | `CMP-11` (`.card`) + `CMP-17` (`SearchInput`) + `CMP-01` (`.btn-primary` Pay CTA); split on desktop, sticky bottom dock on mobile (<768px) |
| `CMP-26` | `[DomainOrganism2]` | Domain-Specific (e.g., `CurrencyInput`) | Extends `CMP-02` (`.input.currency-input`) with `inputmode="numeric"`, live thousand-separator dot formatting, no browser float spinners |

---

## 4. Priority Screen 5-State Matrix

*Document the 5 structural states for all P0 data-driven screens. Crucial: Field validation errors are inline form states, NEVER screen-level error states.*

| Screen ID | Screen Name | 1. Default (Idle) | 2. Loading Skeleton | 3. Success | 4. Screen Error (500/Net) | 5. Empty State |
|:----------|:------------|:------------------|:--------------------|:-----------|:--------------------------|:---------------|
| `SCR-001` | Dashboard | KPI cards with live values | Pulsing gray skeleton cards (3 cards) | Values refreshed smoothly | Error banner + "Muat Ulang" retry button | "Belum ada transaksi hari ini" |
| `SCR-002` | Product Catalog | Search bar + product data table | Table header + 5 skeleton row bars | Row updated / toast notification | Red card with retry button | "Belum ada produk" + "Tambah Produk" CTA |
| `SCR-003` | POS Checkout | Split catalog + active cart | Skeleton grid on product tiles | Green transaction modal + receipt print | Offline warning banner + local cache fallback | Cart empty illustration + instructions |
| `SCR-004` | Stock Opname | Adjustment list & filter bar | Skeleton list items | Opname saved + status badge | Connection failure alert | "Belum ada riwayat adjustment" |

---

## 5. Calibrated Accessibility Protocol (WCAG 2.2 Level AA Enforcement)

### 5.1 Anti-Disabled Pristine Rule
- Form submission buttons **MUST NOT** be `disabled` while the form is untouched/pristine.
- **Rationale**: Disabled buttons prevent users from discovering required fields or understanding form requirements.
- **Behavior**: Clicking the enabled submit button on an incomplete form triggers validation immediately, scrolls smoothly, and **auto-focuses the first invalid field** with descriptive error text.

### 5.2 Timing Adjustable (WCAG 2.2.1)
- **Error Toasts & Offline Alerts**: **STRICTLY FORBIDDEN to auto-dismiss**. They must remain visible until the user explicitly dismisses them or the error condition is resolved.
- **Success & Informational Toasts**: Allowed to auto-dismiss after ≥ 5000ms, with timer pause on hover or keyboard focus.

### 5.3 Focus Not Obscured (WCAG 2.4.11)
- Sticky top bars (`z-10`) and fixed bottom checkout bars (`z-20`) must not obscure focused inputs.
- **Enforcement**: Containers must declare CSS `scroll-padding`:
  ```css
  html, body, .scroll-container {
    scroll-padding-top: 80px;    /* Height of sticky navbar + offset */
    scroll-padding-bottom: 96px; /* Height of bottom action bar + offset */
  }
  ```

### 5.4 Form Error Text Readability
- Error message text associated with input fields (`aria-describedby`) **MUST be at least 13px** (`text-xs md:text-sm`).
- Error text color **MUST achieve ≥ 4.5:1** contrast against background (e.g., `#B91C1C` / `#991B1B` on white = 5.6:1+).
- Every error state pairs color with an alert icon and explicit text explanation.

### 5.5 Zero Raw Browser Alerts (`alert()`, `confirm()`, `prompt()`)
- **Strict Prohibition**: Invoking native browser OS dialogs (`window.alert()`, `alert()`, `window.confirm()`, `confirm()`, `prompt()`) is STRICTLY PROHIBITED as amateur AI slop.
- **Standard Replacements**:
  - **System Feedback & Notifications**: Implement custom design-calibrated `Toast` notifications (e.g. Sonner, hot-toast) with soft shadows (`shadow-lg`), rounded corners (`rounded-xl`), and explicit SVG status icons.
  - **Confirmations & Destructive Actions**: Implement custom `ConfirmDialog` or `Modal` components featuring smooth entrance animations (`zoom-in-95`), backdrop blur (`backdrop-blur-sm`), accessible focus trap, and explicit Confirm / Cancel action buttons.

---

## 6. Multi-User & Role-Aware Component Protocols

### 6.1 Defense-in-Depth Principle
- **Client-side UI gating is strictly ergonomic, NEVER security**: Hiding or disabling buttons using `PermissionGate` improves user experience, but every underlying API route, Server Action, and database mutation MUST enforce independent server-side RBAC authorization.

### 6.2 Three-Tier Permission States
1. **Hidden from DOM**: For routes or major UI sections completely unauthorized for the active role (e.g., billing settings hidden from cashiers). Ensures zero accidental DOM inspection exposure.
2. **Disabled with Explanatory Tooltip**: For actions that the user can see exist within the workflow but lacks privilege to execute (e.g., "Minta persetujuan Supervisor untuk diskon > 15%").
3. **Privileged Escalation Trigger**: Instead of hard-failing, interactive workflows trigger `SupervisorOverrideModal` allowing a manager to authenticate inline without disrupting current user session.

---

## 7. Technical Specifications & Unified Z-Index Scale

### 7.1 Modern Font Loading & Breakpoints
- **Font Module**: Use `next/font/google` (Inter, JetBrains Mono). The deprecated package `@next/font/google` is **strictly prohibited**.
- **Keyboard Accessibility & Focus Discipline**:
  - `outline: none` without a visible replacement is strictly prohibited.
  - All interactive elements (buttons, links, inputs, dialog triggers) MUST implement high-contrast `focus-visible:ring-2 focus-visible:ring-offset-2 focus-visible:ring-primary` styling to support rapid keyboard navigation.
- **Standardized Responsive Breakpoints**:
  - `sm`: 640px (Mobile landscape / compact cards)
  - `md`: 768px (**Definitive switch point** between Mobile Bottom Navigation / Drawer and Desktop Sidebar / Two-Panel layouts)
  - `lg`: 1024px (Standard tablet desktop)
  - `xl`: 1280px (Wide desktop viewports)

### 7.1.1 Responsive UI Reflow Rules (Mobile vs Desktop)

*To prevent broken layouts on touch and mobile screens (<768px):*

| Component | Desktop Behavior (≥ 768px) | Mobile Behavior (< 768px) | Anti-Pattern to Avoid |
| :--- | :--- | :--- | :--- |
| **Data Table** | Multi-column table with horizontal scroll fallback | Reflows into **Stacked Cards** (Key-Value pairs with primary action button) | ❌ Unstyled horizontal scrollbars on mobile viewport |
| **Modal / Dialog** | Centered floating dialog window (`z-50 max-w-lg`) | Converts to **Bottom Sheet / Drawer** swipeable to close | ❌ Tiny centered popup with unreachable "X" button on mobile |
| **Filters / Toolbar** | Inline horizontal row with dropdowns & search bar | Collapses into single **"Filter" trigger button** opening a Filter Drawer | ❌ 5 stacked select boxes taking up half the mobile screen |
| **Action Controls** | Inline text + icon buttons per row | Truncates to **3-Dot Action Menu** (`DropdownMenu`) or bottom action bar | ❌ Cluttered row with 4 icon buttons causing tap collisions |
| **Navigation** | Sticky Left Sidebar (240px width) | Collapses to **Bottom Navigation Bar** (max 5 tabs) or Top Hamburger Drawer | ❌ Fixed desktop sidebar occupying 70% of screen width |

---

## 7.3 Micro-Copywriting & Tone of Voice Standards (Anti-Slop UX)

*Generic placeholder text destroys UX credibility. All UI copy MUST adhere to these conversational standards:*

### A. Action Buttons (Verbs Over Generic Labels)
- ❌ **BANNED**: *"Submit"*, *"OK"*, *"Click Here"*, *"Action"*, *"Yes"*, *"Lanjutkan"*
- ✅ **REQUIRED**: Specific action verbs naming the entity:
  - *"Simpan Perubahan"* (bukan *"Simpan"*)
  - *"Terbitkan Faktur"* (bukan *"Submit"*)
  - *"Hapus Pelanggan"* (bukan *"OK"*)
  - *"Proses Pembayaran"* (bukan *"Bayar"*)

### B. Empty States (3-Part Formula)
*Every empty view MUST contain: 1) Friendly icon/illustration, 2) Clear explanatory title, 3) Actionable trigger CTA:*
```text
[ Icon: Empty Box / Document Stack ]
Title: "Belum Ada Faktur Tercatat"
Description: "Buat faktur pertama Anda untuk mulai mengirim tagihan ke pelanggan dan memantau status pembayaran."
CTA Button: [ + Buat Faktur Baru ]
```
- ❌ **BANNED**: *"No data found"* / *"Data Kosong"* (dead-end with no recovery action).

### C. Actionable Error Messages (Cause + Solution)
*Error messages must never blame the user or use raw technical exceptions:*
- ❌ **BANNED**: *"Error 500: Internal Server Error"* / *"Terjadi kesalahan sistem"* / *"Input tidak valid"*
- ✅ **REQUIRED**:
  - **Network Failure**: *"Gagal memuat data karena koneksi terputus. Periksa jaringan internet Anda lalu tekan [ Coba Lagi ]."*
  - **Validation Failure**: *"Nomor WhatsApp harus diawali 08 atau 62 (contoh: 081234567890)."*
  - **Permission Failure**: *"Akun Anda (Staf Kasir) tidak memiliki izin menghapus transaksi. Hubungi Supervisor untuk otorisasi."*

---

## 7.4 Behavioral UX & Cognitive Load Reduction Patterns

*Derived from BJ Fogg Behavior Model & Nudge Theory to eliminate decision fatigue and cognitive overhead:*

### A. "Default Everything" (Zero-Friction Sensible Defaults)
*Users should never face an empty canvas or blank form state where sensible defaults exist:*
1. **Date Filters**: Pre-select *"Hari Ini"* (for operations/POS) or *"30 Hari Terakhir"* (for analytics), never blank.
2. **Payment Method**: Pre-select the lowest-friction method (e.g., *"QRIS"* in Indonesia, or previous payment method used).
3. **Quantity Fields**: Default to `1`, never `0` or empty.
4. **Currency Entry**: Default to active local currency (`IDR / Rp`) with auto-focused numeric keypads (`inputmode="numeric"`).

### B. "One Primary Action per View" (Clear Decision Hierarchy)
*To prevent choice overload (Hick's Law):*
- Every screen, card, or modal dialog MUST contain **EXACTLY ONE Primary Button** (solid high-contrast background).
- All alternative actions MUST be visual tiers below:
  - *Secondary Actions*: Outline / Ghost button (e.g., *"Batal"*, *"Simpan Draf"*).
  - *Destructive Actions*: Muted red outline with two-step confirmation dialog.
  - *Tertiary Actions*: Plain text link.

### C. Progress Visibility & Immediate Feedback (Nir Eyal Hook Reward)
1. **Multi-Step Wizards**: Display clear progress steps (e.g., *"Langkah 2 dari 3: Konfirmasi Alamat"*) with completed steps visually checked.
2. **Instant Micro-Feedback**: Inline field validations trigger immediately on `blur`; successful actions trigger instant toast notifications (<100ms) before network background completion.
3. **Make Progress Visible**: In long processes (imports, uploads, audits), show real percentage progress bars (`Progress` component), never endless spinning wheels without time estimates.

## 7.5 Strict Unified Z-Index Hierarchy
*To prevent modal dropdown collisions, combobox clipping, and sticky bar bleed-through:*

```css
:root {
  --z-canvas: 0;             /* Base content layer */
  --z-sticky-nav: 10;        /* Sticky top navigation bar */
  --z-floating-action: 20;   /* Floating action button / POS cart dock */
  --z-page-dropdown: 30;     /* Page-level dropdowns, select menus, popovers */
  --z-modal-backdrop: 40;    /* Backdrop dimming overlay */
  --z-modal-dialog: 50;      /* Dialog window, Sheet drawer */
  --z-modal-dropdown: 55;    /* Dropdowns/comboboxes rendered INSIDE modal portals */
  --z-toast: 60;             /* Global toast notification stack */
  --z-payment-gateway: 999999; /* Third-party payment iframes (Midtrans Snap, Stripe) */
}
```

---

## 8. Regulatory Compliance & Local Domain Policies

*Document sector-specific statutory rules and legal liability disclaimers:*

### 8.1 Statutory Calculation Rules (Domain-Specific)
- **Retail / SME Tax (PP 55/2022 jo. PP 20/2026)**:
  - Model PPh Final 0.5% with the **Rp 500.000.000/year** gross revenue threshold for individual taxpayers (Wajib Pajak Orang Pribadi).
  - Explicitly define Non-PKP status (zero PPN calculation).
- **HRIS / Payroll (PP 58/2023 & PMK 168/2023)**:
  - Model PPh 21 TER (Categories A, B, C) and BPJS deductions.

### 8.2 Mandatory Financial & Operational Disclaimers
Display persistent in-app disclaimers:
1. *"Perhitungan ini bersifat estimasi operasional dan tidak menggantikan pelaporan resmi pada regulator atau nasihat profesional bersertifikasi."*
2. *"Pengguna bertanggung jawab penuh atas kebenaran data fisik dan transaksi yang diinput ke dalam sistem."*

---

## 9. Next.js / Modern SSR Component Splitting Strategy (Server vs Client Map)

*Strict boundary guidelines to prevent root-level `'use client'` performance degradation:*

| Component Type | Archetype | Directives | Rationale |
| :--- | :--- | :--- | :--- |
| **Server Component (RSC)** | Layout shells, static text, data tables, detail views, SEO/OG blocks | Default (No directive) | Zero client bundle size; direct DB/fetch access without API waterfalls. |
| **Client Component (Leaf)** | Modals, dropdowns, form inputs, interactive tabs, toast triggers | `'use client'` on leaf only | Push client state to the furthest edges of the component tree. |
| **Mutation Form** | Checkout forms, settings forms, CRUD submit buttons | `'use client'` + `useActionState` | Manages `isSubmitting` pending states, optimistic updates, and input focus. |

- **Golden Rule**: Never put `'use client'` at the page route level (`app/**/page.tsx`). Page routes must remain Server Components that fetch data and pass props down to interactive leaf components.

---

## 10. Agent Validation Checklist (Step 0 Exit Gate)

*Before completing Step 0 and proceeding to `DESIGN.md`, the agent MUST verify:*

- [ ] **1. Nomenclature Parity**: 100% of component names referenced in Section 2 exist in Section 3 inventory table.
- [ ] **2. Multi-Role RBAC Alignment**: Every feature in Section 2 defines explicit permissions and UI states across roles from `SCOPE_STATEMENT.md`.
- [ ] **3. Anti-Disabled Pristine**: Form submit buttons are NOT disabled in pristine state (validation triggers on click with auto-focus).
- [ ] **4. Non-Dismissing Errors**: Error toasts and offline reconnection alerts are configured without auto-dismiss (manual close required).
- [ ] **5. Numeric Input Optimization**: All monetary/currency inputs use `inputmode="numeric"` and NEVER `type="number"`.
- [ ] **6. Z-Index Layer Integrity**: Modal dropdowns/comboboxes (`--z-modal-dropdown: 55`) are layered higher than the dialog itself (`--z-modal-dialog: 50`).
- [ ] **7. Accessible Error Typography**: All form error text is minimum 13px with ≥ 4.5:1 contrast against the card background.
- [ ] **8. Primitive Composition Lock**: All §3.2 Composites and §3.3 Organisms explicitly reference and reuse `CMP-01..09` classes/variants with zero ad-hoc button, input, or select restyling.
