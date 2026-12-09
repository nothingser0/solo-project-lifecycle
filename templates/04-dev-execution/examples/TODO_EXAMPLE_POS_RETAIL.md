# TODO.md — Worked Domain Example (Retail POS / Kasir UMKM — Next.js 15 + Supabase)

> **Purpose**: Concrete worked example of `templates/04-dev-execution/TODO_TEMPLATE.md` showing atomic task sizing (1 entity/endpoint/screen per task, zero lazy bundling), strict `DB → AUTH → BE → UI → FE (+ Live Wire-Up)` dependency order, `Read First`, `Contract Lock`, `API / Data Binding`, and `Exports / Handoff`.
> **Rule**: Never copy this POS domain into unrelated projects — generate your project's own `TODO.md` from your locked `FSD.md` & `SITEMAP.md`.

---

## 0. Locked Stack Command Map

| Slot | Locked Value |
| :--- | :--- |
| **Skill Repo Path** | `../solo-project-lifecycle` *(replace with your local skill repo path)* |
| **Locked Stack** | `Next.js 15.2 (App Router) + TypeScript Strict + Tailwind v4 + Supabase PostgreSQL 16` |
| **Migrations / Schema Dir** | `supabase/migrations` (`supabase/seed.sql`) |
| **Backend / API Dir** | `src/actions` & `src/app/api/v1` |
| **UI Primitives / Shared Dir** | `src/components/ui` & `src/components/shared` |
| **Screens / Pages Dir** | `src/app` |
| **Dev Server & Base URL** | `pnpm dev` · `http://localhost:3000` |
| **Typecheck / Static Check** | `pnpm tsc --noEmit` |
| **Test / Build Command** | `pnpm test` · `pnpm build` |

### 0.1 Live Execution Pointer (Updated by Agent After Every Turn)

- **Active Sprint**: `Sprint 0: Environment Audit & Specs Pre-Read`
- **Next Task**: `M06-SETUP-01`
- **Completed**: `0 / 22`
- **Active Blocker**: `None`
- **Last Human Commit**: `initial`

### 0.2 Human Execution Cheat Sheet

- **Pre-Approval Audit (STEP 5)**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" --audit-todo`
- **Start 1 Task**: *"Kerjakan `<TASK_ID>` di TODO.md. Baca Read First + Exports dari Depends, tampilkan Pre-Code Fact Check 5 baris dulu, implementasi hanya dalam batas Files:, lalu jalankan verify-task + Verify, isi Exports / Handoff, dan STOP."*
- **Fresh Chat (tiap ganti Sprint)**: *"Baca ./AGENTS.md, ./DESIGN.md, dan §0 + §0.1 di ./TODO.md, lalu kerjakan Next Task sesuai protokol."*
- **Approve / Reject**: *"acc, centang [x] dengan Approved hari ini atas nama <Namamu>, update §0.1, lalu lanjut task berikutnya."* / *"belum cocok: <detail>. Perbaiki di task yang sama, re-run verify-task + Verify, dan STOP."*

---

## Sprint 0: Environment Audit & Specs Pre-Read (MANDATORY FIRST)

- [ ] **M06-SETUP-01: Local Environment, DB Connectivity & Version Lock Audit**
  - **Files**: `.env.local`, `RUNBOOK_LOCAL.md`
  - **Read First**: `docs/specs/FSD.md` (§Stack Lock), `./AGENTS.md`, `./.env.example`
  - **Must Reuse**: Existing Next.js scaffold from M06 STEP 1 and `./.env.example`
  - **Depends**: None (M06 STEP 1–3 completed)
  - **Contract Lock**: `next` 15.2.x matches FSD; `./AGENTS.md` upgraded (≥500B); `_scaffold/` deleted; Supabase local/dev DB reachable; Confirm Email disabled in local auth config.
  - **Action**: Populate `.env.local`, verify Supabase DB ping, confirm `_scaffold/` is gone, and document exact local boot/reset commands in `RUNBOOK_LOCAL.md`.
  - **Out of Scope**: Do NOT re-run `create-next-app`; no schema migrations, APIs, or UI pages.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-SETUP-01 && "../solo-project-lifecycle/scripts/verify/verify-framework-version.sh" && pnpm dev`
  - **Expected**: Version gate exit 0, `http://localhost:3000` returns HTTP 200, DB ping succeeds.
  - **Source trace**: `N/A — M06 STEP 1–3 audit`
  - **Human Check**: Run `pnpm dev` in your terminal, open `http://localhost:3000`, confirm zero errors and clean Ctrl-C exit.
  - **Exports / Handoff**: `Base URL http://localhost:3000; Supabase DB local port 54322`
  - **Evidence**: `<raw command output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-SETUP-02: Brand Assets & Static Identity Wiring**
  - **Files**: `public/brand/*`, `src/app/layout.tsx`
  - **Read First**: `./DESIGN.md`, `docs/design/brand/`, `docs/specs/LOGO_DESIGN_BRIEF.md`
  - **Must Reuse**: Approved SVGs (`logo.svg`, `favicon.svg`, `logo-horizontal.svg`, `logo-dark.svg`) from `docs/design/brand/`
  - **Depends**: `M06-SETUP-01`
  - **Contract Lock**: `svg_audit.py` 0 FAIL; fonts from `./DESIGN.md` loaded via `next/font/google`.
  - **Action**: Copy approved brand SVGs into `public/brand/` and register font variables in `src/app/layout.tsx`.
  - **Out of Scope**: No UI components or pages.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-SETUP-02 && python3 "../solo-project-lifecycle/scripts/design/svg_audit.py" docs/design/brand/logo.svg && pnpm build`
  - **Expected**: `svg_audit.py` 0 FAIL, `pnpm build` exit 0.
  - **Source trace**: `M04 Brand Assets`, `DESIGN.md`
  - **Human Check**: Confirm favicon and brand logo render crisply in browser tab and shell.
  - **Exports / Handoff**: `public/brand/logo.svg, public/brand/favicon.svg, font CSS vars`
  - **Evidence**: `<raw command output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-SETUP-03: Specs Pre-Read Sign-Off (ALL SCALES)**
  - **Files**: `docs/pm/PROJECT_STATE.md`
  - **Read First**: `./AGENTS.md`, `./CONTEXT.md`, `./DESIGN.md`, `docs/specs/FSD.md`, `docs/specs/PRD.md`, `docs/specs/SITEMAP.md`, `docs/specs/DESIGN_SPEC.md`
  - **Must Reuse**: Locked IDs (`F-01..F-10`, `SCR-001..SCR-006`) verbatim
  - **Depends**: `M06-SETUP-01`
  - **Contract Lock**: Roles (`owner`, `cashier`), order/kasbon status enums, WAC/PPh 0.5% rules, and 6 `SCR-001..SCR-006` screens verified.
  - **Action**: Read all frozen specs in full and log the verified domain summary before Sprint 1.
  - **Out of Scope**: Zero code edits.
  - **Verify**: `test -s AGENTS.md && test -s DESIGN.md && test -s docs/specs/FSD.md && test -s docs/specs/SITEMAP.md`
  - **Expected**: All specs present and summarized accurately.
  - **Source trace**: `M04/M05 Frozen Specs`
  - **Human Check**: Confirm summarized roles, tables, and 6 `SCR-*` screens match approved M04/M05 specs.
  - **Exports / Handoff**: `Roles: owner, cashier; Screens: SCR-001..SCR-006`
  - **Evidence**: `<spec summary>` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 1: Database Foundation, RLS & Atomic RPCs (ALWAYS BEFORE AUTH & BE)

- [ ] **M06-DB-01: Identity, Organization & RLS Foundation (`organizations`, `branches`, `users`)**
  - **Files**: `supabase/migrations/001_identity_rls.sql`, `artifacts/final-evidence.md`
  - **Read First**: `docs/specs/FSD.md` (§DDL Identity & RLS), `supabase/migrations/`
  - **Must Reuse**: DB connection verified in `M06-SETUP-01`
  - **Depends**: `M06-SETUP-03`
  - **Contract Lock**: Multi-tenant RLS enabled on all 3 tables; `get_current_user_org_id()` uses `SET search_path = public, pg_temp STABLE`; idempotent `register_initial_organization` RPC with `ON CONFLICT (id) DO UPDATE`; explicit FK indexes.
  - **Action**: Author reversible migration for identity/tenant tables, RLS policies, and `register_initial_organization` RPC.
  - **Out of Scope**: Do NOT add product or POS transaction tables here.
  - **Verify**: Run 3 real-DB probes (`migrate up -> down -> up`, `COUNT(*)`, `EXPLAIN`) into `artifacts/final-evidence.md` && `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-DB-01`
  - **Expected**: `verify-task` exit 0; cross-tenant query returns 0 rows; RPC idempotent on repeat call.
  - **Source trace**: `FSD.md §DDL-Identity`, `F-01`
  - **Human Check**: Inspect `artifacts/final-evidence.md` confirming real DB host ran `migrate down`/up and `EXPLAIN`.
  - **Exports / Handoff**: `Tables: organizations, branches, users; RPC: register_initial_organization`
  - **Evidence**: `artifacts/final-evidence.md` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-DB-02: Product Catalog, Stock Movements & Cashier Masking View**
  - **Files**: `supabase/migrations/002_products_inventory.sql`, `artifacts/final-evidence.md`
  - **Read First**: `docs/specs/FSD.md` (§DDL Products & Inventory), `Exports / Handoff` of `M06-DB-01`
  - **Must Reuse**: `organizations(id)` and `branches(id)` from `M06-DB-01`
  - **Depends**: `M06-DB-01`
  - **Contract Lock**: `buy_price_idr BIGINT`, `sell_price_idr BIGINT` (never `FLOAT`), `qty NUMERIC(12,3)`; `products_cashier_view` (`security_invoker = true`) hides `buy_price_idr` from `cashier` role.
  - **Action**: Author reversible migration for `products`, `inventory_movements`, FK indexes, CHECK constraints, and `products_cashier_view`.
  - **Out of Scope**: No POS checkout RPC or backend routes yet.
  - **Verify**: Run 3 real-DB probes into `artifacts/final-evidence.md` && `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-DB-02`
  - **Expected**: `verify-task` exit 0; cashier query on `products_cashier_view` omits `buy_price_idr`.
  - **Source trace**: `FSD.md §DDL-Products`, `F-03`
  - **Human Check**: Confirm `buy_price_idr` is absent in cashier view output in `artifacts/final-evidence.md`.
  - **Exports / Handoff**: `Tables: products, inventory_movements; View: products_cashier_view`
  - **Evidence**: `artifacts/final-evidence.md` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-DB-03: POS Transactions, Atomic Checkout RPC, Idempotency & Immutable Audit Log**
  - **Files**: `supabase/migrations/003_pos_transactions_rpc.sql`, `artifacts/final-evidence.md`
  - **Read First**: `docs/specs/FSD.md` (§DDL POS & RPC), `Exports / Handoff` of `M06-DB-02`
  - **Must Reuse**: `products` & `inventory_movements` from `M06-DB-02`
  - **Depends**: `M06-DB-02`
  - **Contract Lock**: `process_pos_checkout` RPC uses `SELECT ... FOR UPDATE ORDER BY id ASC` (deadlock-free), fetches authoritative `sell_price_idr` server-side, writes `idempotency_keys(org_id, idempotency_key)` UNIQUE, and `audit_logs` rejects `UPDATE`/`DELETE`.
  - **Action**: Author reversible migration for `transactions`, `transaction_items`, `kasbon_ledgers`, `idempotency_keys`, `audit_logs`, and `process_pos_checkout` RPC.
  - **Out of Scope**: No API routes or UI screens.
  - **Verify**: Run 3 real-DB probes + `UPDATE audit_logs` permission-denied test into `artifacts/final-evidence.md` && `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-DB-03`
  - **Expected**: `verify-task` exit 0; `UPDATE audit_logs` rejected; concurrent lock serialized cleanly.
  - **Source trace**: `FSD.md §DDL-POS`, `F-04`, `F-05`
  - **Human Check**: Confirm audit log immutability and `EXPLAIN` index scan in `artifacts/final-evidence.md`.
  - **Exports / Handoff**: `Tables: transactions, transaction_items, kasbon_ledgers, idempotency_keys, audit_logs; RPC: process_pos_checkout`
  - **Evidence**: `artifacts/final-evidence.md` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-DB-04: Idempotent Database Seeding (`supabase/seed.sql`)**
  - **Files**: `supabase/seed.sql`, `artifacts/final-evidence.md`
  - **Read First**: `docs/specs/FSD.md` (§Seed), `Exports / Handoff` of `M06-DB-01..03`
  - **Must Reuse**: Exact table/column names from `M06-DB-01..03`
  - **Depends**: `M06-DB-03`
  - **Contract Lock**: Deterministic UUIDs + `ON CONFLICT DO NOTHING`; realistic Indonesian warung SKUs (Beras 5kg, Minyak Goreng 1L, Gula Pasir 1kg) and hashed owner/cashier test accounts.
  - **Action**: Implement idempotent seed script and execute twice sequentially against local Supabase DB.
  - **Out of Scope**: No schema changes or backend actions.
  - **Verify**: Run seed script twice recording identical `COUNT(*)` in `artifacts/final-evidence.md` && `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-DB-04`
  - **Expected**: Zero duplicate errors; identical `COUNT(*)` before/after 2nd run.
  - **Source trace**: `FSD.md §Seed`
  - **Human Check**: Confirm identical row counts and domain-realistic SKUs in `artifacts/final-evidence.md`.
  - **Exports / Handoff**: `Seed accounts: owner & cashier test users; 10 realistic retail SKUs`
  - **Evidence**: `artifacts/final-evidence.md` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 2: Authentication & RBAC (AFTER Sprint 1 DB)

- [ ] **M06-AUTH-01: Auth Session Verification & Login/Logout Actions**
  - **Files**: `src/lib/auth/session.ts`, `src/actions/auth.ts`
  - **Read First**: `docs/specs/FSD.md` (§Auth), `Exports / Handoff` of `M06-DB-01` & `M06-DB-04`, `../solo-project-lifecycle/templates/04-dev-execution/checklists/BACKEND_CHECKLIST.md`
  - **Must Reuse**: `users` table & `register_initial_organization` RPC from `M06-DB-01`
  - **Depends**: `M06-DB-01`, `M06-DB-04`
  - **Contract Lock**: Server-side `supabase.auth.getUser()` (never trusting unverified cookies); HttpOnly cookies; invalid credentials return structured `401`.
  - **Action**: Implement `signInAction`, `signOutAction`, and `getAuthenticatedUser()` against real Supabase Auth + `users`.
  - **Out of Scope**: No login page UI (Sprint 5) or domain CRUD.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-AUTH-01 && pnpm tsc --noEmit && pnpm test auth`
  - **Expected**: `verify-task`, typecheck, and auth tests exit 0; invalid password returns `401`.
  - **Source trace**: `FSD.md §Auth`, `F-01`
  - **Human Check**: Confirm raw test output proves `401` on wrong password and real session user on seeded login.
  - **Exports / Handoff**: `src/lib/auth/session.ts (getAuthenticatedUser), src/actions/auth.ts (signInAction, signOutAction)`
  - **Evidence**: `<raw test output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-AUTH-02: RBAC Route Protection Middleware**
  - **Files**: `src/middleware.ts`, `src/lib/auth/rbac.ts`
  - **Read First**: `docs/specs/SITEMAP.md` (§RBAC), `Exports / Handoff` of `M06-AUTH-01`
  - **Must Reuse**: `getAuthenticatedUser()` from `M06-AUTH-01`
  - **Depends**: `M06-AUTH-01`
  - **Contract Lock**: Unauthenticated access to `/dashboard`, `/pos`, `/products`, `/reports` → `307` redirect to `/login`; `cashier` hitting `/reports` → `403`.
  - **Action**: Implement middleware and `requireRole(allowedRoles)` server guard matching `SITEMAP.md`.
  - **Out of Scope**: No UI screens or business endpoints.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-AUTH-02 && pnpm test rbac && curl -s -o /dev/null -w "%{http_code}\n" http://localhost:3000/dashboard`
  - **Expected**: Unauth `/dashboard` returns `307`; `cashier` on `/reports` returns `403`.
  - **Source trace**: `SITEMAP.md §RBAC`
  - **Human Check**: Confirm `307` redirect and `403` role block in test output.
  - **Exports / Handoff**: `src/lib/auth/rbac.ts (requireRole), src/middleware.ts`
  - **Evidence**: `<raw curl/test output>` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 3: Backend Actions & Business Engines (1 Task per Resource/Engine)

- [ ] **M06-BE-01: Products & Purchase (Kulakan) CRUD Server Actions**
  - **Files**: `src/actions/products.ts`, `src/lib/validators/product.ts`
  - **Read First**: `docs/specs/FSD.md` (§API Products), `supabase/migrations/002_products_inventory.sql`, `Exports / Handoff` of `M06-AUTH-02`, `../solo-project-lifecycle/templates/04-dev-execution/checklists/BACKEND_CHECKLIST.md`
  - **Must Reuse**: `requireRole(['owner'])` from `M06-AUTH-02`, `products` / `products_cashier_view` from `M06-DB-02`
  - **Depends**: `M06-DB-02`, `M06-AUTH-02`
  - **Contract Lock**: Zod strict validation (integer IDR `buy_price_idr`/`sell_price_idr >= 0`, `limit <= 100`); `listProducts` uses `products_cashier_view` for `cashier` role; `recordPurchase` updates stock atomically.
  - **Action**: Implement `listProducts`, `upsertProduct`, and `recordPurchase` server actions with Zod schemas.
  - **Out of Scope**: Do NOT implement POS checkout or WAC/PPh formulas here.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-BE-01 && pnpm tsc --noEmit && pnpm test products`
  - **Expected**: Dirty payload returns `VALIDATION_ERROR`; valid purchase persists to real DB.
  - **Source trace**: `FSD.md §API-Products`, `F-03`
  - **Human Check**: Confirm Zod field error shape and real DB stock increment in test output.
  - **Exports / Handoff**: `src/actions/products.ts (listProducts, upsertProduct, recordPurchase)`
  - **Evidence**: `<raw test output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-BE-02: POS Checkout & Kasbon Payment Actions**
  - **Files**: `src/actions/pos.ts`, `src/lib/validators/pos.ts`
  - **Read First**: `docs/specs/FSD.md` (§API POS), `supabase/migrations/003_pos_transactions_rpc.sql`, `Exports / Handoff` of `M06-AUTH-02`
  - **Must Reuse**: `process_pos_checkout` RPC (`M06-DB-03`) & `requireRole(['owner','cashier'])` (`M06-AUTH-02`)
  - **Depends**: `M06-DB-03`, `M06-AUTH-02`
  - **Contract Lock**: Requires `idempotencyKey` UUID; never accepts client-supplied item price; surfaces insufficient-stock error code `OUT_OF_STOCK`.
  - **Action**: Implement `submitPosCheckout` and `recordKasbonPayment` calling `process_pos_checkout` RPC directly.
  - **Out of Scope**: No UI pages or webhook handlers.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-BE-02 && pnpm tsc --noEmit && pnpm test pos`
  - **Expected**: Duplicate `idempotencyKey` returns cached receipt; insufficient stock returns typed `OUT_OF_STOCK`.
  - **Source trace**: `FSD.md §API-POS`, `F-04`, `F-05`
  - **Human Check**: Verify duplicate checkout test produces only 1 transaction row in DB.
  - **Exports / Handoff**: `src/actions/pos.ts (submitPosCheckout, recordKasbonPayment)`
  - **Evidence**: `<raw test output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-BE-03: WAC & PPh Final 0.5% Calculation Engine**
  - **Files**: `src/lib/engine/finance.ts`, `tests/sit/finance.test.ts`
  - **Read First**: `docs/specs/FSD.md` (§Business Logic), `docs/specs/PRD.md` (AC-06, AC-07)
  - **Must Reuse**: Integer IDR types (`BIGINT`/number safe integer)
  - **Depends**: `M06-DB-03`
  - **Contract Lock**: Weighted Average Cost (WAC) integer rounding; PPh Final 0.5% UMKM (PP 55/2022) exact integer Rupiah calculation; zero floating-point drift.
  - **Action**: Implement `calculateWacIdr`, `calculatePphFinalIdr`, and `calculateKasbonRemainingIdr` with boundary tests (zero, exact half, large IDR).
  - **Out of Scope**: No UI components or DB migrations.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-BE-03 && pnpm tsc --noEmit && pnpm test tests/sit/finance.test.ts`
  - **Expected**: 100% unit tests pass, exit 0.
  - **Source trace**: `PRD.md AC-06`, `AC-07`
  - **Human Check**: Review WAC and PPh 0.5% test cases confirming exact Rupiah expectations.
  - **Exports / Handoff**: `src/lib/engine/finance.ts (calculateWacIdr, calculatePphFinalIdr, calculateKasbonRemainingIdr)`
  - **Evidence**: `<raw test output>` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 4: UI Design System & Reusable Components (Atomic Batches ≤3)

- [ ] **M06-UI-01: Semantic Design Tokens & Typography Registration**
  - **Files**: `src/app/globals.css`
  - **Read First**: `./DESIGN.md`, `docs/design/shared/css/styles.css`
  - **Must Reuse**: Exact CSS custom properties, semantic triad, z-index (`z-50`/`z-55`/`z-60`), and fonts from `./DESIGN.md`
  - **Depends**: `M06-SETUP-02`
  - **Contract Lock**: Zero default Tailwind blue (`#3B82F6`); `16px` mobile inputs; `tabular-nums`; `prefers-reduced-motion`.
  - **Action**: Register all `./DESIGN.md` tokens in `src/app/globals.css`.
  - **Out of Scope**: No React components or pages yet.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-UI-01 && pnpm build`
  - **Expected**: `verify-task` and build exit 0.
  - **Source trace**: `DESIGN.md`
  - **Human Check**: Compare `src/app/globals.css` variables verbatim against `./DESIGN.md`.
  - **Exports / Handoff**: `src/app/globals.css (all --color-*, --surface-*, --z-* CSS tokens)`
  - **Evidence**: `<raw build output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-UI-02: Atomic Primitives (`Button`, `Input`, `CurrencyInput`, `Badge`)**
  - **Files**: `src/components/ui/button.tsx`, `src/components/ui/input.tsx`, `src/components/ui/currency-input.tsx`, `src/components/ui/badge.tsx`
  - **Read First**: `./DESIGN.md`, `docs/specs/COMPONENT_REQUIREMENTS.md` (§3.1), `docs/design/components/index.html`, `Exports / Handoff` of `M06-UI-01`
  - **Must Reuse**: CSS tokens from `M06-UI-01`
  - **Depends**: `M06-UI-01`
  - **Contract Lock**: `Button` supports `isSubmitting` + `h-11 min-w-11` (≥44px POS touch targets) + `focus-visible:ring-2`; `CurrencyInput` uses `inputmode="numeric"` with live Rupiah thousand separators (never `type="number"`).
  - **Action**: Implement primitives matching `docs/design/components/index.html` verbatim.
  - **Out of Scope**: No modals, tables, or pages.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-UI-02 && pnpm tsc --noEmit && pnpm build`
  - **Expected**: `verify-task` (`uiux_audit.py`) and build exit 0.
  - **Source trace**: `COMPONENT_REQUIREMENTS.md CMP-01..05`
  - **Human Check**: Confirm `CurrencyInput` formats `1250000` → `Rp 1.250.000` and buttons meet ≥44px touch targets.
  - **Exports / Handoff**: `src/components/ui/{button,input,currency-input,badge}.tsx`
  - **Evidence**: `<raw audit & build output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-UI-03: Composites (`Modal`, `Toast`, `DataTable`, `AppShell`)**
  - **Files**: `src/components/shared/modal.tsx`, `src/components/shared/toast.tsx`, `src/components/shared/data-table.tsx`, `src/components/shared/app-shell.tsx`
  - **Read First**: `./DESIGN.md`, `docs/specs/COMPONENT_REQUIREMENTS.md` (§3.2), `docs/design/components/index.html`, `Exports / Handoff` of `M06-UI-02`
  - **Must Reuse**: `Button`, `Input`, `Badge` from `M06-UI-02` verbatim
  - **Depends**: `M06-UI-02`
  - **Contract Lock**: Modal `z-50` + `max-height: 90dvh` + Escape close; Error Toast `z-60` persists until dismissed; `DataTable` reflows into stacked cards `<640px`; `AppShell` renders role-filtered desktop sidebar (`240px`) + mobile nav.
  - **Action**: Implement composite components composing `M06-UI-02` primitives verbatim.
  - **Out of Scope**: No screen pages or server action calls.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-UI-03 && pnpm tsc --noEmit && pnpm build`
  - **Expected**: `verify-task` (`uiux_audit.py`) and build exit 0.
  - **Source trace**: `COMPONENT_REQUIREMENTS.md CMP-06..10`
  - **Human Check**: Confirm Escape closes modal, error toast stays until dismissed, and table reflows at 375px.
  - **Exports / Handoff**: `src/components/shared/{modal,toast,data-table,app-shell}.tsx`
  - **Evidence**: `<raw audit & build output>` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 5: Frontend Screens (1-to-1 SITEMAP Parity + Live BE Wire-Up — Zero Bundling)

- [ ] **M06-FE-01: Screen View [SCR-001] Public Landing Page**
  - **Files**: `src/app/page.tsx`
  - **Read First**: `./DESIGN.md`, `docs/design/screens/public/SCR-001.html`, `docs/specs/STATE_COPY.md`, `Exports / Handoff` of `M06-UI-02..03`, `../solo-project-lifecycle/templates/04-dev-execution/checklists/FRONTEND_CHECKLIST.md`
  - **Must Reuse**: `Button`, `Badge` from `M06-UI-02`, brand logo from `M06-SETUP-02`
  - **Depends**: `M06-UI-03`
  - **Prototype**: `docs/design/screens/public/SCR-001.html`
  - **API / Data Binding**: `getAuthenticatedUser()` (`M06-AUTH-01`) for CTA redirect (`/dashboard` if logged in, `/login` if public); zero mock objects.
  - **Contract Lock**: Exact section hierarchy from `SCR-001.html`; record `/* SCR-001 */` in source comment (zero leaked `SCR-` in rendered UI copy).
  - **Action**: Port `SCR-001.html` verbatim and wire live auth-aware CTA.
  - **Out of Scope**: Do NOT bundle `/login` (`SCR-002`) into this task.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-FE-01 && pnpm tsc --noEmit && curl -fsSL -o /dev/null -w "%{http_code}\n" http://localhost:3000/`
  - **Expected**: `verify-task` exit 0, HTTP `200`, zero hydration errors.
  - **Source trace**: `SCR-001`, `SITEMAP.md`
  - **Human Check**: Compare `SCR-001.html` and `http://localhost:3000/` side by side at 1440px & 375px.
  - **Exports / Handoff**: `Route / (SCR-001)`
  - **Evidence**: `<raw verify-task & curl output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-FE-02: Screen View [SCR-002] Authentication Login Portal**
  - **Files**: `src/app/(auth)/login/page.tsx`
  - **Read First**: `./DESIGN.md`, `docs/design/screens/public/SCR-002.html`, `docs/specs/STATE_COPY.md`, `Exports / Handoff` of `M06-AUTH-01` & `M06-UI-02..03`, `../solo-project-lifecycle/templates/04-dev-execution/checklists/FRONTEND_CHECKLIST.md`
  - **Must Reuse**: `Button`, `Input`, `Toast` from `M06-UI-02..03`
  - **Depends**: `M06-AUTH-01`, `M06-UI-03`
  - **Prototype**: `docs/design/screens/public/SCR-002.html`
  - **API / Data Binding**: `signInAction` (`M06-AUTH-01`) → redirect to `/dashboard` (owner) or `/pos` (cashier) on `200`; inline + error Toast on `401`.
  - **Contract Lock**: Pristine submit enabled (validates + focuses first invalid field); 16px mobile inputs; `disabled={isSubmitting}`; record `/* SCR-002 */` in source comment.
  - **Action**: Port `SCR-002.html` verbatim and wire directly to `signInAction`.
  - **Out of Scope**: No dashboard or POS pages here.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-FE-02 && pnpm tsc --noEmit && curl -fsSL -o /dev/null -w "%{http_code}\n" http://localhost:3000/login`
  - **Expected**: `verify-task` exit 0, HTTP `200`, real `401` shown inline on wrong password.
  - **Source trace**: `SCR-002`, `F-01`
  - **Human Check**: Test empty submit, wrong password (`401`), and seeded owner login on `http://localhost:3000/login`.
  - **Exports / Handoff**: `Route /login (SCR-002)`
  - **Evidence**: `<raw verify-task & curl output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-FE-03: Screen View [SCR-003] Owner Operational Dashboard**
  - **Files**: `src/app/dashboard/page.tsx`
  - **Read First**: `./DESIGN.md`, `docs/design/screens/owner/SCR-003.html`, `docs/specs/STATE_COPY.md`, `Exports / Handoff` of `M06-BE-03` & `M06-UI-03`, `../solo-project-lifecycle/templates/04-dev-execution/checklists/FRONTEND_CHECKLIST.md`
  - **Must Reuse**: `AppShell`, `DataTable`, `Badge` from `M06-UI-02..03` & `calculatePphFinalIdr` from `M06-BE-03`
  - **Depends**: `M06-BE-03`, `M06-UI-03`
  - **Prototype**: `docs/design/screens/owner/SCR-003.html`
  - **API / Data Binding**: Server-side query against real `transactions` & `kasbon_ledgers` tables; zero hardcoded KPI arrays.
  - **Contract Lock**: Full 5-state matrix (skeleton loading, empty CTA, error retry); `tabular-nums` on Rupiah KPIs; record `/* SCR-003 */` in source comment.
  - **Action**: Port `SCR-003.html` and wire live daily revenue, kasbon summary, and PPh 0.5% reserve cards.
  - **Out of Scope**: Do NOT bundle POS terminal (`SCR-004`) or product catalog (`SCR-005`) here.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-FE-03 && pnpm tsc --noEmit && curl -fsSL -o /dev/null -w "%{http_code}\n" http://localhost:3000/dashboard | grep -E "^(200|307)$"`
  - **Expected**: `verify-task` exit 0, HTTP `200`/`307`, live DB totals rendered.
  - **Source trace**: `SCR-003`, `F-06`
  - **Human Check**: Compare `SCR-003.html` and `/dashboard` side by side at 1440px & 375px.
  - **Exports / Handoff**: `Route /dashboard (SCR-003)`
  - **Evidence**: `<raw verify-task & curl output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-FE-04: Screen View [SCR-004] POS Cashier Terminal & Thermal Receipt Print**
  - **Files**: `src/app/pos/page.tsx`, `src/components/shared/thermal-receipt.tsx`
  - **Read First**: `./DESIGN.md`, `docs/design/screens/cashier/SCR-004.html`, `docs/specs/STATE_COPY.md`, `Exports / Handoff` of `M06-BE-01..02` & `M06-UI-02..03`, `../solo-project-lifecycle/templates/04-dev-execution/checklists/FRONTEND_CHECKLIST.md`
  - **Must Reuse**: `Button`, `CurrencyInput`, `Modal`, `Toast` from `M06-UI-02..03` & `listProducts`/`submitPosCheckout` from `M06-BE-01..02`
  - **Depends**: `M06-BE-01`, `M06-BE-02`, `M06-UI-03`
  - **Prototype**: `docs/design/screens/cashier/SCR-004.html`
  - **API / Data Binding**: `listProducts` (`M06-BE-01`) + `submitPosCheckout` (`M06-BE-02`) with client-generated `idempotencyKey`; real server error Toast on `OUT_OF_STOCK` (zero fake success modal).
  - **Contract Lock**: Touch targets ≥44px (`h-11 min-w-11`); `Enter` searches SKU, `F4` opens checkout; `@media print` 58mm/80mm monospace receipt; record `/* SCR-004 */` in source comment.
  - **Action**: Port `SCR-004.html` split catalog/cart layout, wire real checkout action, and include thermal print fallback ("Cetak Ulang Struk").
  - **Out of Scope**: No product CRUD admin screens.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-FE-04 && pnpm tsc --noEmit && curl -fsSL -o /dev/null -w "%{http_code}\n" http://localhost:3000/pos | grep -E "^(200|307)$"`
  - **Expected**: `verify-task` exit 0, HTTP `200`/`307`, checkout writes real transaction & deducts stock.
  - **Source trace**: `SCR-004`, `F-04`
  - **Human Check**: Execute a real checkout + test out-of-stock error toast + preview 58mm thermal print.
  - **Exports / Handoff**: `Route /pos (SCR-004), ThermalReceipt component`
  - **Evidence**: `<raw verify-task & curl output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-FE-05: Screen View [SCR-005] Product Catalog & Kulakan Management**
  - **Files**: `src/app/products/page.tsx`
  - **Read First**: `./DESIGN.md`, `docs/design/screens/owner/SCR-005.html`, `docs/specs/STATE_COPY.md`, `Exports / Handoff` of `M06-BE-01` & `M06-UI-02..03`, `../solo-project-lifecycle/templates/04-dev-execution/checklists/FRONTEND_CHECKLIST.md`
  - **Must Reuse**: `DataTable`, `CurrencyInput`, `Modal`, `Toast` from `M06-UI-02..03` & `listProducts`/`upsertProduct`/`recordPurchase` from `M06-BE-01`
  - **Depends**: `M06-BE-01`, `M06-UI-03`
  - **Prototype**: `docs/design/screens/owner/SCR-005.html`
  - **API / Data Binding**: `listProducts`, `upsertProduct`, `recordPurchase` (`M06-BE-01`); zero mock product arrays.
  - **Contract Lock**: Search + category filter pills + pagination; `CurrencyInput` (`inputmode="numeric"`); mobile card reflow `<640px`; record `/* SCR-005 */` in source comment.
  - **Action**: Port `SCR-005.html` and wire live product create/edit and kulakan restock modals.
  - **Out of Scope**: No financial reports (`SCR-006`).
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-FE-05 && pnpm tsc --noEmit && curl -fsSL -o /dev/null -w "%{http_code}\n" http://localhost:3000/products | grep -E "^(200|307)$"`
  - **Expected**: `verify-task` exit 0, HTTP `200`/`307`, newly added SKU persists after page refresh.
  - **Source trace**: `SCR-005`, `F-03`
  - **Human Check**: Add a SKU & record kulakan on `/products`, refresh browser, confirm DB persistence and mobile card reflow.
  - **Exports / Handoff**: `Route /products (SCR-005)`
  - **Evidence**: `<raw verify-task & curl output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-FE-06: Screen View [SCR-006] Kasbon Ledger & PPh 0.5% Reports**
  - **Files**: `src/app/reports/page.tsx`
  - **Read First**: `./DESIGN.md`, `docs/design/screens/owner/SCR-006.html`, `docs/specs/STATE_COPY.md`, `Exports / Handoff` of `M06-BE-02..03` & `M06-UI-03`, `../solo-project-lifecycle/templates/04-dev-execution/checklists/FRONTEND_CHECKLIST.md`
  - **Must Reuse**: `DataTable`, `CurrencyInput`, `Modal`, `Toast` from `M06-UI-02..03` & `recordKasbonPayment`/`calculatePphFinalIdr` from `M06-BE-02..03`
  - **Depends**: `M06-BE-02`, `M06-BE-03`, `M06-UI-03`
  - **Prototype**: `docs/design/screens/owner/SCR-006.html`
  - **API / Data Binding**: Real `kasbon_ledgers` & `transactions` queries + `recordKasbonPayment` (`M06-BE-02`); owner-only (`403` for cashier).
  - **Contract Lock**: Exact `tabular-nums` Rupiah columns; CSV export; record `/* SCR-006 */` in source comment.
  - **Action**: Port `SCR-006.html` and wire live kasbon installment recording and monthly PPh 0.5% summary.
  - **Out of Scope**: No webhook code.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-FE-06 && pnpm tsc --noEmit && curl -fsSL -o /dev/null -w "%{http_code}\n" http://localhost:3000/reports | grep -E "^(200|307)$"`
  - **Expected**: `verify-task` exit 0, HTTP `200`/`307`, installment updates real balance.
  - **Source trace**: `SCR-006`, `F-05`, `F-07`
  - **Human Check**: Record a kasbon payment on `/reports`, refresh, and verify reduced balance and PPh 0.5% total.
  - **Exports / Handoff**: `Route /reports (SCR-006)`
  - **Evidence**: `<raw verify-task & curl output>` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 6: External Integrations & Webhooks (M06-INT)

- [ ] **M06-INT-01: Midtrans QRIS Checkout & HMAC SHA-512 Webhook Receiver**
  - **Files**: `src/app/api/webhooks/midtrans/route.ts`, `src/lib/integrations/midtrans.ts`
  - **Read First**: `docs/specs/FSD.md` (§Integrations Midtrans), `Exports / Handoff` of `M06-DB-03`, `../solo-project-lifecycle/templates/04-dev-execution/checklists/INTEGRATION_CHECKLIST.md`, official Midtrans Core/Snap docs
  - **Must Reuse**: `idempotency_keys` & `transactions` tables from `M06-DB-03`
  - **Depends**: `M06-BE-02`
  - **Contract Lock**: Verify `SHA512(order_id + status_code + gross_amount + SERVER_KEY)` via `crypto.timingSafeEqual`; invalid signature → `403`; duplicate `transaction_id` → `200` no-op.
  - **Action**: Implement QRIS payment creation helper and idempotent webhook route handler.
  - **Out of Scope**: No unrelated UI screens.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-INT-01 && pnpm test webhooks` + `curl` invalid signature (`403`) + valid payload (`200`) + replay (`200`, zero double credit).
  - **Expected**: Invalid signature rejected `403`; duplicate webhook produces identical DB state.
  - **Source trace**: `FSD.md §Integrations`, `F-08`
  - **Human Check**: Confirm raw `curl` logs prove `403` on tampered signature and zero duplicate ledger row on replay.
  - **Exports / Handoff**: `POST /api/webhooks/midtrans, src/lib/integrations/midtrans.ts`
  - **Evidence**: `<raw curl/test output>` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 7: Testing (M06-TEST)

- [ ] **M06-TEST-01: Playwright E2E Critical POS User Journey**
  - **Files**: `tests/e2e/pos-journey.spec.ts`
  - **Read First**: `docs/specs/PRD.md` (§Acceptance Criteria), `docs/specs/wireflows/`
  - **Must Reuse**: Seeded accounts from `M06-DB-04` and running local app/DB
  - **Depends**: `M06-FE-06`, `M06-INT-01`
  - **Contract Lock**: Tests Login → Add SKU → Kulakan → POS Checkout → Receipt Print → Kasbon Payment with condition-based Playwright locators (zero `waitForTimeout`).
  - **Action**: Author and execute headless E2E suite verifying happy & sad paths with zero console/hydration errors.
  - **Out of Scope**: Do NOT alter production logic unless fixing a verified bug.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-TEST-01 && pnpm exec playwright test`
  - **Expected**: 100% E2E scenarios pass, exit 0, zero console errors.
  - **Source trace**: `PRD.md §Acceptance-Criteria`
  - **Human Check**: Review Playwright report confirming all P0 journeys passed against real DB.
  - **Exports / Handoff**: `tests/e2e/pos-journey.spec.ts`
  - **Evidence**: `<raw playwright output>` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 8: Hard Release Gate (M06-GATE)

- [ ] **M06-GATE-01: Production Build, Evidence Manifest, Review Log & Human Git Handoff**
  - **Files**: `VERIFY_LOCAL.md`, `AI_REVIEW_LOG.md`, `DEVELOPMENT_PROGRESS_TRACKER.md`, `RUNBOOK_LOCAL.md`, `artifacts/final-evidence.md`
  - **Read First**: `./VERIFY_LOCAL.md`, `./RUNBOOK_LOCAL.md`, `../solo-project-lifecycle/templates/04-dev-execution/AI_CODE_REVIEW_CHECKLIST_TEMPLATE.md`
  - **Must Reuse**: All raw outputs captured across Sprints 0–7
  - **Depends**: `M06-TEST-01`
  - **Contract Lock**: `pnpm tsc --noEmit`, `pnpm build`, `check_evidence.py`, and `validate-gate.sh M06` exit 0; `VERIFY_LOCAL.md` includes human-only checks for **runtime contrast (DevTools/computed)** AND **interactive component behavior (dropdown/popover/modal)** plus §4C `'use client'` list; zero agent `git commit`/`push`.
  - **Action**: Complete `VERIFY_LOCAL.md`, `AI_REVIEW_LOG.md`, and `DEVELOPMENT_PROGRESS_TRACKER.md`, run full build + `check_evidence.py` + `validate-gate.sh M06`, and hand off to human for commit/merge to `staging`.
  - **Out of Scope**: Zero git commits/pushes/tags by agent.
  - **Verify**: `"../solo-project-lifecycle/scripts/verify/verify-task.sh" M06-GATE-01 && pnpm tsc --noEmit && pnpm build && python3 "../solo-project-lifecycle/scripts/verify/check_evidence.py" . --report artifacts/final-evidence.md && "../solo-project-lifecycle/scripts/gates/validate-gate.sh" M06`
  - **Expected**: All commands exit 0; zero unresolved `[BLOCKER]`/`[SECURITY]` in `AI_REVIEW_LOG.md`.
  - **Source trace**: `M06 STEP 7–8`, `AUTHORITY.md`
  - **Human Check**: Review `git diff`, `AI_REVIEW_LOG.md`, and `VERIFY_LOCAL.md`, then commit, merge to `staging`, and tag Alpha from your own terminal.
  - **Exports / Handoff**: `VERIFY_LOCAL.md, AI_REVIEW_LOG.md, DEVELOPMENT_PROGRESS_TRACKER.md`
  - **Evidence**: `<raw validate-gate output>` | Approved: [YYYY-MM-DD] by [Your Name]
