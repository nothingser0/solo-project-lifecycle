# TODO.md — Engineering Execution Plan & Automated Quality Gates

> **Role**: Sequential atomic task list generated at **M06 STEP 5** (after STEP 1 `_scaffold/` merge and STEP 2 root harness upgrade).
> **Execution Rule**: The agent reads `Read First` + `Exports / Handoff` from `Depends:` tasks → prints a **5-line Pre-Code Fact Check** → implements **ONE task** strictly inside `Files:` → runs `verify-task` + functional `Verify` → records `Exports / Handoff` & `Evidence` → 🛑 **STOPS (END TURN)**. `[x]` is the human's mark, never the agent's.
> **Integrity**: Zero bundled mega-tasks. Zero mock-only FE pages. Zero unverified claims. Zero suppressed compiler errors.
> **Full worked domain example** (POS/retail): `templates/04-dev-execution/examples/TODO_EXAMPLE_POS_RETAIL.md`

---

## 0. Locked Stack Command Map (fill ONCE at M06 STEP 5 from FSD.md / PROJECT_LITE.md)

*(Replace every `<...>` below with the exact commands & folders for your locked stack — never mix Next.js paths into Laravel/Django/Go/Expo projects.)*

| Slot | Locked Value (fill from FSD.md) | Examples (Next.js / Laravel / Django / Go / Expo) |
| :--- | :--- | :--- |
| **Skill Repo Path** | `<skill-dir>` | Local path to your `solo-project-lifecycle` repo (used by `verify-task`, `validate-gate`, and checklists) |
| **Locked Stack** | `<stack + exact version>` | `Next.js 15.x` / `Laravel 11.x` / `Django 5.x` / `Go 1.23` / `Expo SDK` |
| **Migrations / Schema Dir** | `<db-dir>` | `prisma/migrations/` · `database/migrations/` · `apps/core/migrations/` · `db/migrations/` |
| **Backend / API Dir** | `<be-dir>` | `src/app/api/` & `src/actions/` · `app/Http/Controllers/` · `apps/api/` · `internal/handlers/` |
| **UI Primitives / Shared Dir** | `<ui-dir>` | `src/components/ui/` · `resources/views/components/` · `templates/components/` · `components/ui/` |
| **Screens / Pages Dir** | `<fe-dir>` | `src/app/` · `resources/views/` · `templates/` · `app/` |
| **Dev Server & Base URL** | `<dev-cmd>` · `<base-url>` | `pnpm dev` (`http://localhost:3000`) · `php artisan serve` (`:8000`) · `go run ./cmd/api` (`:8080`) |
| **Typecheck / Static Check** | `<typecheck-cmd>` | `pnpm tsc --noEmit` · `./vendor/bin/phpstan analyse` · `mypy .` · `go vet ./...` |
| **Test Command** | `<test-cmd>` | `pnpm test` · `php artisan test` · `pytest` · `go test ./...` |
| **Build Command** | `<build-cmd>` | `pnpm build` · `npm run build` · `go build ./...` |

### 0.1 Live Execution Pointer (Updated by Agent After Every Turn)

*(When you open a fresh chat/thread, the agent reads this 5-line block first so it knows the exact next task without guessing.)*

- **Active Sprint**: `Sprint 0: Environment Audit & Specs Pre-Read`
- **Next Task**: `M06-SETUP-01`
- **Completed**: `0 / <total>`
- **Active Blocker**: `None`
- **Last Human Commit**: `<short-sha or initial>`

### 0.2 Human Execution Cheat Sheet (How YOU Drive `TODO.md`)

1. **Before coding Sprint 0 (M06 STEP 5 Pre-Approval)**: run `"<skill-dir>/scripts/verify/verify-task.sh" --audit-todo` (Windows: `.ps1 -AuditTodo`) to mechanically verify this generated `TODO.md` has zero leftover `<placeholders>`, DB before Auth, 1-to-1 `SCR-xx` parity, and `API / Data Binding` on every FE task.
2. **Start 1 task (default)**:
   > `Kerjakan <TASK_ID> di TODO.md. Baca Read First + Exports dari Depends, tampilkan Pre-Code Fact Check 5 baris dulu, implementasi hanya dalam batas Files:, lalu jalankan verify-task + Verify, isi Exports / Handoff, dan STOP.`
3. **Resume in a fresh chat (recommended every Sprint or every 3–5 tasks)**:
   > `Baca ./AGENTS.md, ./DESIGN.md, dan §0 + §0.1 di ./TODO.md, lalu kerjakan task Next Task yang tercatat di sana sesuai protokol.`
4. **Approve / Reject after your `Human Check`**:
   - **Approve**: `acc, centang [x] dengan Approved hari ini atas nama <Namamu>, update §0.1, lalu lanjut task berikutnya.`
   - **Reject**: `belum cocok: <jelaskan bedanya>. Jangan buat task baru — perbaiki di task yang sama, re-run verify-task + Verify, dan STOP.` *(3-Attempt Circuit Breaker: jika 3x gagal/ditolak pada task yang sama, STOP dan audit ulang FSD/arsitektur — jangan tambal sulam.)*
5. **Opt-in batch (small uniform tasks only)**:
   > `Kerjakan M06-DB-01 sampai M06-DB-03 berurutan, jalankan verify-task + Verify tiap task, lalu STOP untuk saya cek sekaligus.`

---

## 1. Execution Protocol (Task-by-Task, Human-Verified)

```text
For each task:
  1. Agent reads ONLY the files listed in `Read First` + the `Exports / Handoff` lines of every
     task listed in `Depends:` (plus inspects existing files on disk — never codes from memory).
  2. Agent prints a 5-line Pre-Code Fact Check BEFORE editing:
     (a) exact `Files:` to touch, (b) verified existing components/tables/symbols to reuse,
     (c) verified packages in dependency manifest, (d) `Out of Scope`, (e) `Verify` commands.
  3. Agent sets task status to `- [~]` and implements ONLY this task strictly inside `Files:`.
  4. Agent runs `"<skill-dir>/scripts/verify/verify-task.sh" <TASK_ID>` (Windows: `.ps1`) AND the task's
     executable functional `Verify` command, pasting raw terminal output.
  5. Agent fills `Exports / Handoff` (exact files, symbols, tables/columns, or routes created),
     updates `§0.1 Live Execution Pointer`, and reports: task ID · files touched · raw Verify output · blockers.
  6. 🛑 Agent ENDS TURN. It does NOT start the next task.
  7. Human runs `Human Check` (browser, DB, diff) and either:
       - approves ("acc" / "approve" / "ok lanjut") → agent marks `- [x]` + appends
         `Approved: YYYY-MM-DD by <name>` to `Evidence:`, then moves to next task, OR
       - rejects → agent fixes and re-reports (task stays `- [~]`).
```

> **Fresh session hygiene**: start a new chat/thread at each Sprint boundary (or every 3–5 tasks). Because `./AGENTS.md`, `./DESIGN.md`, `./TODO.md` (with `Exports / Handoff`), and `docs/pm/PROJECT_STATE.md` live in the repo, a fresh chat prevents long-thread context drift and keeps rules sharp.

> **Dual Checks (`Verify` vs `Human Check`)**: `Verify` is the executable command the **agent** runs and pastes raw output for. `Human Check` is what **you** inspect with your own eyes/hands (`Human Check` is mandatory on `SETUP`, `DB`, `UI`, and every `FE`). `validate-gate.sh M06` **fails** on any `[x]` task missing a human `Approved: YYYY-MM-DD by <name>` line (accepted spellings: `Approved:`, `Approved by`, `Disetujui`).

**Batch mode (opt-in only)**: the human may authorize a contiguous run of named task IDs (e.g. `"run M06-DB-01..03 without stopping"`). Without explicit IDs, **one task per turn is the default at every scale**.

**Never**: bundle multiple tables/endpoints/screens into one task, build mock-only FE screens without real BE wiring, mark `[x]` without human approval, or continue past a failing `verify-task` or `Verify`.

---

## 2. Scale Adaptation & Guardrails

- **Small (MVP/Internal)**: core DB, UI shell, essential CRUD, smoke tests. Mark billing/webhooks/offline as `N/A — <reason>`.
- **Medium (B2B SaaS/Agency)**: multi-tenant RLS, state journals, mutation idempotency, automated QA.
- **Large / Enterprise (Phased Build)**: row-locking, audit vaults, load testing, DR. Scope `TODO.md` strictly to the **active Release Wave (`≤15 P0`)** — multi-wave backlog dumping is forbidden.
- **Database Guardrails**:
  - **Idempotent Seeding**: deterministic static UUIDs + UPSERT / `ON CONFLICT DO NOTHING`; running seed twice produces identical `COUNT(*)`.
  - **Deadlock Prevention**: multi-row locks sort entities deterministically (`ORDER BY id ASC`) to prevent `40P01` deadlocks.
- **Defect Triage (Bug vs CR)**: deviation from locked `PRD.md`/`FSD.md`/prototype = **Bug** (fix now); new inputs/flows outside locked scope = **Change Request** (`change-requests/CR-*.md`, never slipped into `TODO.md`).
- **Prefactoring & Wide Refactors** *(adapted from `mattpocock/skills` `to-tickets`, MIT)*: place cleanup/extraction tasks ahead of feature tasks; for repo-wide renames/schema breaks use 3-stage **Expand → Migrate (green batches) → Contract**.

---

## 3. Canonical Sprint Order & Task-Type Context Routing

**Strict dependency order** (never build Auth before `users`/`roles` DB tables exist, and never build FE screens disconnected from real BE endpoints):

`Sprint 0 (Setup Audit) → Sprint 1 (DB) → Sprint 2 (Auth & RBAC) → Sprint 3 (Backend per Resource/Engine) → Sprint 4 (UI Tokens & Components) → Sprint 5 (FE Screens 1-to-1 + Live BE Wire-Up) → Sprint 6 (External Integrations) → Sprint 7 (Testing) → Sprint 8 (Release Gate)`

| Prefix | Mandatory `Read First` Bundle (project paths + `<skill-dir>` checklists) | Per-Task Mechanical Check (`verify-task` + Verify) |
| :--- | :--- | :--- |
| `M06-SETUP-*` | `docs/specs/FSD.md` (§Stack Lock) or `./PROJECT_LITE.md`, `./AGENTS.md`, `./.env.example` | `./AGENTS.md` ≥500B, `_scaffold/` deleted, `verify-framework-version.sh`, DB ping, dev server boot |
| `M06-DB-*` | `docs/specs/FSD.md` (§DDL/RLS) or `./PROJECT_LITE.md` §5, existing `<db-dir>` | Zero `FLOAT`/`DOUBLE` money columns; 3 real-DB probes in `artifacts/final-evidence.md` (`migrate down`, `COUNT(`, `EXPLAIN`) |
| `M06-AUTH-*` | `docs/specs/FSD.md` (§Auth/RBAC), `docs/specs/SITEMAP.md` (§RBAC), `Depends` DB `Exports`, `<skill-dir>/templates/04-dev-execution/checklists/BACKEND_CHECKLIST.md` | Zero `httpOnly: false` / plaintext password compare; `curl` proves `401` unauth + `403` wrong role |
| `M06-BE-*` | `docs/specs/FSD.md` (§API), **actual DB schema file in `<db-dir>`**, `Depends` `Exports`, `<skill-dir>/templates/04-dev-execution/checklists/BACKEND_CHECKLIST.md` | Zero raw SQL interpolation / dummy UUIDs / mocks; `curl` or test proves `400`/`422` invalid payload + real DB write |
| `M06-UI-*` | `./DESIGN.md`, `docs/specs/COMPONENT_REQUIREMENTS.md`, `docs/design/components/index.html`, `docs/design/shared/css/styles.css` | Zero inline `<style>`; `uiux_audit.py` exit 0; `<typecheck-cmd>` exit 0 |
| `M06-FE-*` | `./DESIGN.md`, exact `docs/design/screens/<role>/SCR-xx.html`, `docs/specs/STATE_COPY.md`, existing files in `<ui-dir>`, `Depends` BE `Exports`, `<skill-dir>/templates/04-dev-execution/checklists/FRONTEND_CHECKLIST.md` | Zero hardcoded mock data/arrays; reuse `<ui-dir>` verbatim; HTTP `200`/`307` + live BE call verified; `uiux_audit.py` exit 0; zero leaked `SCR-`/`REQ-` UI copy |
| `M06-INT-*` | `docs/specs/FSD.md` (§Integrations), `<skill-dir>/templates/04-dev-execution/checklists/INTEGRATION_CHECKLIST.md`, official gateway/SDK docs | Signature/HMAC + idempotency guard present; `curl` proves invalid signature rejected (`401`/`403`) + duplicate event ignored |
| `M06-TEST-*` | `docs/specs/PRD.md` (Acceptance Criteria), target modules under test | Red→Green verified; zero blind `sleep`; `<test-cmd>` exit 0 |
| `M06-GATE-*` | `./VERIFY_LOCAL.md`, `./RUNBOOK_LOCAL.md`, `artifacts/final-evidence.md` | `<build-cmd>` + `<typecheck-cmd>` + `check_evidence.py` + `validate-gate.sh M06` exit 0 |

### Mandatory Task Elements (Every Task Block Must Carry All Fields)
1. **Task ID & Single Objective** (`1` domain table/migration, `1` resource endpoint/engine, `1` small component batch `≤3`, or `1` screen `SCR-xx` — **anti-bundling**)
2. **Files** (exact paths — Change Fence) · **Read First** (exact files to open) · **Must Reuse** (existing files/symbols/components)
3. **Depends** (prior Task IDs whose `Exports / Handoff` must be read)
4. **Contract Lock** (3–5 concrete facts copied verbatim from FSD/SITEMAP/DESIGN for this task: table/column names, endpoint + status codes, `CMP-xx` / `SCR-xx`, or API binding)
5. **Action** & **Out of Scope**
6. **Verify** (executable terminal command + `verify-task`) & **Expected** (deterministic pass criteria)
7. **Source trace** (`F-xx`, `REQ-xx`, `SCR-xx`, `CMP-xx`, or `N/A — <reason>`)
8. **Human Check** (concrete visual/manual verification step)
9. **Exports / Handoff** (filled upon completion: created files, exported symbols/types/components/routes) & **Evidence** (`<raw output or path> | Approved: YYYY-MM-DD by <name>`)

**Module exit gate**: 100% tasks `[x]` (zero `[ ]`/`[~]`/`[!]`), `<build-cmd>` + `<typecheck-cmd>` exit 0, zero `@ts-ignore`/`as any`, `validate-gate.sh M06` exit `0` (or `5`), and output artifacts ready (`RUNBOOK_LOCAL.md`, `VERIFY_LOCAL.md`, `AI_REVIEW_LOG.md`, `DEVELOPMENT_PROGRESS_TRACKER.md`).

---

## Sprint 0: Environment Audit & Specs Pre-Read (MANDATORY FIRST)

*(Scaffold into `_scaffold/`, root harness upgrade, and `TODO.md` generation already occurred in M06 STEP 1–5. Sprint 0 audits the environment and locks shared understanding before writing application code.)*

- [ ] **M06-SETUP-01: Local Environment, DB Connectivity & Version Lock Audit**
  - **Files**: `.env.local`, `RUNBOOK_LOCAL.md`
  - **Read First**: `docs/specs/FSD.md` (§Stack Lock) or `./PROJECT_LITE.md`, `./AGENTS.md`, `./.env.example`
  - **Must Reuse**: Existing scaffold manifest (`package.json` / `composer.json` / `go.mod` / `pyproject.toml`) and `./.env.example`
  - **Depends**: None (M06 STEP 1–3 completed)
  - **Contract Lock**:
    - Locked stack & major.minor versions match FSD `Framework Versions (Pinned)` verbatim.
    - `./AGENTS.md` upgraded to locked stack (≥500B), `_scaffold/` removed, `.env.local` has every key from `.env.example` (never committed).
  - **Action**: Populate `.env.local` with local credentials, verify live DB connectivity, confirm `_scaffold/` is gone and `./AGENTS.md` is upgraded, and record exact boot commands in `RUNBOOK_LOCAL.md`.
  - **Out of Scope**: Do NOT re-run framework scaffolding; no schema migrations, API handlers, or UI code.
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-SETUP-01 && "<skill-dir>/scripts/verify/verify-framework-version.sh" && <dev-cmd>` (confirm `<base-url>` responds with HTTP `200`/`307` and DB ping exits 0).
  - **Expected**: `verify-task` exit 0, lockfile matches FSD major.minor, dev server boots cleanly, DB reachable.
  - **Source trace**: `N/A — M06 STEP 1–3 environment audit`
  - **Human Check**: Run `<dev-cmd>` in your own terminal, open `<base-url>` in browser, confirm zero startup errors and clean Ctrl-C exit, and verify `.env.local` matches `.env.example` keys.
  - **Exports / Handoff**: `<recorded base URL, DB host, exact dev/test/build commands>`
  - **Evidence**: `<raw command output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-SETUP-02: Brand Assets & Static Identity Wiring**
  - **Files**: `<public-or-assets-dir>/*`
  - **Read First**: `./DESIGN.md`, `docs/design/brand/`, `docs/specs/LOGO_DESIGN_BRIEF.md`
  - **Must Reuse**: Approved vector SVGs from `docs/design/brand/` (`logo.svg`, `favicon.svg`, `logo-horizontal.svg`, `logo-dark.svg`) and staged media in `assets/media/`
  - **Depends**: `M06-SETUP-01`
  - **Contract Lock**:
    - Zero `<text>`, raster `<image>`, or `<foreignObject>` inside brand SVGs (`svg_audit.py` = 0 FAIL).
    - Webfonts match `./DESIGN.md` typography declarations (zero unconfigured system-font fallback).
  - **Action**: Copy approved brand SVGs, favicon, and staged domain media into the stack's public/static assets folder and register font imports in the root layout.
  - **Out of Scope**: No UI components, business pages, or database files.
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-SETUP-02 && python3 "<skill-dir>/scripts/design/svg_audit.py" docs/design/brand/logo.svg && <build-cmd>`
  - **Expected**: `svg_audit.py` 0 FAIL, assets resolve without 404, build exits 0.
  - **Source trace**: `M04 Brand Assets`, `DESIGN.md`
  - **Human Check**: Open `<base-url>` and confirm browser tab favicon and brand logo render crisply without broken icons.
  - **Exports / Handoff**: `<public asset paths & registered font family tokens>`
  - **Evidence**: `<raw command output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-SETUP-03: Specs Pre-Read Sign-Off (ALL SCALES)**
  - **Files**: `docs/pm/PROJECT_STATE.md`
  - **Read First**: `./AGENTS.md`, `./CONTEXT.md`, `./DESIGN.md`, `docs/specs/SITEMAP.md`, `docs/specs/DESIGN_SPEC.md`, plus `docs/specs/FSD.md` & `docs/specs/PRD.md` (or `./PROJECT_LITE.md` §5 for Small)
  - **Must Reuse**: Locked IDs (`F-xx`, `REQ-xx`, `SCR-xx`, `CMP-xx`) verbatim
  - **Depends**: `M06-SETUP-01`
  - **Contract Lock**:
    - Every status enum, RBAC role matrix, idempotency rule, and Screen ID (`SCR-xx`) matches upstream frozen docs 100%.
  - **Action**: Read all required specs in full and log a concise summary of domain status transitions, RBAC roles, idempotency rules, and full `SCR-xx` inventory before writing any feature code.
  - **Out of Scope**: Zero code edits.
  - **Verify**: `test -s AGENTS.md && test -s DESIGN.md && test -s docs/specs/SITEMAP.md && (test -s docs/specs/FSD.md || test -s PROJECT_LITE.md)`
  - **Expected**: All authoritative specs confirmed present and summarized accurately.
  - **Source trace**: `M04/M05 Frozen Specs`
  - **Human Check**: Confirm the summarized status model, RBAC matrix, and `SCR-xx` list match your approved M04/M05 specs before Sprint 1 starts.
  - **Exports / Handoff**: `<verified role list, table list, SCR-xx count>`
  - **Evidence**: `<spec summary & command output>` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 1: Database Foundation & Migrations (skip if no DB — mark N/A)

*(CRITICAL: Sprint 1 ALWAYS precedes Auth & Backend so `users`, `roles`, and domain tables exist on a real DB before any auth or API handler is written. **Anti-bundling**: create 1 task per core entity/table group — NEVER lump 10+ unrelated tables into one task.)*

- [ ] **M06-DB-01: Core Identity & Tenant Schema (`users`, `roles`, `organizations`)**
  - **Files**: `<db-dir>/001_identity_schema.<ext>`, `artifacts/final-evidence.md`
  - **Read First**: `docs/specs/FSD.md` (§DDL/RLS — identity tables) or `./PROJECT_LITE.md` §5, existing `<db-dir>`
  - **Must Reuse**: Existing DB connection & migration runner configured in `M06-SETUP-01`
  - **Depends**: `M06-SETUP-03`
  - **Contract Lock**:
    - Tables/columns exact per FSD: `users(id, email UNIQUE, password_hash, role, is_active, created_at)` (+ `organizations` / RLS policies if multi-tenant).
    - Explicit `CREATE INDEX` on every FK column; zero `FLOAT`/`DOUBLE` for monetary columns (`BIGINT` or `NUMERIC(15,2)` only).
  - **Action**: Author reversible `up` and `down` migration for identity/tenant tables, FK indexes, and CHECK/UNIQUE constraints per FSD.
  - **Out of Scope**: Do NOT add domain transaction tables (separate `M06-DB-02..N` tasks), auth endpoints, or UI.
  - **Verify**: Run 3 real-DB probes against the configured DB target (never a mock) and append raw output (including DB host/target) to `artifacts/final-evidence.md`: (1) `migrate up → migrate down → migrate up`, (2) `COUNT(*)` check, (3) `EXPLAIN` confirming index scan; then run `"<skill-dir>/scripts/verify/verify-task.sh" M06-DB-01`.
  - **Expected**: `verify-task` exit 0; reversible migration passes against the real configured DB target with index usage proven.
  - **Source trace**: `FSD.md §DDL`, `F-01`
  - **Human Check**: Inspect migration file and raw probe output in `artifacts/final-evidence.md` confirming the real configured DB target ran `migrate down`/`up` and `EXPLAIN`.
  - **Exports / Handoff**: `<exact migration file path, table names, column names & types, index names>`
  - **Evidence**: `artifacts/final-evidence.md` | Approved: [YYYY-MM-DD] by [Your Name]

*(Repeat `M06-DB-02..N` — one task per domain entity/table group from `FSD.md`, e.g. `M06-DB-02: Products & Categories`, `M06-DB-03: Orders & Line Items + Atomic Row-Locking`.)*

- [ ] **M06-DB-0N: Idempotent Database Seeding**
  - **Files**: `<db-dir>/seed.<ext>`, `artifacts/final-evidence.md`
  - **Read First**: `docs/specs/FSD.md` (§Seed/Fixtures), `Exports / Handoff` of `M06-DB-01..0(N-1)`
  - **Must Reuse**: Exact table/column names exported by `M06-DB-01..0(N-1)`
  - **Depends**: `M06-DB-01` (and all domain migration tasks)
  - **Contract Lock**:
    - Deterministic static UUIDs + `ON CONFLICT DO NOTHING` / UPSERT; zero placeholder names or `example.com` emails.
  - **Action**: Implement idempotent seed script populating realistic domain records and role test accounts (passwords hashed via Argon2/bcrypt).
  - **Out of Scope**: No schema alterations or API handlers.
  - **Verify**: Run seed script **twice** against the real DB, record before/after `COUNT(*)` in `artifacts/final-evidence.md`, then run `"<skill-dir>/scripts/verify/verify-task.sh" M06-DB-0N`.
  - **Expected**: Both runs exit 0 with identical `COUNT(*)` totals and zero unique-constraint errors.
  - **Source trace**: `FSD.md §Seed`
  - **Human Check**: Confirm identical `COUNT(*)` across both runs and realistic domain records in `artifacts/final-evidence.md`.
  - **Exports / Handoff**: `<seed command, seeded test accounts/roles (no prod secrets), row counts>`
  - **Evidence**: `artifacts/final-evidence.md` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 2: Authentication & Authorization / RBAC (skip if no auth — mark N/A)

*(Depends on Sprint 1 `users`/`roles` tables existing on the real DB.)*

- [ ] **M06-AUTH-01: Authentication Flow & Session Management**
  - **Files**: `<be-dir>/auth/*`, `<auth-lib-dir>/*`
  - **Read First**: `docs/specs/FSD.md` (§Auth), `Exports / Handoff` of `M06-DB-01` & `M06-DB-0N`, `<skill-dir>/templates/04-dev-execution/checklists/BACKEND_CHECKLIST.md`
  - **Must Reuse**: Real `users` table from `M06-DB-01` and DB client from `M06-SETUP-01`
  - **Depends**: `M06-DB-01`, `M06-DB-0N`
  - **Contract Lock**:
    - Endpoints: `POST /api/auth/login` (`200` + `HttpOnly; SameSite=Lax; Secure` cookie, `401` on invalid credentials), `POST /api/auth/logout` (`200`), `GET /api/auth/me` (`200` / `401`).
    - Constant-time password hash verification (Argon2/bcrypt); zero plaintext password checks or mock users.
  - **Action**: Implement login, logout, and current-session handlers verified against the real `users` table.
  - **Out of Scope**: Do NOT build login UI pages (Sprint 5) or domain CRUD endpoints (Sprint 3).
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-AUTH-01 && <test-cmd> auth` + `curl -i` proving `401` on bad password, `200` + `Set-Cookie: ... HttpOnly` on seeded credentials, and `200` on `/api/auth/me`.
  - **Expected**: `verify-task` exit 0, `401` rejected cleanly, `HttpOnly` session verified against real DB.
  - **Source trace**: `FSD.md §Auth`, `F-01`
  - **Human Check**: Review raw `curl` headers confirming `HttpOnly` flag and real rejection on invalid password.
  - **Exports / Handoff**: `<exact auth endpoint paths, cookie name, exported getCurrentUser()/requireAuth() helper signatures>`
  - **Evidence**: `<raw curl/test output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-AUTH-02: Role-Based Access Control (RBAC) & Route Protection Middleware**
  - **Files**: `<middleware-file>`, `<auth-lib-dir>/rbac.<ext>`
  - **Read First**: `docs/specs/SITEMAP.md` (§RBAC matrix), `docs/specs/FSD.md` (§RBAC), `Exports / Handoff` of `M06-AUTH-01`
  - **Must Reuse**: `getCurrentUser()` / session verifier exported by `M06-AUTH-01`
  - **Depends**: `M06-AUTH-01`
  - **Contract Lock**:
    - Unauthenticated request to protected page → `307`/`302` redirect to `/login`; to protected API → `401`.
    - Authenticated user with unauthorized role → `403 Forbidden` (server-enforced, never client-only hide).
  - **Action**: Implement central RBAC guard & route middleware enforcing the exact role matrix in `SITEMAP.md`.
  - **Out of Scope**: No UI pages or business CRUD logic.
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-AUTH-02 && <test-cmd> rbac` + `curl -i` on protected route (unauth → `307`/`401`, wrong seeded role → `403`, authorized role → `200`).
  - **Expected**: Zero bypasses; exact HTTP `307`/`401`/`403` codes returned.
  - **Source trace**: `SITEMAP.md §RBAC`, `FSD.md §RBAC`
  - **Human Check**: Inspect RBAC test output confirming every restricted role receives `403`.
  - **Exports / Handoff**: `<exported requireRole() helper signature & protected route matcher>`
  - **Evidence**: `<raw curl/test output>` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 3: Backend Logic & Domain APIs (1 Task per Resource or Engine)

*(**Anti-bundling**: create ONE task per domain resource CRUD or calculation engine — NEVER dump "all mutations" into one task.)*

- [ ] **M06-BE-01: `<ResourceName>` API Boundary Validation & CRUD Handlers**
  - **Files**: `<be-dir>/<resource>/*`, `<validators-dir>/<resource>.<ext>`
  - **Read First**: `docs/specs/FSD.md` (§API `<ResourceName>`), actual schema in `<db-dir>`, `Exports / Handoff` of `M06-DB-0x` & `M06-AUTH-02`, `<skill-dir>/templates/04-dev-execution/checklists/BACKEND_CHECKLIST.md`
  - **Must Reuse**: DB client (`M06-SETUP-01`), `requireRole()` (`M06-AUTH-02`), shared error response formatter
  - **Depends**: `M06-DB-0x`, `M06-AUTH-02`
  - **Contract Lock**:
    - Exact endpoints: `GET /api/v1/<resource>?page=&limit<=100`, `POST /api/v1/<resource>`, `PATCH /api/v1/<resource>/:id`, `DELETE /api/v1/<resource>/:id`.
    - Strict input validation (Zod / FormRequest / Pydantic); error shape `{ error: { code, message, fields } }` with HTTP `400`/`422`; parameterized queries only.
  - **Action**: Implement `<ResourceName>` read/write handlers against the real DB with strict schema validation, pagination cap (`limit <= 100`), and RBAC enforcement.
  - **Out of Scope**: Do NOT touch other resources (separate `M06-BE-02..N` tasks) or frontend pages.
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-BE-01 && <typecheck-cmd> && <test-cmd> <resource>` + `curl` sending invalid payload (`400`/`422` structured error) and valid payload (`201` persisted in real DB).
  - **Expected**: `verify-task` & typecheck exit 0; dirty payload rejected cleanly; valid mutation persists to real DB.
  - **Source trace**: `FSD.md §API-<ResourceName>`, `F-0x`, `REQ-0x`
  - **Human Check**: Spot-check `curl` request/response JSON shapes against `FSD.md` API contract.
  - **Exports / Handoff**: `<exact route URLs, exported action/handler names, request/response TS/DTO types>`
  - **Evidence**: `<raw curl/test output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-BE-02: `<EngineName>` Core Business Calculation Engine**
  - **Files**: `<be-dir>/engine/<engine>.<ext>`, `<tests-dir>/<engine>.test.<ext>`
  - **Read First**: `docs/specs/FSD.md` (§Business Rules `<EngineName>`), `docs/specs/PRD.md` (ACs), `<skill-dir>/templates/04-dev-execution/checklists/BACKEND_CHECKLIST.md`
  - **Must Reuse**: Domain types from `M06-DB-0x` / `M06-BE-01`
  - **Depends**: `M06-DB-0x`
  - **Contract Lock**:
    - Exact domain formula(s), rounding rule (integer cents / IDR `BIGINT`), and edge-case invariants (zero, negative, overflow, concurrent row lock `ORDER BY id ASC` if mutating shared stock/balance).
  - **Action**: Implement pure deterministic calculation engine + unit tests covering normal, zero, boundary, and invalid-input cases.
  - **Out of Scope**: No UI components or unrelated endpoints.
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-BE-02 && <typecheck-cmd> && <test-cmd> <engine>`
  - **Expected**: 100% unit assertions pass, exit 0, zero floating-point drift.
  - **Source trace**: `PRD.md AC-xx`, `FSD.md §Business-Logic`
  - **Human Check**: Confirm test assertions cover the exact financial/domain formulas agreed in PRD/FSD.
  - **Exports / Handoff**: `<exported function signatures, input/output types, error codes>`
  - **Evidence**: `<raw test output>` | Approved: [YYYY-MM-DD] by [Your Name]

*(Repeat `M06-BE-03..N` — 1 task per remaining resource or business engine in `FSD.md`.)*

---

## Sprint 4: UI Design System & Reusable Components (Split into Atomic Batches ≤3)

*(Never dump tokens + 10 components into one task. Build tokens first, then small primitive batches, then composite batches composing primitives verbatim.)*

- [ ] **M06-UI-01: Design Tokens & Typography Registration**
  - **Files**: `<globals-css-file>`, `<theme-config-file>`
  - **Read First**: `./DESIGN.md`, `docs/design/shared/css/styles.css`
  - **Must Reuse**: Exact CSS custom properties, semantic triad, spacing, radius, shadow, z-index, and font families from `./DESIGN.md`
  - **Depends**: `M06-SETUP-02`
  - **Contract Lock**:
    - Every color, surface, border, font, radius, shadow, and z-index (`modal z-50`, `popover z-55`, `toast z-60`) registered verbatim from `./DESIGN.md`.
    - Zero default Tailwind blue (`#3B82F6`), zero unmapped hex tokens, `16px` base input font size, `tabular-nums` utility ready.
  - **Action**: Register all `./DESIGN.md` tokens (including light/dark variables and `prefers-reduced-motion` rules) in global stylesheet and theme config.
  - **Out of Scope**: No UI components or screen pages yet.
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-UI-01 && <typecheck-cmd> && <build-cmd>`
  - **Expected**: `verify-task` and build exit 0; all CSS variables resolve cleanly.
  - **Source trace**: `DESIGN.md`, `CMP-00`
  - **Human Check**: Inspect `<globals-css-file>` side-by-side against `./DESIGN.md` confirming exact hex/font/z-index parity.
  - **Exports / Handoff**: `<CSS variable names & Tailwind/theme token aliases>`
  - **Evidence**: `<raw build output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-UI-02: Core Atomic Primitives (`Button`, `Input`, `FormField`, `Badge`)**
  - **Files**: `<ui-dir>/button.<ext>`, `<ui-dir>/input.<ext>`, `<ui-dir>/form-field.<ext>`, `<ui-dir>/badge.<ext>`
  - **Read First**: `./DESIGN.md`, `docs/specs/COMPONENT_REQUIREMENTS.md` (§3.1 `CMP-01..05`), `docs/design/components/index.html`, `Exports / Handoff` of `M06-UI-01`
  - **Must Reuse**: Tokens registered in `M06-UI-01` (zero hardcoded hex or ad-hoc styles)
  - **Depends**: `M06-UI-01`
  - **Contract Lock**:
    - `Button`: variants matching `CMP-01`, `isLoading` pending state (`disabled={isSubmitting}` + spinner), `focus-visible:ring-2`, ≥44px touch target where interactive.
    - `Input` / `FormField`: 16px mobile font size, inline error ≥13px & ≥4.5:1, non-disabled pristine submit pattern.
  - **Action**: Implement atomic primitives matching the human-ACC'd `docs/design/components/index.html` anatomy verbatim.
  - **Out of Scope**: Do NOT build modals, tables, or full pages yet.
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-UI-02 && <typecheck-cmd> && <build-cmd>`
  - **Expected**: `verify-task` (including `uiux_audit.py --mode app --fail-on noticeable`) and build exit 0.
  - **Source trace**: `COMPONENT_REQUIREMENTS.md CMP-01..05`
  - **Human Check**: Confirm component props/variants match `docs/design/components/index.html` with visible focus rings and 16px inputs.
  - **Exports / Handoff**: `<exact file paths & exported component/prop signatures>`
  - **Evidence**: `<raw audit & build output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-UI-03: Interaction & Overlay Composites (`Modal`, `ConfirmDialog`, `Toast`, `DataTable`)**
  - **Files**: `<ui-shared-dir>/modal.<ext>`, `<ui-shared-dir>/confirm-dialog.<ext>`, `<ui-shared-dir>/toast.<ext>`, `<ui-shared-dir>/data-table.<ext>`
  - **Read First**: `./DESIGN.md`, `docs/specs/COMPONENT_REQUIREMENTS.md` (§3.2), `docs/design/components/index.html`, `Exports / Handoff` of `M06-UI-02`
  - **Must Reuse**: `Button`, `Input`, `Badge` exported by `M06-UI-02` verbatim (zero ad-hoc button/input styling)
  - **Depends**: `M06-UI-02`
  - **Contract Lock**:
    - `Modal`/`ConfirmDialog`: `z-50`, `max-height: 90dvh; overflow-y: auto`, focus trap, `Escape` dismisses.
    - `Toast`: `z-60`, success auto-dismisses, error/offline toasts persist until dismissed.
    - `DataTable`: reflows into stacked key-value cards below `640px`.
  - **Action**: Implement composite components composing `M06-UI-02` primitives verbatim. (Split into `M06-UI-04` if domain organisms like `POSCartDock` or custom `PopoverSelect` are in scope.)
  - **Out of Scope**: No screen-level pages or API calls.
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-UI-03 && <typecheck-cmd> && <test-cmd> components` (or `<build-cmd>`)
  - **Expected**: `verify-task` (`uiux_audit.py`) and build/tests exit 0; Escape/focus-trap/mobile-reflow verified.
  - **Source trace**: `COMPONENT_REQUIREMENTS.md CMP-06..NN`
  - **Human Check**: Verify `Escape` closes modal, mobile table reflows cleanly at 375px, and error toast stays until dismissed.
  - **Exports / Handoff**: `<exact file paths & exported composite/prop signatures>`
  - **Evidence**: `<raw audit & build output>` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 5: Frontend Screens (1-to-1 SITEMAP Parity + Live BE Wire-Up)

*(Generate **EXACTLY ONE task per `SCR-xx`** in `SITEMAP.md`. Every screen MUST wire directly to its real Sprint 2/3 backend endpoints — **mock-only / hardcoded-array screens are strictly forbidden**.)*

- [ ] **M06-FE-01: Screen View [SCR-01] Landing / App Shell**
  - **Files**: `<fe-dir>/page.<ext>`, `<ui-shared-dir>/app-shell.<ext>`
  - **Read First**: `./DESIGN.md`, `docs/design/screens/<role>/SCR-01.html`, `docs/specs/STATE_COPY.md`, `Exports / Handoff` of `M06-UI-02..03`, `<skill-dir>/templates/04-dev-execution/checklists/FRONTEND_CHECKLIST.md`
  - **Must Reuse**: `Button`, `Badge`, `Toast` from `<ui-dir>` & brand assets from `M06-SETUP-02` (zero ad-hoc controls)
  - **Depends**: `M06-UI-03`
  - **Prototype**: `docs/design/screens/<role>/SCR-01.html` (frozen in M04 — layout source of truth)
  - **API / Data Binding**: `GET /api/auth/me` (or `N/A — public static landing` per FSD); zero hardcoded mock user objects.
  - **Contract Lock**:
    - Exact shell archetype (`--layout-shell: top-nav | sidebar`), section order, spacing, and copy from `SCR-01.html` & `STATE_COPY.md`.
    - All 5 states wired (idle/loading/empty/error/success); record `/* SCR-01 */` port traceability in code comment/test/screen-map (NEVER in rendered UI copy).
  - **Action**: Port `SCR-01.html` layout, responsive `<768px` navigation, and micro-interactions using `<ui-dir>` components and connect live session/data state.
  - **Out of Scope**: Do NOT implement other `SCR-xx` routes or modify backend handlers.
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-FE-01 && <typecheck-cmd> && curl -fsSL -o /dev/null -w "%{http_code}\n" <base-url>/` (expects `200`).
  - **Expected**: `verify-task` (`uiux_audit.py`) exit 0, typecheck exit 0, HTTP `200`, zero console/hydration errors.
  - **Source trace**: `SCR-01`, `SITEMAP.md`, `DESIGN_SPEC.md`
  - **Human Check**: Open `docs/design/screens/<role>/SCR-01.html` and `<base-url>/` side by side at `1440px` and `375px` — confirm identical grid, header/sidebar, typography, colors, and zero horizontal scroll.
  - **Exports / Handoff**: `<route path, AppShell props, screen traceability ref in test/manifest>`
  - **Evidence**: `<raw verify-task & curl output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-FE-02: Screen View [SCR-02] Authentication Portal (Wired to Real Auth API)**
  - **Files**: `<fe-dir>/login/page.<ext>`
  - **Read First**: `./DESIGN.md`, `docs/design/screens/<role>/SCR-02.html`, `docs/specs/STATE_COPY.md`, `Exports / Handoff` of `M06-AUTH-01` & `M06-UI-02..03`, `<skill-dir>/templates/04-dev-execution/checklists/FRONTEND_CHECKLIST.md`
  - **Must Reuse**: `Button`, `Input`, `FormField`, `Toast` from `M06-UI-02..03` verbatim
  - **Depends**: `M06-AUTH-01`, `M06-UI-03`
  - **Prototype**: `docs/design/screens/<role>/SCR-02.html` (frozen in M04)
  - **API / Data Binding**: `POST /api/auth/login` (from `M06-AUTH-01`) → on `200` redirect to role home; on `401`/`422` surface real server error inline / in error `Toast` (never fake success, never empty `catch {}`).
  - **Contract Lock**:
    - Pristine submit stays enabled (triggers inline validation + focuses first invalid field); `disabled={isSubmitting}` during request.
    - Inputs ≥16px on mobile; zero hardcoded demo credentials or mock auth bypass; record `/* SCR-02 */` port traceability in code comment/test/screen-map (NEVER in rendered UI copy).
  - **Action**: Port `SCR-02.html` verbatim and wire form submission directly to `POST /api/auth/login`.
  - **Out of Scope**: Do NOT alter auth backend handlers or build register/dashboard pages here.
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-FE-02 && <typecheck-cmd> && curl -fsSL -o /dev/null -w "%{http_code}\n" <base-url>/login` (expects `200`).
  - **Expected**: `verify-task` & typecheck exit 0, HTTP `200`, form submits to real backend with real inline error on `401`.
  - **Source trace**: `SCR-02`, `F-01`, `AC-01.1`
  - **Human Check**: Compare `SCR-02.html` and `<base-url>/login` side by side, then test 3 flows yourself: (1) empty submit (inline error + autofocus, no crash), (2) wrong password (real `401` error shown, no redirect), (3) valid seeded credentials (redirects cleanly with `HttpOnly` session).
  - **Exports / Handoff**: `<login route path & post-login redirect behavior>`
  - **Evidence**: `<raw verify-task & curl output>` | Approved: [YYYY-MM-DD] by [Your Name]

*(Repeat `M06-FE-03..N` — one task per remaining `SCR-xx` screen in `SITEMAP.md`, each explicitly binding its real `M06-BE-xx` endpoints in `API / Data Binding`.)*

---

## Sprint 6: External Integrations & Webhooks (M06-INT — mark `M06-INT: N/A — <reason>` if none)

- [ ] **M06-INT-01: `<Provider>` Payment Gateway & Webhook Handler**
  - **Files**: `<be-dir>/webhooks/<provider>.<ext>`, `<be-dir>/integrations/<provider>.<ext>`
  - **Read First**: `docs/specs/FSD.md` (§Integrations), `Exports / Handoff` of `M06-DB-0x` & `M06-BE-0x`, `<skill-dir>/templates/04-dev-execution/checklists/INTEGRATION_CHECKLIST.md`, official `<Provider>` SDK docs
  - **Must Reuse**: Real ledger/order tables from Sprint 1 and `idempotency_keys` guard
  - **Depends**: `M06-BE-01`
  - **Contract Lock**:
    - Cryptographic signature verification (HMAC / provider header) using constant-time compare; invalid signature → `401`/`403`.
    - Duplicate `event_id` / `idempotency_key` → `200` no-op (never double-credits ledger).
  - **Action**: Implement checkout session adapter and idempotent webhook receiver with signature verification and replay protection.
  - **Out of Scope**: No unrelated UI screens or schema changes outside declared files.
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-INT-01 && <test-cmd> webhook` + `curl` sending (1) invalid signature (`401`/`403`), (2) valid payload (`200` + ledger updated), (3) duplicate replay (`200` + identical ledger balance).
  - **Expected**: `verify-task` & tests exit 0; invalid signature rejected; duplicate event produces zero duplicate ledger rows.
  - **Source trace**: `FSD.md §Integrations`, `F-0x`
  - **Human Check**: Confirm raw `curl`/test logs prove invalid signature rejection and identical DB balance after duplicate webhook delivery.
  - **Exports / Handoff**: `<webhook URL, signature header verified, idempotency table/key used>`
  - **Evidence**: `<raw curl/test output>` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 7: Automated Testing (M06-TEST — M07 Entry)

- [ ] **M06-TEST-01: Integration & E2E Critical User Journeys**
  - **Files**: `<tests-dir>/sit/*`, `<tests-dir>/e2e/*`
  - **Read First**: `docs/specs/PRD.md` (Acceptance Criteria), `docs/specs/wireflows/`, `Exports / Handoff` of Sprint 3 & Sprint 5
  - **Must Reuse**: Seeded accounts from `M06-DB-0N` and real running app/DB (zero mocked DB repos for SIT)
  - **Depends**: Sprint 5 (`M06-FE-*`), Sprint 6 (`M06-INT-*`)
  - **Contract Lock**:
    - Covers happy path + sad path (invalid input, `401`/`403`, duplicate submission) for every P0 flow.
    - Condition-based async waiting only (zero blind `sleep` / `setTimeout`).
  - **Action**: Write and run SIT + E2E tests for core P0 journeys end-to-end against real DB & routes.
  - **Out of Scope**: Do NOT modify production business logic unless fixing a verified bug (record bugfix separately).
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-TEST-01 && <test-cmd>`
  - **Expected**: 100% test assertions pass, exit 0, zero flaky sleep waits.
  - **Source trace**: `PRD.md §Acceptance-Criteria`, `SCENARIOS_WF01..NN`
  - **Human Check**: Review full test runner summary confirming zero skipped/mocked P0 journeys.
  - **Exports / Handoff**: `<test suite commands & pass counts>`
  - **Evidence**: `<raw test runner output>` | Approved: [YYYY-MM-DD] by [Your Name]

---

## Sprint 8: Hard Release Gate (M06-GATE)

- [ ] **M06-GATE-01: Production Build, Evidence Manifest & Local Verification**
  - **Files**: `artifacts/final-evidence.md`, `VERIFY_LOCAL.md`
  - **Read First**: `./VERIFY_LOCAL.md`, `./RUNBOOK_LOCAL.md`, `artifacts/final-evidence.md`
  - **Must Reuse**: All raw probe/test outputs captured across Sprints 0–7
  - **Depends**: `M06-TEST-01`
  - **Contract Lock**:
    - `<build-cmd>`, `<typecheck-cmd>`, and `check_evidence.py` all exit 0; zero `@ts-ignore`/`as any`; `'use client'` island inventory recorded in `VERIFY_LOCAL.md` §4C (if SSR stack).
    - `VERIFY_LOCAL.md` MUST explicitly include human-only checks covering **runtime contrast (DevTools/computed)** AND **interactive component behavior (dropdown/popover/modal)** (`M06.sh` gate-enforced).
  - **Action**: Run fresh full build + typecheck + `check_evidence.py` and populate `VERIFY_LOCAL.md` with exact commands, raw outputs, date, and human-only checks.
  - **Out of Scope**: No new features or git commits.
  - **Verify**: `"<skill-dir>/scripts/verify/verify-task.sh" M06-GATE-01 && <typecheck-cmd> && <build-cmd> && python3 "<skill-dir>/scripts/verify/check_evidence.py" . --report artifacts/final-evidence.md`
  - **Expected**: All commands exit 0; every task evidence path resolves cleanly.
  - **Source trace**: `M06 STEP 7–8`
  - **Human Check**: Inspect `VERIFY_LOCAL.md` and confirm the build/test output matches your local run.
  - **Exports / Handoff**: `VERIFY_LOCAL.md`, `artifacts/final-evidence.md`
  - **Evidence**: `<raw build & check_evidence output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-GATE-02: AI Pre-Merge Review Log**
  - **Files**: `AI_REVIEW_LOG.md`
  - **Read First**: `<skill-dir>/templates/04-dev-execution/AI_CODE_REVIEW_CHECKLIST_TEMPLATE.md`, `git diff --stat`
  - **Must Reuse**: `AI_CODE_REVIEW_CHECKLIST_TEMPLATE.md` structure verbatim
  - **Depends**: `M06-GATE-01`
  - **Contract Lock**:
    - 5-point review per changed file (TODO trace, verified imports/APIs, zero secrets/slop, test coverage, single logical change) + severity tags (`[BLOCKER]`/`[BUG]`/`[SECURITY]`/`[PERF]`/`[SUGGESTION]`); zero open `[BLOCKER]`/`[SECURITY]`.
  - **Action**: Audit the actual diff and record findings and dispositions in `AI_REVIEW_LOG.md`.
  - **Out of Scope**: No merge/commit — human performs git operations.
  - **Verify**: `test -s AI_REVIEW_LOG.md && ! grep -E '\[BLOCKER\].*OPEN|\[SECURITY\].*OPEN' AI_REVIEW_LOG.md`
  - **Expected**: Non-empty `AI_REVIEW_LOG.md` with zero unresolved blockers/security items.
  - **Source trace**: `M06 STEP 7`
  - **Human Check**: Review `AI_REVIEW_LOG.md` dispositions and confirm any accepted risks are signed off.
  - **Exports / Handoff**: `AI_REVIEW_LOG.md`
  - **Evidence**: `<raw verify output>` | Approved: [YYYY-MM-DD] by [Your Name]

- [ ] **M06-GATE-03: Progress Tracker & Human-Only Git Handoff**
  - **Files**: `DEVELOPMENT_PROGRESS_TRACKER.md`, `RUNBOOK_LOCAL.md`
  - **Read First**: `<skill-dir>/templates/04-dev-execution/DEVELOPMENT_PROGRESS_TRACKER.md`, `./AGENTS.md`, `docs/specs/FSD.md`
  - **Must Reuse**: Locked stack metadata from §0
  - **Depends**: `M06-GATE-02`
  - **Contract Lock**:
    - AI agents MUST NEVER run `git commit`, `git push`, `git merge`, or `git tag`.
    - `./scripts/gates/validate-gate.sh M06` (or `.ps1`) exits `0` (or `5` for approved Solo Capacity Override).
  - **Action**: Populate `DEVELOPMENT_PROGRESS_TRACKER.md` (zero unresolved placeholders), finalize `RUNBOOK_LOCAL.md`, run `validate-gate.sh M06`, and hand off to the human to commit, merge to `staging`, and tag Alpha.
  - **Out of Scope**: Zero git mutations (`commit`/`push`/`merge`/`tag`) by agent.
  - **Verify**: `git status -s && "<skill-dir>/scripts/gates/validate-gate.sh" M06` (Windows: `"<skill-dir>/scripts/gates/validate-gate.ps1" M06`)
  - **Expected**: `validate-gate` exits `0` (or `5`); working tree clean of temp/secret files and ready for human commit.
  - **Source trace**: `M06 STEP 7–8`, `AUTHORITY.md`
  - **Human Check**: Review `git diff`, commit and merge to `staging` from your own terminal, and confirm `validate-gate.sh M06` output.
  - **Exports / Handoff**: `DEVELOPMENT_PROGRESS_TRACKER.md`, `RUNBOOK_LOCAL.md`, clean staging handoff
  - **Evidence**: `<raw validate-gate output>` | Approved: [YYYY-MM-DD] by [Your Name]
