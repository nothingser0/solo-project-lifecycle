#!/usr/bin/env bash
# generate-todo.sh — Stack-aware TODO.md generator from frozen specs (M06 STEP 5).
# Usage: ./scripts/scaffold/generate-todo.sh [dest_path]

set -euo pipefail

DEST="${1:-TODO.md}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
FSD_PATH="docs/specs/FSD.md"
SITEMAP_PATH="docs/specs/SITEMAP.md"
COMPONENTS_PATH="docs/specs/COMPONENT_REQUIREMENTS.md"
DESIGN_PATH="DESIGN.md"
DATE=$(date +%Y-%m-%d 2>/dev/null || date -u +%F)

# Fallbacks
[ -f "$SITEMAP_PATH" ] || SITEMAP_PATH="SITEMAP.md"
[ -f "$FSD_PATH" ] || FSD_PATH="FSD.md"
[ -f "$FSD_PATH" ] || [ ! -f "PROJECT_LITE.md" ] || FSD_PATH="PROJECT_LITE.md"
[ -f "$COMPONENTS_PATH" ] || COMPONENTS_PATH="COMPONENT_REQUIREMENTS.md"
[ -f "$DESIGN_PATH" ] || DESIGN_PATH="docs/design/DESIGN.md"

# Detect locked stack from FSD/PROJECT_LITE or project manifest
STACK="nextjs"
SPEC_TEXT=""
[ -f "$FSD_PATH" ] && SPEC_TEXT="$(cat "$FSD_PATH" 2>/dev/null || true)"

if [ -f "composer.json" ] || printf '%s' "$SPEC_TEXT" | grep -qiE "Stack Decision LOCKED:.*laravel"; then
    STACK="laravel"
elif [ -f "manage.py" ] || printf '%s' "$SPEC_TEXT" | grep -qiE "Stack Decision LOCKED:.*django"; then
    STACK="django"
elif { [ -f "requirements.txt" ] && grep -qi '^fastapi' requirements.txt 2>/dev/null; } || { [ -f "pyproject.toml" ] && grep -qi 'fastapi' pyproject.toml 2>/dev/null; } || printf '%s' "$SPEC_TEXT" | grep -qiE "Stack Decision LOCKED:.*fastapi"; then
    STACK="fastapi"
elif [ -f "go.mod" ] || printf '%s' "$SPEC_TEXT" | grep -qiE "Stack Decision LOCKED:.*\bgo\b"; then
    STACK="go"
elif [ -f "Gemfile" ] || printf '%s' "$SPEC_TEXT" | grep -qiE "Stack Decision LOCKED:.*rails"; then
    STACK="rails"
elif { [ -f "package.json" ] && grep -qi '"@sveltejs/kit"' package.json 2>/dev/null; } || printf '%s' "$SPEC_TEXT" | grep -qiE "Stack Decision LOCKED:.*sveltekit"; then
    STACK="sveltekit"
elif { [ -f "package.json" ] && grep -qi '"nuxt"' package.json 2>/dev/null; } || printf '%s' "$SPEC_TEXT" | grep -qiE "Stack Decision LOCKED:.*nuxt"; then
    STACK="nuxt"
elif { [ -f "package.json" ] && grep -qi '"expo"' package.json 2>/dev/null; } || printf '%s' "$SPEC_TEXT" | grep -qiE "Stack Decision LOCKED:.*expo"; then
    STACK="expo"
fi

case "$STACK" in
    laravel)
        DB_DIR="database/migrations"
        SEED_FILE="database/seeders/DatabaseSeeder.php"
        BE_DIR="app/Http/Controllers"
        UI_DIR="resources/views/components"
        FE_DIR="resources/views"
        DEV_CMD="php artisan serve"
        BASE_URL="http://localhost:8000"
        TYPECHECK_CMD="./vendor/bin/phpstan analyse"
        TEST_CMD="php artisan test"
        BUILD_CMD="npm run build"
        ;;
    django)
        DB_DIR="apps/core/migrations"
        SEED_FILE="apps/core/management/commands/seed.py"
        BE_DIR="apps/api"
        UI_DIR="templates/components"
        FE_DIR="templates"
        DEV_CMD="python manage.py runserver"
        BASE_URL="http://localhost:8000"
        TYPECHECK_CMD="mypy ."
        TEST_CMD="pytest"
        BUILD_CMD="python manage.py check --deploy"
        ;;
    fastapi)
        DB_DIR="alembic/versions"
        SEED_FILE="app/db/seed.py"
        BE_DIR="app/api"
        UI_DIR="templates/components"
        FE_DIR="templates"
        DEV_CMD="uvicorn app.main:app --reload"
        BASE_URL="http://localhost:8000"
        TYPECHECK_CMD="mypy app"
        TEST_CMD="pytest"
        BUILD_CMD="ruff check ."
        ;;
    go)
        DB_DIR="db/migrations"
        SEED_FILE="cmd/seed/main.go"
        BE_DIR="internal/handlers"
        UI_DIR="web/components"
        FE_DIR="web/pages"
        DEV_CMD="go run ./cmd/api"
        BASE_URL="http://localhost:8080"
        TYPECHECK_CMD="go vet ./..."
        TEST_CMD="go test ./..."
        BUILD_CMD="go build ./..."
        ;;
    rails)
        DB_DIR="db/migrate"
        SEED_FILE="db/seeds.rb"
        BE_DIR="app/controllers"
        UI_DIR="app/views/components"
        FE_DIR="app/views"
        DEV_CMD="bin/rails server"
        BASE_URL="http://localhost:3000"
        TYPECHECK_CMD="bundle exec rubocop"
        TEST_CMD="bundle exec rspec"
        BUILD_CMD="bin/rails assets:precompile"
        ;;
    sveltekit)
        DB_DIR="drizzle/migrations"
        SEED_FILE="src/lib/server/db/seed.ts"
        BE_DIR="src/routes/api"
        UI_DIR="src/lib/components/ui"
        FE_DIR="src/routes"
        DEV_CMD="pnpm dev"
        BASE_URL="http://localhost:5173"
        TYPECHECK_CMD="pnpm check"
        TEST_CMD="pnpm test"
        BUILD_CMD="pnpm build"
        ;;
    nuxt)
        DB_DIR="server/database/migrations"
        SEED_FILE="server/database/seed.ts"
        BE_DIR="server/api"
        UI_DIR="components/ui"
        FE_DIR="pages"
        DEV_CMD="pnpm dev"
        BASE_URL="http://localhost:3000"
        TYPECHECK_CMD="pnpm nuxi typecheck"
        TEST_CMD="pnpm test"
        BUILD_CMD="pnpm build"
        ;;
    expo)
        DB_DIR="db/migrations"
        SEED_FILE="db/seed.ts"
        BE_DIR="src/api"
        UI_DIR="components/ui"
        FE_DIR="app"
        DEV_CMD="npx expo start"
        BASE_URL="http://localhost:8081"
        TYPECHECK_CMD="npx tsc --noEmit"
        TEST_CMD="npm test"
        BUILD_CMD="npx expo-doctor@latest"
        ;;
    *)
        DB_DIR="prisma/migrations"
        SEED_FILE="prisma/seed.ts"
        BE_DIR="src/app/api"
        UI_DIR="src/components/ui"
        FE_DIR="src/app"
        DEV_CMD="pnpm dev"
        BASE_URL="http://localhost:3000"
        TYPECHECK_CMD="pnpm tsc --noEmit"
        TEST_CMD="pnpm test"
        BUILD_CMD="pnpm build"
        ;;
esac

echo "=== Generating $DEST (detected stack: $STACK) ==="

cat <<EOF > "$DEST"
# TODO.md — Engineering Execution Plan & Automated Quality Gates

> **Generated on**: $DATE · **Detected stack**: \`$STACK\`
> **Role**: Sequential atomic task list (M06 STEP 5). Read \`Read First\` + \`Exports / Handoff\` from \`Depends:\`, print a 5-line Pre-Code Fact Check, implement ONE task within \`Files:\`, run \`verify-task\` + functional \`Verify\`, fill \`Exports / Handoff\`, and STOP.
> **Approval Protocol**: When the human replies "approve", "approved", "acc", or "ok lanjut", mark \`- [x]\`, paste raw output under \`Evidence:\`, and append \`Approved: YYYY-MM-DD by <name>\`.
> **Fresh Session Hygiene**: Start a new chat/thread at each Sprint boundary (or every 3-5 tasks) to prevent context drift.

## 0. Locked Stack Command Map

| Slot | Locked Value |
| :--- | :--- |
| **Skill Repo Path** | \`$SKILL_DIR\` |
| **Stack** | \`$STACK\` |
| **DB / Migrations** | \`$DB_DIR\` (\`$SEED_FILE\`) |
| **Backend / API** | \`$BE_DIR\` |
| **UI Components** | \`$UI_DIR\` |
| **Screens / Pages** | \`$FE_DIR\` |
| **Dev Server & URL** | \`$DEV_CMD\` · \`$BASE_URL\` |
| **Typecheck / Static** | \`$TYPECHECK_CMD\` |
| **Test / Build** | \`$TEST_CMD\` · \`$BUILD_CMD\` |

### 0.1 Live Execution Pointer (Updated by Agent After Every Turn)

- **Active Sprint**: \`Sprint 0: Environment Audit & Specs Pre-Read\`
- **Next Task**: \`M06-SETUP-01\`
- **Completed**: \`0 / pending\`
- **Active Blocker**: \`None\`
- **Last Human Commit**: \`initial\`

### 0.2 Human Execution Cheat Sheet

- **Pre-Approval Audit (STEP 5)**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" --audit-todo\`
- **Start 1 Task**: *"Kerjakan \`<TASK_ID>\` di TODO.md. Baca Read First + Exports dari Depends, tampilkan Pre-Code Fact Check 5 baris dulu, implementasi hanya dalam batas Files:, lalu jalankan verify-task + Verify, isi Exports / Handoff, dan STOP."*
- **Fresh Chat (tiap ganti Sprint / 3–5 task)**: *"Baca ./AGENTS.md, ./DESIGN.md, dan §0 + §0.1 di ./TODO.md, lalu kerjakan Next Task sesuai protokol."*
- **Approve**: *"acc, centang [x] dengan Approved hari ini atas nama <Namamu>, update §0.1, lalu lanjut task berikutnya."*
- **Reject** *(3x gagal = STOP & audit akar masalah)*: *"belum cocok: <detail>. Perbaiki di task yang sama, re-run verify-task + Verify, dan STOP."*

---

## Sprint 0: Environment Audit & Specs Pre-Read (MANDATORY FIRST)

- [ ] **M06-SETUP-01: Local Environment, DB Connectivity & Version Lock Audit**
  - **Files**: \`.env.local\`, \`RUNBOOK_LOCAL.md\`
  - **Read First**: \`$FSD_PATH\` (§Stack Lock), \`./AGENTS.md\`, \`./.env.example\`
  - **Must Reuse**: Existing scaffold from M06 STEP 1 and \`./.env.example\`
  - **Depends**: None (M06 STEP 1–3 already completed)
  - **Contract Lock**: Lockfile major.minor matches FSD; \`./AGENTS.md\` upgraded (≥500B); \`_scaffold/\` deleted; \`.env.local\` complete.
  - **Action**: Populate \`.env.local\`, verify live DB connectivity, confirm \`_scaffold/\` is removed, and document exact run commands in \`RUNBOOK_LOCAL.md\`.
  - **Out of Scope**: Do NOT re-run framework scaffolding; no schema, API, or UI code.
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-SETUP-01 && "$SKILL_DIR/scripts/verify/verify-framework-version.sh"\`
  - **Expected**: \`verify-task\` and version gate exit 0; \`$DEV_CMD\` boots clean on \`$BASE_URL\`.
  - **Source trace**: \`N/A — M06 STEP 1–3 audit\`
  - **Human Check**: Run \`$DEV_CMD\` in your terminal, open \`$BASE_URL\`, and confirm zero startup errors.
  - **Exports / Handoff**:
  - **Evidence**:

- [ ] **M06-SETUP-02: Brand Assets & Static Identity Wiring**
  - **Files**: \`public/*\`, \`assets/*\`
  - **Read First**: \`$DESIGN_PATH\`, \`docs/design/brand/\`, \`docs/specs/LOGO_DESIGN_BRIEF.md\`
  - **Must Reuse**: Approved vector SVGs in \`docs/design/brand/\` and staged media in \`assets/media/\`
  - **Depends**: \`M06-SETUP-01\`
  - **Contract Lock**: Zero \`<text>\`/raster \`<image>\` in SVGs (\`svg_audit.py\` 0 FAIL); webfonts match \`$DESIGN_PATH\`.
  - **Action**: Copy approved brand SVGs, favicon, and media into static assets and wire font imports.
  - **Out of Scope**: No UI components, business pages, or DB files.
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-SETUP-02 && python3 "$SKILL_DIR/scripts/design/svg_audit.py" docs/design/brand/logo.svg && $BUILD_CMD\`
  - **Expected**: \`svg_audit.py\` 0 FAIL and build exits 0.
  - **Source trace**: \`M04 Brand Assets\`, \`DESIGN.md\`
  - **Human Check**: Confirm favicon and brand logo render crisply in browser.
  - **Exports / Handoff**:
  - **Evidence**:

- [ ] **M06-SETUP-03: Specs Pre-Read Sign-Off (ALL SCALES)**
  - **Files**: \`docs/pm/PROJECT_STATE.md\`
  - **Read First**: \`./AGENTS.md\`, \`./CONTEXT.md\`, \`$DESIGN_PATH\`, \`$FSD_PATH\`, \`$SITEMAP_PATH\`, \`docs/specs/DESIGN_SPEC.md\`
  - **Must Reuse**: Locked IDs (\`F-xx\`, \`REQ-xx\`, \`SCR-xx\`, \`CMP-xx\`) verbatim
  - **Depends**: \`M06-SETUP-01\`
  - **Contract Lock**: Status transitions, RBAC roles, idempotency rules, and \`SCR-xx\` count match frozen specs 100%.
  - **Action**: Read all required specs in full and summarize domain status transitions, RBAC matrix, and screen inventory before Sprint 1.
  - **Out of Scope**: Zero code edits.
  - **Verify**: \`test -s AGENTS.md && test -s $DESIGN_PATH && test -s $SITEMAP_PATH && test -s $FSD_PATH\`
  - **Expected**: All required specs present and summarized accurately.
  - **Source trace**: \`M04/M05 Frozen Specs\`
  - **Human Check**: Confirm summarized roles, tables, and \`SCR-xx\` count match your approved specs.
  - **Exports / Handoff**:
  - **Evidence**:

---

## Sprint 1: Database Foundation & Migrations (M06-DB — ALWAYS BEFORE AUTH & BE)

EOF

# Extract DB Tables from FSD.md or schema.prisma
TABLES=""
if [ -f "$FSD_PATH" ]; then
    TABLES=$(grep -iE "CREATE TABLE" "$FSD_PATH" | awk '{print $3}' | tr -d '("`' | sort -u || true)
    if [ -z "$TABLES" ]; then
        TABLES=$(grep -E "^model [A-Za-z0-9_]+" "$FSD_PATH" | awk '{print $2}' | sort -u || true)
    fi
fi
if [ -z "$TABLES" ] && [ -f "prisma/schema.prisma" ]; then
    TABLES=$(grep -E "^model [A-Za-z0-9_]+" "prisma/schema.prisma" | awk '{print $2}' | sort -u || true)
fi

DB_INDEX=1
if [ -n "$TABLES" ]; then
    for TBL in $TABLES; do
        PAD_ID=$(printf "%02d" "$DB_INDEX")
        cat <<EOF >> "$DEST"
- [ ] **M06-DB-$PAD_ID: Schema Migration for Table/Model \`$TBL\`**
  - **Files**: \`$DB_DIR/*$TBL*\`, \`artifacts/final-evidence.md\`
  - **Read First**: \`$FSD_PATH\` (§DDL/RLS for \`$TBL\`), existing \`$DB_DIR\`
  - **Must Reuse**: DB connection and migration runner verified in \`M06-SETUP-01\`
  - **Depends**: \`M06-SETUP-03\`
  - **Contract Lock**: Exact \`$TBL\` columns/types per FSD; money as \`BIGINT\`/\`NUMERIC(15,2)\` (never \`FLOAT\`); explicit FK indexes & CHECK constraints.
  - **Action**: Author reversible up/down migration for \`$TBL\` with columns, FKs, and indexes.
  - **Out of Scope**: Do NOT bundle unrelated tables, auth handlers, or UI code.
  - **Verify**: Run 3 real-DB probes (migrate up->down->up, \`COUNT(*)\`, \`EXPLAIN\`) into \`artifacts/final-evidence.md\` && \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-DB-$PAD_ID\`
  - **Expected**: \`verify-task\` exit 0; reversible migration and index scan proven against real DB.
  - **Source trace**: \`FSD.md §DDL ($TBL)\`
  - **Human Check**: Confirm real DB target ran \`migrate down\`/up and \`EXPLAIN\` cleanly in \`artifacts/final-evidence.md\`.
  - **Exports / Handoff**:
  - **Evidence**:

EOF
        DB_INDEX=$((DB_INDEX + 1))
    done
else
    cat <<EOF >> "$DEST"
- [ ] **M06-DB-01: Core Identity & Domain Schema Migration**
  - **Files**: \`$DB_DIR/*\`, \`artifacts/final-evidence.md\`
  - **Read First**: \`$FSD_PATH\` (§DDL/RLS), existing \`$DB_DIR\`
  - **Must Reuse**: DB connection verified in \`M06-SETUP-01\`
  - **Depends**: \`M06-SETUP-03\`
  - **Contract Lock**: Reversible up/down migration; money as \`BIGINT\`/\`NUMERIC(15,2)\`; explicit FK indexes.
  - **Action**: Implement core relational tables with foreign keys, indexes, and constraints per FSD (split into M06-DB-02..N if >3 tables).
  - **Out of Scope**: No auth/API handlers or UI code.
  - **Verify**: Run 3 real-DB probes (migrate up->down->up, \`COUNT(*)\`, \`EXPLAIN\`) into \`artifacts/final-evidence.md\` && \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-DB-01\`
  - **Expected**: \`verify-task\` exit 0; reversible migration and index scan proven against real DB.
  - **Source trace**: \`FSD.md §DDL\`
  - **Human Check**: Confirm real DB target ran \`migrate down\`/up and \`EXPLAIN\` cleanly in \`artifacts/final-evidence.md\`.
  - **Exports / Handoff**:
  - **Evidence**:

EOF
    DB_INDEX=2
fi

PAD_ID=$(printf "%02d" "$DB_INDEX")
cat <<EOF >> "$DEST"
- [ ] **M06-DB-$PAD_ID: Idempotent Database Seeding Script**
  - **Files**: \`$SEED_FILE\`, \`artifacts/final-evidence.md\`
  - **Read First**: \`$FSD_PATH\` (§Seed), \`Exports / Handoff\` of \`M06-DB-01..$(printf "%02d" $((DB_INDEX - 1)))\`
  - **Must Reuse**: Exact table/column names exported in Sprint 1 migrations
  - **Depends**: \`M06-DB-01\`
  - **Contract Lock**: Deterministic static UUIDs + UPSERT / \`ON CONFLICT DO NOTHING\`; realistic domain data only.
  - **Action**: Implement idempotent seed script populating domain records and hashed role test accounts.
  - **Out of Scope**: No schema changes or API routes.
  - **Verify**: Run seed script twice recording identical \`COUNT(*)\` in \`artifacts/final-evidence.md\` && \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-DB-$PAD_ID\`
  - **Expected**: Both runs exit 0 with identical row counts and zero duplicate errors.
  - **Source trace**: \`FSD.md §Seed\`
  - **Human Check**: Confirm identical \`COUNT(*)\` across 2 consecutive runs and realistic records.
  - **Exports / Handoff**:
  - **Evidence**:

---
EOF

# Sprint 2: Detect Authentication (AFTER DB!)
HAS_AUTH=0
if [ -f "$SITEMAP_PATH" ] && grep -qiE "/login|/auth|auth|authentication|SCR-02" "$SITEMAP_PATH"; then
    HAS_AUTH=1
elif [ -f "$FSD_PATH" ] && grep -qiE "supabase\.auth|nextauth|session|jwt|cookie|login" "$FSD_PATH"; then
    HAS_AUTH=1
fi

if [ $HAS_AUTH -eq 1 ]; then
cat <<EOF >> "$DEST"

## Sprint 2: Authentication & Authorization / RBAC (M06-AUTH)

- [ ] **M06-AUTH-01: Authentication Flow & Session Management**
  - **Files**: \`$BE_DIR/auth/*\`
  - **Read First**: \`$FSD_PATH\` (§Auth), \`Exports / Handoff\` of \`M06-DB-01\` & \`M06-DB-$PAD_ID\`, \`$SKILL_DIR/templates/04-dev-execution/checklists/BACKEND_CHECKLIST.md\`
  - **Must Reuse**: Real \`users\` table from Sprint 1 migrations
  - **Depends**: \`M06-DB-01\`, \`M06-DB-$PAD_ID\`
  - **Contract Lock**: \`POST /api/auth/login\` (\`200\` + \`HttpOnly\` cookie / \`401\` invalid), \`POST /api/auth/logout\`, \`GET /api/auth/me\`; hashed password compare only.
  - **Action**: Implement login/logout/session verification handlers against the real \`users\` table.
  - **Out of Scope**: No login UI page (Sprint 5) or domain CRUD endpoints (Sprint 3).
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-AUTH-01 && $TEST_CMD\` + \`curl -i\` proving \`401\` on bad password and \`200\` + \`HttpOnly\` cookie on seeded user.
  - **Expected**: \`verify-task\` exit 0; invalid credentials return \`401\`; \`HttpOnly\` session verified.
  - **Source trace**: \`FSD.md §Auth\`
  - **Human Check**: Inspect raw \`curl\` headers confirming \`HttpOnly\` cookie and \`401\` rejection.
  - **Exports / Handoff**:
  - **Evidence**:

- [ ] **M06-AUTH-02: Role-Based Access Control (RBAC) & Route Protection**
  - **Files**: \`$BE_DIR/auth/*\`, middleware / route guards
  - **Read First**: \`$SITEMAP_PATH\` (§RBAC), \`$FSD_PATH\` (§RBAC), \`Exports / Handoff\` of \`M06-AUTH-01\`
  - **Must Reuse**: Session verifier exported by \`M06-AUTH-01\`
  - **Depends**: \`M06-AUTH-01\`
  - **Contract Lock**: Unauthenticated → \`307\`/\`401\`; wrong role → \`403 Forbidden\` (server-enforced).
  - **Action**: Implement central RBAC guard & route middleware enforcing the exact role matrix in \`$SITEMAP_PATH\`.
  - **Out of Scope**: No UI pages or business CRUD logic.
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-AUTH-02 && $TEST_CMD\` + \`curl -i\` proving \`307\`/\`401\` unauth and \`403\` for unauthorized role.
  - **Expected**: Zero RBAC bypasses; exact HTTP codes returned.
  - **Source trace**: \`SITEMAP.md §RBAC\`
  - **Human Check**: Confirm RBAC test output shows \`403\` for restricted role access.
  - **Exports / Handoff**:
  - **Evidence**:

---
EOF
fi

cat <<EOF >> "$DEST"

## Sprint 3: Backend Logic & Domain APIs (M06-BE — 1 Task per Resource/Engine)

- [ ] **M06-BE-01: Primary Resource API Validation & CRUD Handlers**
  - **Files**: \`$BE_DIR/*\`
  - **Read First**: \`$FSD_PATH\` (§API), actual schema in \`$DB_DIR\`, \`Exports / Handoff\` of Sprint 1–2, \`$SKILL_DIR/templates/04-dev-execution/checklists/BACKEND_CHECKLIST.md\`
  - **Must Reuse**: DB client (\`M06-SETUP-01\`) and RBAC guard (\`M06-AUTH-02\`)
  - **Depends**: \`M06-DB-01\`$([ $HAS_AUTH -eq 1 ] && echo ', `M06-AUTH-02`')
  - **Contract Lock**: Strict schema validation (\`400\`/\`422\` structured errors), pagination \`limit <= 100\`, parameterized queries only, zero dummy UUIDs.
  - **Action**: Implement CRUD handlers for the primary FSD resource (split remaining resources into separate \`M06-BE-02..N\` tasks — never bundle all mutations).
  - **Out of Scope**: Do NOT bundle unrelated resources or frontend pages.
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-BE-01 && $TYPECHECK_CMD && $TEST_CMD\` + \`curl\` proving \`400\`/\`422\` on invalid payload and \`201\` persisted in real DB.
  - **Expected**: \`verify-task\` & typecheck exit 0; invalid input rejected; valid write persisted.
  - **Source trace**: \`FSD.md §API\`
  - **Human Check**: Spot-check request/response JSON shapes against \`$FSD_PATH\`.
  - **Exports / Handoff**:
  - **Evidence**:

- [ ] **M06-BE-02: Core Business Calculation Engine**
  - **Files**: \`$BE_DIR/engine/*\`
  - **Read First**: \`$FSD_PATH\` (§Business Rules), \`docs/specs/PRD.md\`, \`$SKILL_DIR/templates/04-dev-execution/checklists/BACKEND_CHECKLIST.md\`
  - **Must Reuse**: Domain types from Sprint 1 & \`M06-BE-01\`
  - **Depends**: \`M06-DB-01\`
  - **Contract Lock**: Exact integer/decimal formulas per FSD; zero float rounding; \`ORDER BY id ASC\` for multi-row locks.
  - **Action**: Implement deterministic business calculation formulas with boundary unit tests.
  - **Out of Scope**: No UI components or unrelated routes.
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-BE-02 && $TYPECHECK_CMD && $TEST_CMD\`
  - **Expected**: 100% calculation assertions pass, exit 0.
  - **Source trace**: \`PRD.md AC\`, \`FSD.md §Business-Logic\`
  - **Human Check**: Confirm test assertions match agreed domain formulas.
  - **Exports / Handoff**:
  - **Evidence**:

---
EOF

# Sprint 4: UI Design System & Components
if [ -f "$COMPONENTS_PATH" ]; then
cat <<EOF >> "$DEST"

## Sprint 4: UI Design System & Reusable Components (M06-UI — Atomic Batches ≤3)

- [ ] **M06-UI-01: Design Tokens & Typography Registration**
  - **Files**: \`$FE_DIR/globals.css\`
  - **Read First**: \`$DESIGN_PATH\`, \`docs/design/shared/css/styles.css\`
  - **Must Reuse**: Exact tokens, semantic triad, z-index (\`z-50\`/\`z-55\`/\`z-60\`), and fonts from \`$DESIGN_PATH\`
  - **Depends**: \`M06-SETUP-02\`
  - **Contract Lock**: Zero default Tailwind blue (\`#3B82F6\`); 16px mobile inputs; \`tabular-nums\`; \`prefers-reduced-motion\`.
  - **Action**: Register all CSS variables and theme tokens verbatim from \`$DESIGN_PATH\`.
  - **Out of Scope**: No UI components or screen pages yet.
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-UI-01 && $TYPECHECK_CMD && $BUILD_CMD\`
  - **Expected**: \`verify-task\` and build exit 0.
  - **Source trace**: \`DESIGN.md\`
  - **Human Check**: Compare registered CSS variables against \`$DESIGN_PATH\`.
  - **Exports / Handoff**:
  - **Evidence**:

- [ ] **M06-UI-02: Core Atomic Primitives (\`Button\`, \`Input\`, \`FormField\`, \`Badge\`)**
  - **Files**: \`$UI_DIR/*\`
  - **Read First**: \`$DESIGN_PATH\`, \`$COMPONENTS_PATH\`, \`docs/design/components/index.html\`, \`Exports / Handoff\` of \`M06-UI-01\`
  - **Must Reuse**: Tokens from \`M06-UI-01\` verbatim
  - **Depends**: \`M06-UI-01\`
  - **Contract Lock**: Pending \`disabled={isSubmitting}\` on submit buttons, \`focus-visible:ring-2\`, ≥44px touch targets, 16px inputs.
  - **Action**: Implement atomic primitives matching \`docs/design/components/index.html\` verbatim.
  - **Out of Scope**: No modals, tables, or screen pages.
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-UI-02 && $TYPECHECK_CMD && $BUILD_CMD\`
  - **Expected**: \`verify-task\` (\`uiux_audit.py\`) and build exit 0.
  - **Source trace**: \`COMPONENT_REQUIREMENTS.md §3.1\`
  - **Human Check**: Confirm focus rings, 16px inputs, and visual parity with \`docs/design/components/index.html\`.
  - **Exports / Handoff**:
  - **Evidence**:

- [ ] **M06-UI-03: Composite Components (\`Modal\`, \`ConfirmDialog\`, \`Toast\`, \`DataTable\`)**
  - **Files**: \`$UI_DIR/*\`
  - **Read First**: \`$DESIGN_PATH\`, \`$COMPONENTS_PATH\`, \`docs/design/components/index.html\`, \`Exports / Handoff\` of \`M06-UI-02\`
  - **Must Reuse**: Primitives exported by \`M06-UI-02\` verbatim (zero ad-hoc control overrides)
  - **Depends**: \`M06-UI-02\`
  - **Contract Lock**: Modal \`z-50\` & \`max-height: 90dvh\` + Escape close; Error Toast \`z-60\` persists; DataTable reflows to cards <640px.
  - **Action**: Implement composite components composing \`M06-UI-02\` primitives verbatim.
  - **Out of Scope**: No screen pages or API calls.
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-UI-03 && $TYPECHECK_CMD && $BUILD_CMD\`
  - **Expected**: \`verify-task\` (\`uiux_audit.py\`) and build exit 0.
  - **Source trace**: \`COMPONENT_REQUIREMENTS.md §3.2\`
  - **Human Check**: Verify Escape closes modal, table reflows at 375px, and error toast stays until dismissed.
  - **Exports / Handoff**:
  - **Evidence**:

---
EOF
fi

# Sprint 5: Frontend Screens from SITEMAP.md (1-to-1 Parity + Live BE Wire-Up)
cat <<EOF >> "$DEST"

## Sprint 5: Frontend Screens (M06-FE — 1-to-1 SITEMAP Parity + Live BE Wire-Up)

EOF

FE_INDEX=1
if [ -f "$SITEMAP_PATH" ]; then
    SCR_LINES=$(grep -iE "SCR-([A-Z]+-)?[0-9]+" "$SITEMAP_PATH" | grep -v "mermaid" | grep -v "Total Screens" | sort -u || true)
    if [ -n "$SCR_LINES" ]; then
        while IFS= read -r line; do
            [ -z "$line" ] && continue
            PAD_ID=$(printf "%02d" "$FE_INDEX")
            CLEAN_LINE=$(echo "$line" | tr -d '\r' | sed 's/^[ \t]*//' | sed 's/|/ /g')
            SCR_ID=$(echo "$line" | grep -oE "SCR-([A-Z]+-)?[0-9]+" | head -n 1 || echo "SCR-$PAD_ID")
            ROUTE=$(echo "$line" | grep -oE "/[a-zA-Z0-9_\-/:*]+" | head -n 1 || echo "")
            [ -z "$ROUTE" ] && ROUTE="/"
            cat <<EOF >> "$DEST"
- [ ] **M06-FE-$PAD_ID: Screen View [$SCR_ID] $CLEAN_LINE**
  - **Files**: \`$FE_DIR/*\`
  - **Read First**: \`$DESIGN_PATH\`, \`docs/design/screens/<role>/$SCR_ID.html\`, \`docs/specs/STATE_COPY.md\`, \`Exports / Handoff\` of Sprint 3 & Sprint 4, \`$SKILL_DIR/templates/04-dev-execution/checklists/FRONTEND_CHECKLIST.md\`
  - **Must Reuse**: Components in \`$UI_DIR/*\` verbatim (zero ad-hoc inline buttons/inputs/modals)
  - **Depends**: \`M06-BE-01\`$([ -f "$COMPONENTS_PATH" ] && echo ', `M06-UI-03`')
  - **Prototype**: \`docs/design/screens/<role>/$SCR_ID.html\`
  - **Route**: \`$ROUTE\`
  - **API / Data Binding**: Wire directly to corresponding Sprint 2/3 backend endpoint(s) from \`$FSD_PATH\` — zero hardcoded mock arrays or dummy UUIDs.
  - **Contract Lock**: Exact layout/hierarchy from \`$SCR_ID.html\`; 5-state matrix (idle/loading/empty/error/success); record \`/* $SCR_ID */\` port traceability in code comment/test/screen-map (zero leaked \`SCR-\`/\`REQ-\` in rendered UI copy).
  - **Action**: Port frozen prototype for \`$SCR_ID\` and wire live data loading, form submission, and real server error toasts.
  - **Out of Scope**: Do NOT implement other \`SCR-xx\` screens or modify unrelated backend endpoints.
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-FE-$PAD_ID && $TYPECHECK_CMD && curl -fsSL -o /dev/null -w "%{http_code}\n" $BASE_URL$ROUTE | grep -E "^(200|307)$"\`
  - **Expected**: \`verify-task\` (\`uiux_audit.py\`) exit 0; HTTP \`200\`/\`307\`; live API round-trip works.
  - **Source trace**: \`$SCR_ID\`, \`SITEMAP.md\`, \`DESIGN_SPEC.md\`
  - **Human Check**: Open \`docs/design/screens/<role>/$SCR_ID.html\` and \`$BASE_URL$ROUTE\` side by side at 1440px & 375px and test live data/error flows.
  - **Exports / Handoff**:
  - **Evidence**:

EOF
            FE_INDEX=$((FE_INDEX + 1))
        done <<< "$SCR_LINES"
    fi
fi

if [ $FE_INDEX -eq 1 ]; then
    cat <<EOF >> "$DEST"
- [ ] **M06-FE-01: Primary Screen View & Shell Navigation**
  - **Files**: \`$FE_DIR/*\`
  - **Read First**: \`$DESIGN_PATH\`, \`docs/design/screens/\`, \`docs/specs/STATE_COPY.md\`, \`$SKILL_DIR/templates/04-dev-execution/checklists/FRONTEND_CHECKLIST.md\`
  - **Must Reuse**: Components in \`$UI_DIR/*\` verbatim
  - **Depends**: \`M06-BE-01\`
  - **API / Data Binding**: Wire directly to Sprint 2/3 backend endpoints — zero mock-only arrays.
  - **Contract Lock**: 5-state matrix; zero leaked \`SCR-\`/\`REQ-\` UI copy; zero horizontal overflow at 375px.
  - **Action**: Port frozen prototype screens and wire live backend actions/queries.
  - **Out of Scope**: No unrelated backend schema changes.
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-FE-01 && $TYPECHECK_CMD && $BUILD_CMD\`
  - **Expected**: \`verify-task\` (\`uiux_audit.py\`) and build exit 0.
  - **Source trace**: \`SITEMAP.md\`, \`DESIGN_SPEC.md\`
  - **Human Check**: Compare running app at \`$BASE_URL\` side by side against prototype at 1440px & 375px.
  - **Exports / Handoff**:
  - **Evidence**:

EOF
fi

cat <<EOF >> "$DEST"
---

## Sprint 6: External Integrations & Webhooks (M06-INT — mark \`M06-INT: N/A — <reason>\` if none)

- [ ] **M06-INT-01: Third-Party Webhooks & Gateway Integration**
  - **Files**: \`$BE_DIR/webhooks/*\`
  - **Read First**: \`$FSD_PATH\` (§Integrations), \`$SKILL_DIR/templates/04-dev-execution/checklists/INTEGRATION_CHECKLIST.md\`, official gateway SDK docs
  - **Must Reuse**: Real ledger/order tables from Sprint 1 & idempotency guard
  - **Depends**: \`M06-BE-01\`
  - **Contract Lock**: Constant-time HMAC/signature verification (\`401\`/\`403\` invalid); duplicate event ignored idempotently.
  - **Action**: Implement gateway adapter and idempotent webhook receiver with signature & replay protection.
  - **Out of Scope**: No unrelated UI screens.
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-INT-01 && $TEST_CMD\` + \`curl\` proving invalid signature rejected and duplicate event is no-op.
  - **Expected**: \`verify-task\` & tests exit 0; zero duplicate ledger entries.
  - **Source trace**: \`FSD.md §Integrations\`
  - **Human Check**: Confirm raw logs prove invalid signature rejection and identical DB balance on replay.
  - **Exports / Handoff**:
  - **Evidence**:

---

## Sprint 7: Testing & Hard Release Gate (M06-TEST & M06-GATE)

- [ ] **M06-TEST-01: Integration & E2E Critical User Journeys**
  - **Files**: \`tests/*\`
  - **Read First**: \`docs/specs/PRD.md\` (Acceptance Criteria), \`docs/specs/wireflows/\`
  - **Must Reuse**: Seeded accounts from Sprint 1 & real running app/DB
  - **Depends**: \`M06-FE-01\`, \`M06-INT-01\`
  - **Contract Lock**: Covers happy + sad paths for every P0 flow; condition-based waits only (no blind sleep).
  - **Action**: Write and execute SIT + E2E tests covering core P0 journeys.
  - **Out of Scope**: Do NOT alter production code unless fixing a verified bug.
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-TEST-01 && $TEST_CMD\`
  - **Expected**: 100% assertions pass, exit 0.
  - **Source trace**: \`PRD.md §Acceptance-Criteria\`
  - **Human Check**: Confirm full test output has zero skipped P0 journeys.
  - **Exports / Handoff**:
  - **Evidence**:

- [ ] **M06-GATE-01: Production Build, Evidence Manifest, Review Log & Gate Validation**
  - **Files**: \`RUNBOOK_LOCAL.md\`, \`VERIFY_LOCAL.md\`, \`AI_REVIEW_LOG.md\`, \`DEVELOPMENT_PROGRESS_TRACKER.md\`, \`artifacts/final-evidence.md\`
  - **Read First**: \`./VERIFY_LOCAL.md\`, \`./RUNBOOK_LOCAL.md\`, \`$SKILL_DIR/templates/04-dev-execution/AI_CODE_REVIEW_CHECKLIST_TEMPLATE.md\`
  - **Must Reuse**: All raw outputs captured across Sprints 0–7
  - **Depends**: \`M06-TEST-01\`
  - **Contract Lock**: Zero agent git commits/pushes; \`VERIFY_LOCAL.md\` includes human-only checks for runtime contrast (DevTools/computed) and interactive components (dropdown/popover/modal); \`validate-gate.sh M06\` exits \`0\` (or \`5\`).
  - **Action**: Complete \`VERIFY_LOCAL.md\`, \`AI_REVIEW_LOG.md\`, and \`DEVELOPMENT_PROGRESS_TRACKER.md\`, run build + \`check_evidence.py\` + \`validate-gate.sh M06\`, then hand off to human for git commit/merge/tag.
  - **Out of Scope**: Zero git mutations by agent.
  - **Verify**: \`"$SKILL_DIR/scripts/verify/verify-task.sh" M06-GATE-01 && $TYPECHECK_CMD && $BUILD_CMD && "$SKILL_DIR/scripts/gates/validate-gate.sh" M06\`
  - **Expected**: Build, \`check_evidence.py\`, and \`validate-gate.sh M06\` exit 0 (or 5).
  - **Source trace**: \`M06 STEP 7–8\`
  - **Human Check**: Review \`git diff\`, \`AI_REVIEW_LOG.md\`, and commit/merge to \`staging\` from your terminal.
  - **Exports / Handoff**:
  - **Evidence**:

EOF

echo "✅ $DEST generated successfully (stack: $STACK, DB -> Auth -> BE -> UI -> FE+WireUp order)!"
