# generate-todo.ps1 -- Stack-aware TODO.md generator from frozen specs (M06 STEP 5).
# Usage: powershell -File scripts/scaffold/generate-todo.ps1 [dest_path]

param(
    [string]$Dest = "TODO.md"
)

$ErrorActionPreference = "Stop"

$SkillDir = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$FsdPath = "docs/specs/FSD.md"
$SitemapPath = "docs/specs/SITEMAP.md"
$ComponentsPath = "docs/specs/COMPONENT_REQUIREMENTS.md"
$DesignPath = "DESIGN.md"
$DateStr = (Get-Date).ToString("yyyy-MM-dd")

if (-not (Test-Path $SitemapPath)) { if (Test-Path "SITEMAP.md") { $SitemapPath = "SITEMAP.md" } }
if (-not (Test-Path $FsdPath)) {
    if (Test-Path "FSD.md") { $FsdPath = "FSD.md" }
    elseif (Test-Path "PROJECT_LITE.md") { $FsdPath = "PROJECT_LITE.md" }
}
if (-not (Test-Path $ComponentsPath)) { if (Test-Path "COMPONENT_REQUIREMENTS.md") { $ComponentsPath = "COMPONENT_REQUIREMENTS.md" } }
if (-not (Test-Path $DesignPath)) { if (Test-Path "docs/design/DESIGN.md") { $DesignPath = "docs/design/DESIGN.md" } }

# Detect locked stack from FSD/PROJECT_LITE or project manifest
$Stack = "nextjs"
$SpecText = if (Test-Path $FsdPath) { Get-Content $FsdPath -Raw } else { "" }
$PkgText = if (Test-Path "package.json") { Get-Content "package.json" -Raw } else { "" }

$ReqText = if (Test-Path "requirements.txt") { Get-Content "requirements.txt" -Raw } else { "" }
$PyprojText = if (Test-Path "pyproject.toml") { Get-Content "pyproject.toml" -Raw } else { "" }

if ((Test-Path "composer.json") -or ($SpecText -match "(?i)Stack Decision LOCKED:.*laravel")) {
    $Stack = "laravel"
} elseif ((Test-Path "manage.py") -or ($SpecText -match "(?i)Stack Decision LOCKED:.*django")) {
    $Stack = "django"
} elseif (($ReqText -match "(?im)^fastapi") -or ($PyprojText -match "(?i)fastapi") -or ($SpecText -match "(?i)Stack Decision LOCKED:.*fastapi")) {
    $Stack = "fastapi"
} elseif ((Test-Path "go.mod") -or ($SpecText -match "(?i)Stack Decision LOCKED:.*\bgo\b")) {
    $Stack = "go"
} elseif ((Test-Path "Gemfile") -or ($SpecText -match "(?i)Stack Decision LOCKED:.*rails")) {
    $Stack = "rails"
} elseif (($PkgText -match '"@sveltejs/kit"') -or ($SpecText -match "(?i)Stack Decision LOCKED:.*sveltekit")) {
    $Stack = "sveltekit"
} elseif (($PkgText -match '"nuxt"') -or ($SpecText -match "(?i)Stack Decision LOCKED:.*nuxt")) {
    $Stack = "nuxt"
} elseif (($PkgText -match '"expo"') -or ($SpecText -match "(?i)Stack Decision LOCKED:.*expo")) {
    $Stack = "expo"
}

switch ($Stack) {
    "laravel" {
        $DbDir = "database/migrations"; $SeedFile = "database/seeders/DatabaseSeeder.php"
        $BeDir = "app/Http/Controllers"; $UiDir = "resources/views/components"; $FeDir = "resources/views"
        $DevCmd = "php artisan serve"; $BaseUrl = "http://localhost:8000"
        $TypecheckCmd = "./vendor/bin/phpstan analyse"; $TestCmd = "php artisan test"; $BuildCmd = "npm run build"
    }
    "django" {
        $DbDir = "apps/core/migrations"; $SeedFile = "apps/core/management/commands/seed.py"
        $BeDir = "apps/api"; $UiDir = "templates/components"; $FeDir = "templates"
        $DevCmd = "python manage.py runserver"; $BaseUrl = "http://localhost:8000"
        $TypecheckCmd = "mypy ."; $TestCmd = "pytest"; $BuildCmd = "python manage.py check --deploy"
    }
    "fastapi" {
        $DbDir = "alembic/versions"; $SeedFile = "app/db/seed.py"
        $BeDir = "app/api"; $UiDir = "templates/components"; $FeDir = "templates"
        $DevCmd = "uvicorn app.main:app --reload"; $BaseUrl = "http://localhost:8000"
        $TypecheckCmd = "mypy app"; $TestCmd = "pytest"; $BuildCmd = "ruff check ."
    }
    "go" {
        $DbDir = "db/migrations"; $SeedFile = "cmd/seed/main.go"
        $BeDir = "internal/handlers"; $UiDir = "web/components"; $FeDir = "web/pages"
        $DevCmd = "go run ./cmd/api"; $BaseUrl = "http://localhost:8080"
        $TypecheckCmd = "go vet ./..."; $TestCmd = "go test ./..."; $BuildCmd = "go build ./..."
    }
    "rails" {
        $DbDir = "db/migrate"; $SeedFile = "db/seeds.rb"
        $BeDir = "app/controllers"; $UiDir = "app/views/components"; $FeDir = "app/views"
        $DevCmd = "bin/rails server"; $BaseUrl = "http://localhost:3000"
        $TypecheckCmd = "bundle exec rubocop"; $TestCmd = "bundle exec rspec"; $BuildCmd = "bin/rails assets:precompile"
    }
    "sveltekit" {
        $DbDir = "drizzle/migrations"; $SeedFile = "src/lib/server/db/seed.ts"
        $BeDir = "src/routes/api"; $UiDir = "src/lib/components/ui"; $FeDir = "src/routes"
        $DevCmd = "pnpm dev"; $BaseUrl = "http://localhost:5173"
        $TypecheckCmd = "pnpm check"; $TestCmd = "pnpm test"; $BuildCmd = "pnpm build"
    }
    "nuxt" {
        $DbDir = "server/database/migrations"; $SeedFile = "server/database/seed.ts"
        $BeDir = "server/api"; $UiDir = "components/ui"; $FeDir = "pages"
        $DevCmd = "pnpm dev"; $BaseUrl = "http://localhost:3000"
        $TypecheckCmd = "pnpm nuxi typecheck"; $TestCmd = "pnpm test"; $BuildCmd = "pnpm build"
    }
    "expo" {
        $DbDir = "db/migrations"; $SeedFile = "db/seed.ts"
        $BeDir = "src/api"; $UiDir = "components/ui"; $FeDir = "app"
        $DevCmd = "npx expo start"; $BaseUrl = "http://localhost:8081"
        $TypecheckCmd = "npx tsc --noEmit"; $TestCmd = "npm test"; $BuildCmd = "npx expo-doctor@latest"
    }
    default {
        $DbDir = "prisma/migrations"; $SeedFile = "prisma/seed.ts"
        $BeDir = "src/app/api"; $UiDir = "src/components/ui"; $FeDir = "src/app"
        $DevCmd = "pnpm dev"; $BaseUrl = "http://localhost:3000"
        $TypecheckCmd = "pnpm tsc --noEmit"; $TestCmd = "pnpm test"; $BuildCmd = "pnpm build"
    }
}

Write-Host "=== Generating $Dest (detected stack: $Stack) ===" -ForegroundColor Cyan

$sb = [System.Text.StringBuilder]::new()
function Add-Line([string]$s = "") { [void]$sb.AppendLine($s) }

Add-Line "# TODO.md -- Engineering Execution Plan & Automated Quality Gates"
Add-Line ""
Add-Line "> **Generated on**: $DateStr · **Detected stack**: ``$Stack``"
Add-Line "> **Role**: Sequential atomic task list (M06 STEP 5). Read ``Read First`` + ``Exports / Handoff`` from ``Depends:``, print a 5-line Pre-Code Fact Check, implement ONE task within ``Files:``, run ``verify-task`` + functional ``Verify``, fill ``Exports / Handoff``, and STOP."
Add-Line "> **Approval Protocol**: When the human replies 'approve', 'approved', 'acc', or 'ok lanjut', mark ``- [x]``, paste raw output under ``Evidence:``, and append ``Approved: YYYY-MM-DD by <name>``."
Add-Line "> **Fresh Session Hygiene**: Start a new chat/thread at each Sprint boundary (or every 3-5 tasks) to prevent context drift."
Add-Line ""
Add-Line "## 0. Locked Stack Command Map"
Add-Line ""
Add-Line "| Slot | Locked Value |"
Add-Line "| :--- | :--- |"
Add-Line "| **Skill Repo Path** | ``$SkillDir`` |"
Add-Line "| **Stack** | ``$Stack`` |"
Add-Line "| **DB / Migrations** | ``$DbDir`` (``$SeedFile``) |"
Add-Line "| **Backend / API** | ``$BeDir`` |"
Add-Line "| **UI Components** | ``$UiDir`` |"
Add-Line "| **Screens / Pages** | ``$FeDir`` |"
Add-Line "| **Dev Server & URL** | ``$DevCmd`` · ``$BaseUrl`` |"
Add-Line "| **Typecheck / Static** | ``$TypecheckCmd`` |"
Add-Line "| **Test / Build** | ``$TestCmd`` · ``$BuildCmd`` |"
Add-Line ""
Add-Line "### 0.1 Live Execution Pointer (Updated by Agent After Every Turn)"
Add-Line ""
Add-Line "- **Active Sprint**: ``Sprint 0: Environment Audit & Specs Pre-Read``"
Add-Line "- **Next Task**: ``M06-SETUP-01``"
Add-Line "- **Completed**: ``0 / pending``"
Add-Line "- **Active Blocker**: ``None``"
Add-Line "- **Last Human Commit**: ``initial``"
Add-Line ""
Add-Line "### 0.2 Human Execution Cheat Sheet"
Add-Line ""
Add-Line "- **Pre-Approval Audit (STEP 5)**: ``& '$SkillDir\scripts\verify\verify-task.ps1' -AuditTodo``"
Add-Line "- **Start 1 Task**: ""Kerjakan ``<TASK_ID>`` di TODO.md. Baca Read First + Exports dari Depends, tampilkan Pre-Code Fact Check 5 baris dulu, implementasi hanya dalam batas Files:, lalu jalankan verify-task + Verify, isi Exports / Handoff, dan STOP."""
Add-Line "- **Fresh Chat (tiap ganti Sprint / 3-5 task)**: ""Baca ./AGENTS.md, ./DESIGN.md, dan §0 + §0.1 di ./TODO.md, lalu kerjakan Next Task sesuai protokol."""
Add-Line "- **Approve**: ""acc, centang [x] dengan Approved hari ini atas nama <Namamu>, update §0.1, lalu lanjut task berikutnya."""
Add-Line "- **Reject** *(3x gagal = STOP & audit akar masalah)*: ""belum cocok: <detail>. Perbaiki di task yang sama, re-run verify-task + Verify, dan STOP."""
Add-Line ""
Add-Line "---"
Add-Line ""
Add-Line "## Sprint 0: Environment Audit & Specs Pre-Read (MANDATORY FIRST)"
Add-Line ""
Add-Line "- [ ] **M06-SETUP-01: Local Environment, DB Connectivity & Version Lock Audit**"
Add-Line "  - **Files**: ``.env.local``, ``RUNBOOK_LOCAL.md``"
Add-Line "  - **Read First**: ``$FsdPath`` (Stack Lock), ``./AGENTS.md``, ``./.env.example``"
Add-Line "  - **Must Reuse**: Existing scaffold from M06 STEP 1 and ``./.env.example``"
Add-Line "  - **Depends**: None (M06 STEP 1-3 already completed)"
Add-Line "  - **Contract Lock**: Lockfile major.minor matches FSD; ``./AGENTS.md`` upgraded (>=500B); ``_scaffold/`` deleted; ``.env.local`` complete."
Add-Line "  - **Action**: Populate ``.env.local``, verify live DB connectivity, confirm ``_scaffold/`` is removed, and document exact run commands in ``RUNBOOK_LOCAL.md``."
Add-Line "  - **Out of Scope**: Do NOT re-run framework scaffolding; no schema, API, or UI code."
Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-SETUP-01`` + ``& '$SkillDir\scripts\verify\verify-framework-version.ps1'``"
Add-Line "  - **Expected**: ``verify-task`` and version gate exit 0; ``$DevCmd`` boots clean on ``$BaseUrl``."
Add-Line "  - **Source trace**: ``N/A -- M06 STEP 1-3 audit``"
Add-Line "  - **Human Check**: Run ``$DevCmd`` in your terminal, open ``$BaseUrl``, and confirm zero startup errors."
Add-Line "  - **Exports / Handoff**:"
Add-Line "  - **Evidence**:"
Add-Line ""
Add-Line "- [ ] **M06-SETUP-02: Brand Assets & Static Identity Wiring**"
Add-Line "  - **Files**: ``public/*``, ``assets/*``"
Add-Line "  - **Read First**: ``$DesignPath``, ``docs/design/brand/``, ``docs/specs/LOGO_DESIGN_BRIEF.md``"
Add-Line "  - **Must Reuse**: Approved vector SVGs in ``docs/design/brand/`` and staged media in ``assets/media/``"
Add-Line "  - **Depends**: ``M06-SETUP-01``"
Add-Line "  - **Contract Lock**: Zero ``<text>``/raster ``<image>`` in SVGs (``svg_audit.py`` 0 FAIL); webfonts match ``$DesignPath``."
Add-Line "  - **Action**: Copy approved brand SVGs, favicon, and media into static assets and wire font imports."
Add-Line "  - **Out of Scope**: No UI components, business pages, or DB files."
Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-SETUP-02`` + ``python '$SkillDir\scripts\design\svg_audit.py' docs/design/brand/logo.svg`` + ``$BuildCmd``"
Add-Line "  - **Expected**: ``svg_audit.py`` 0 FAIL and build exits 0."
Add-Line "  - **Source trace**: ``M04 Brand Assets``, ``DESIGN.md``"
Add-Line "  - **Human Check**: Confirm favicon and brand logo render crisply in browser."
Add-Line "  - **Exports / Handoff**:"
Add-Line "  - **Evidence**:"
Add-Line ""
Add-Line "- [ ] **M06-SETUP-03: Specs Pre-Read Sign-Off (ALL SCALES)**"
Add-Line "  - **Files**: ``docs/pm/PROJECT_STATE.md``"
Add-Line "  - **Read First**: ``./AGENTS.md``, ``./CONTEXT.md``, ``$DesignPath``, ``$FsdPath``, ``$SitemapPath``, ``docs/specs/DESIGN_SPEC.md``"
Add-Line "  - **Must Reuse**: Locked IDs (``F-xx``, ``REQ-xx``, ``SCR-xx``, ``CMP-xx``) verbatim"
Add-Line "  - **Depends**: ``M06-SETUP-01``"
Add-Line "  - **Contract Lock**: Status transitions, RBAC roles, idempotency rules, and ``SCR-xx`` count match frozen specs 100%."
Add-Line "  - **Action**: Read all required specs in full and summarize domain status transitions, RBAC matrix, and screen inventory before Sprint 1."
Add-Line "  - **Out of Scope**: Zero code edits."
Add-Line "  - **Verify**: ``(Test-Path AGENTS.md) -and (Test-Path $DesignPath) -and (Test-Path $SitemapPath) -and (Test-Path $FsdPath)``"
Add-Line "  - **Expected**: All required specs present and summarized accurately."
Add-Line "  - **Source trace**: ``M04/M05 Frozen Specs``"
Add-Line "  - **Human Check**: Confirm summarized roles, tables, and ``SCR-xx`` count match your approved specs."
Add-Line "  - **Exports / Handoff**:"
Add-Line "  - **Evidence**:"
Add-Line ""
Add-Line "---"
Add-Line ""
Add-Line "## Sprint 1: Database Foundation & Migrations (M06-DB -- ALWAYS BEFORE AUTH & BE)"
Add-Line ""

$tables = @()
if (Test-Path $FsdPath) {
    $matchesSql = Select-String -Path $FsdPath -Pattern "CREATE TABLE\s+([A-Za-z0-9_]+)"
    foreach ($m in $matchesSql) {
        if ($m.Matches[0].Groups[1].Value) { $tables += $m.Matches[0].Groups[1].Value }
    }
    if ($tables.Count -eq 0) {
        $matchesPrisma = Select-String -Path $FsdPath -Pattern "^model\s+([A-Za-z0-9_]+)"
        foreach ($m in $matchesPrisma) {
            if ($m.Matches[0].Groups[1].Value) { $tables += $m.Matches[0].Groups[1].Value }
        }
    }
}
if ($tables.Count -eq 0 -and (Test-Path "prisma/schema.prisma")) {
    $matchesPrisma = Select-String -Path "prisma/schema.prisma" -Pattern "^model\s+([A-Za-z0-9_]+)"
    foreach ($m in $matchesPrisma) {
        if ($m.Matches[0].Groups[1].Value) { $tables += $m.Matches[0].Groups[1].Value }
    }
}

$tables = $tables | Select-Object -Unique
$dbIndex = 1
if ($tables.Count -gt 0) {
    foreach ($tbl in $tables) {
        $padId = "{0:D2}" -f $dbIndex
        Add-Line "- [ ] **M06-DB-${padId}: Schema Migration for Table/Model ``$tbl``**"
        Add-Line "  - **Files**: ``$DbDir/*$tbl*``, ``artifacts/final-evidence.md``"
        Add-Line "  - **Read First**: ``$FsdPath`` (DDL/RLS for ``$tbl``), existing ``$DbDir``"
        Add-Line "  - **Must Reuse**: DB connection and migration runner verified in ``M06-SETUP-01``"
        Add-Line "  - **Depends**: ``M06-SETUP-03``"
        Add-Line "  - **Contract Lock**: Exact ``$tbl`` columns/types per FSD; money as ``BIGINT``/``NUMERIC(15,2)`` (never ``FLOAT``); explicit FK indexes & CHECK constraints."
        Add-Line "  - **Action**: Author reversible up/down migration for ``$tbl`` with columns, FKs, and indexes."
        Add-Line "  - **Out of Scope**: Do NOT bundle unrelated tables, auth handlers, or UI code."
        Add-Line "  - **Verify**: Run 3 real-DB probes (migrate up->down->up, ``COUNT(*)``, ``EXPLAIN``) into ``artifacts/final-evidence.md`` + ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-DB-${padId}``"
        Add-Line "  - **Expected**: ``verify-task`` exit 0; reversible migration and index scan proven against real DB."
        Add-Line "  - **Source trace**: ``FSD.md DDL ($tbl)``"
        Add-Line "  - **Human Check**: Confirm real DB target ran ``migrate down``/up and ``EXPLAIN`` cleanly in ``artifacts/final-evidence.md``."
        Add-Line "  - **Exports / Handoff**:"
        Add-Line "  - **Evidence**:"
        Add-Line ""
        $dbIndex++
    }
} else {
    Add-Line "- [ ] **M06-DB-01: Core Identity & Domain Schema Migration**"
    Add-Line "  - **Files**: ``$DbDir/*``, ``artifacts/final-evidence.md``"
    Add-Line "  - **Read First**: ``$FsdPath`` (DDL/RLS), existing ``$DbDir``"
    Add-Line "  - **Must Reuse**: DB connection verified in ``M06-SETUP-01``"
    Add-Line "  - **Depends**: ``M06-SETUP-03``"
    Add-Line "  - **Contract Lock**: Reversible up/down migration; money as ``BIGINT``/``NUMERIC(15,2)``; explicit FK indexes."
    Add-Line "  - **Action**: Implement core relational tables with foreign keys, indexes, and constraints per FSD (split into M06-DB-02..N if >3 tables)."
    Add-Line "  - **Out of Scope**: No auth/API handlers or UI code."
    Add-Line "  - **Verify**: Run 3 real-DB probes (migrate up->down->up, ``COUNT(*)``, ``EXPLAIN``) into ``artifacts/final-evidence.md`` + ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-DB-01``"
    Add-Line "  - **Expected**: ``verify-task`` exit 0; reversible migration and index scan proven against real DB."
    Add-Line "  - **Source trace**: ``FSD.md DDL``"
    Add-Line "  - **Human Check**: Confirm real DB target ran ``migrate down``/up and ``EXPLAIN`` cleanly in ``artifacts/final-evidence.md``."
    Add-Line "  - **Exports / Handoff**:"
    Add-Line "  - **Evidence**:"
    Add-Line ""
    $dbIndex = 2
}

$seedPadId = "{0:D2}" -f $dbIndex
$prevDbPad = "{0:D2}" -f ($dbIndex - 1)
Add-Line "- [ ] **M06-DB-${seedPadId}: Idempotent Database Seeding Script**"
Add-Line "  - **Files**: ``$SeedFile``, ``artifacts/final-evidence.md``"
Add-Line "  - **Read First**: ``$FsdPath`` (Seed), ``Exports / Handoff`` of ``M06-DB-01..${prevDbPad}``"
Add-Line "  - **Must Reuse**: Exact table/column names exported in Sprint 1 migrations"
Add-Line "  - **Depends**: ``M06-DB-01``"
Add-Line "  - **Contract Lock**: Deterministic static UUIDs + UPSERT / ``ON CONFLICT DO NOTHING``; realistic domain data only."
Add-Line "  - **Action**: Implement idempotent seed script populating domain records and hashed role test accounts."
Add-Line "  - **Out of Scope**: No schema changes or API routes."
Add-Line "  - **Verify**: Run seed script twice recording identical ``COUNT(*)`` in ``artifacts/final-evidence.md`` + ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-DB-${seedPadId}``"
Add-Line "  - **Expected**: Both runs exit 0 with identical row counts and zero duplicate errors."
Add-Line "  - **Source trace**: ``FSD.md Seed``"
Add-Line "  - **Human Check**: Confirm identical ``COUNT(*)`` across 2 consecutive runs and realistic records."
Add-Line "  - **Exports / Handoff**:"
Add-Line "  - **Evidence**:"
Add-Line ""
Add-Line "---"
Add-Line ""

# Sprint 2: Auth (AFTER DB!)
$hasAuth = $false
if (Test-Path $SitemapPath) {
    $sitemapContent = Get-Content $SitemapPath -Raw
    if ($sitemapContent -match "/login|/auth|authentication|SCR-02") { $hasAuth = $true }
}
if (-not $hasAuth -and (Test-Path $FsdPath)) {
    if ($SpecText -match "supabase\.auth|nextauth|session|jwt|cookie|login") { $hasAuth = $true }
}

if ($hasAuth) {
    Add-Line "## Sprint 2: Authentication & Authorization / RBAC (M06-AUTH)"
    Add-Line ""
    Add-Line "- [ ] **M06-AUTH-01: Authentication Flow & Session Management**"
    Add-Line "  - **Files**: ``$BeDir/auth/*``"
    Add-Line "  - **Read First**: ``$FsdPath`` (Auth), ``Exports / Handoff`` of ``M06-DB-01`` & ``M06-DB-${seedPadId}``, ``$SkillDir\templates\04-dev-execution\checklists\BACKEND_CHECKLIST.md``"
    Add-Line "  - **Must Reuse**: Real ``users`` table from Sprint 1 migrations"
    Add-Line "  - **Depends**: ``M06-DB-01``, ``M06-DB-${seedPadId}``"
    Add-Line "  - **Contract Lock**: ``POST /api/auth/login`` (``200`` + ``HttpOnly`` cookie / ``401`` invalid), ``POST /api/auth/logout``, ``GET /api/auth/me``; hashed password compare only."
    Add-Line "  - **Action**: Implement login/logout/session verification handlers against the real ``users`` table."
    Add-Line "  - **Out of Scope**: No login UI page (Sprint 5) or domain CRUD endpoints (Sprint 3)."
    Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-AUTH-01`` + ``$TestCmd`` + ``curl -i`` proving ``401`` on bad password and ``200`` + ``HttpOnly`` cookie on seeded user."
    Add-Line "  - **Expected**: ``verify-task`` exit 0; invalid credentials return ``401``; ``HttpOnly`` session verified."
    Add-Line "  - **Source trace**: ``FSD.md Auth``"
    Add-Line "  - **Human Check**: Inspect raw ``curl`` headers confirming ``HttpOnly`` cookie and ``401`` rejection."
    Add-Line "  - **Exports / Handoff**:"
    Add-Line "  - **Evidence**:"
    Add-Line ""
    Add-Line "- [ ] **M06-AUTH-02: Role-Based Access Control (RBAC) & Route Protection**"
    Add-Line "  - **Files**: ``$BeDir/auth/*``, middleware / route guards"
    Add-Line "  - **Read First**: ``$SitemapPath`` (RBAC), ``$FsdPath`` (RBAC), ``Exports / Handoff`` of ``M06-AUTH-01``"
    Add-Line "  - **Must Reuse**: Session verifier exported by ``M06-AUTH-01``"
    Add-Line "  - **Depends**: ``M06-AUTH-01``"
    Add-Line "  - **Contract Lock**: Unauthenticated -> ``307``/``401``; wrong role -> ``403 Forbidden`` (server-enforced)."
    Add-Line "  - **Action**: Implement central RBAC guard & route middleware enforcing the exact role matrix in ``$SitemapPath``."
    Add-Line "  - **Out of Scope**: No UI pages or business CRUD logic."
    Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-AUTH-02`` + ``$TestCmd`` + ``curl -i`` proving ``307``/``401`` unauth and ``403`` for unauthorized role."
    Add-Line "  - **Expected**: Zero RBAC bypasses; exact HTTP codes returned."
    Add-Line "  - **Source trace**: ``SITEMAP.md RBAC``"
    Add-Line "  - **Human Check**: Confirm RBAC test output shows ``403`` for restricted role access."
    Add-Line "  - **Exports / Handoff**:"
    Add-Line "  - **Evidence**:"
    Add-Line ""
    Add-Line "---"
    Add-Line ""
}

# Sprint 3: Backend
$beDep = if ($hasAuth) { '``M06-DB-01``, ``M06-AUTH-02``' } else { '``M06-DB-01``' }
Add-Line "## Sprint 3: Backend Logic & Domain APIs (M06-BE -- 1 Task per Resource/Engine)"
Add-Line ""
Add-Line "- [ ] **M06-BE-01: Primary Resource API Validation & CRUD Handlers**"
Add-Line "  - **Files**: ``$BeDir/*``"
Add-Line "  - **Read First**: ``$FsdPath`` (API), actual schema in ``$DbDir``, ``Exports / Handoff`` of Sprint 1-2, ``$SkillDir\templates\04-dev-execution\checklists\BACKEND_CHECKLIST.md``"
Add-Line "  - **Must Reuse**: DB client (``M06-SETUP-01``) and RBAC guard (``M06-AUTH-02``)"
Add-Line "  - **Depends**: $beDep"
Add-Line "  - **Contract Lock**: Strict schema validation (``400``/``422`` structured errors), pagination ``limit <= 100``, parameterized queries only, zero dummy UUIDs."
Add-Line "  - **Action**: Implement CRUD handlers for the primary FSD resource (split remaining resources into separate ``M06-BE-02..N`` tasks -- never bundle all mutations)."
Add-Line "  - **Out of Scope**: Do NOT bundle unrelated resources or frontend pages."
Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-BE-01`` + ``$TypecheckCmd`` + ``$TestCmd`` + ``curl`` proving ``400``/``422`` on invalid payload and ``201`` persisted in real DB."
Add-Line "  - **Expected**: ``verify-task`` & typecheck exit 0; invalid input rejected; valid write persisted."
Add-Line "  - **Source trace**: ``FSD.md API``"
Add-Line "  - **Human Check**: Spot-check request/response JSON shapes against ``$FsdPath``."
Add-Line "  - **Exports / Handoff**:"
Add-Line "  - **Evidence**:"
Add-Line ""
Add-Line "- [ ] **M06-BE-02: Core Business Calculation Engine**"
Add-Line "  - **Files**: ``$BeDir/engine/*``"
Add-Line "  - **Read First**: ``$FsdPath`` (Business Rules), ``docs/specs/PRD.md``, ``$SkillDir\templates\04-dev-execution\checklists\BACKEND_CHECKLIST.md``"
Add-Line "  - **Must Reuse**: Domain types from Sprint 1 & ``M06-BE-01``"
Add-Line "  - **Depends**: ``M06-DB-01``"
Add-Line "  - **Contract Lock**: Exact integer/decimal formulas per FSD; zero float rounding; ``ORDER BY id ASC`` for multi-row locks."
Add-Line "  - **Action**: Implement deterministic business calculation formulas with boundary unit tests."
Add-Line "  - **Out of Scope**: No UI components or unrelated routes."
Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-BE-02`` + ``$TypecheckCmd`` + ``$TestCmd``"
Add-Line "  - **Expected**: 100% calculation assertions pass, exit 0."
Add-Line "  - **Source trace**: ``PRD.md AC``, ``FSD.md Business-Logic``"
Add-Line "  - **Human Check**: Confirm test assertions match agreed domain formulas."
Add-Line "  - **Exports / Handoff**:"
Add-Line "  - **Evidence**:"
Add-Line ""
Add-Line "---"
Add-Line ""

# Sprint 4: UI Primitives & Composites
$hasUi = Test-Path $ComponentsPath
if ($hasUi) {
    Add-Line "## Sprint 4: UI Design System & Reusable Components (M06-UI -- Atomic Batches <=3)"
    Add-Line ""
    Add-Line "- [ ] **M06-UI-01: Design Tokens & Typography Registration**"
    Add-Line "  - **Files**: ``$FeDir/globals.css``"
    Add-Line "  - **Read First**: ``$DesignPath``, ``docs/design/shared/css/styles.css``"
    Add-Line "  - **Must Reuse**: Exact tokens, semantic triad, z-index (``z-50``/``z-55``/``z-60``), and fonts from ``$DesignPath``"
    Add-Line "  - **Depends**: ``M06-SETUP-02``"
    Add-Line "  - **Contract Lock**: Zero default Tailwind blue (``#3B82F6``); 16px mobile inputs; ``tabular-nums``; ``prefers-reduced-motion``."
    Add-Line "  - **Action**: Register all CSS variables and theme tokens verbatim from ``$DesignPath``."
    Add-Line "  - **Out of Scope**: No UI components or screen pages yet."
    Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-UI-01`` + ``$TypecheckCmd`` + ``$BuildCmd``"
    Add-Line "  - **Expected**: ``verify-task`` and build exit 0."
    Add-Line "  - **Source trace**: ``DESIGN.md``"
    Add-Line "  - **Human Check**: Compare registered CSS variables against ``$DesignPath``."
    Add-Line "  - **Exports / Handoff**:"
    Add-Line "  - **Evidence**:"
    Add-Line ""
    Add-Line "- [ ] **M06-UI-02: Core Atomic Primitives (``Button``, ``Input``, ``FormField``, ``Badge``)**"
    Add-Line "  - **Files**: ``$UiDir/*``"
    Add-Line "  - **Read First**: ``$DesignPath``, ``$ComponentsPath``, ``docs/design/components/index.html``, ``Exports / Handoff`` of ``M06-UI-01``"
    Add-Line "  - **Must Reuse**: Tokens from ``M06-UI-01`` verbatim"
    Add-Line "  - **Depends**: ``M06-UI-01``"
    Add-Line "  - **Contract Lock**: Pending ``disabled={isSubmitting}`` on submit buttons, ``focus-visible:ring-2``, >=44px touch targets, 16px inputs."
    Add-Line "  - **Action**: Implement atomic primitives matching ``docs/design/components/index.html`` verbatim."
    Add-Line "  - **Out of Scope**: No modals, tables, or screen pages."
    Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-UI-02`` + ``$TypecheckCmd`` + ``$BuildCmd``"
    Add-Line "  - **Expected**: ``verify-task`` (``uiux_audit.py``) and build exit 0."
    Add-Line "  - **Source trace**: ``COMPONENT_REQUIREMENTS.md 3.1``"
    Add-Line "  - **Human Check**: Confirm focus rings, 16px inputs, and visual parity with ``docs/design/components/index.html``."
    Add-Line "  - **Exports / Handoff**:"
    Add-Line "  - **Evidence**:"
    Add-Line ""
    Add-Line "- [ ] **M06-UI-03: Composite Components (``Modal``, ``ConfirmDialog``, ``Toast``, ``DataTable``)**"
    Add-Line "  - **Files**: ``$UiDir/*``"
    Add-Line "  - **Read First**: ``$DesignPath``, ``$ComponentsPath``, ``docs/design/components/index.html``, ``Exports / Handoff`` of ``M06-UI-02``"
    Add-Line "  - **Must Reuse**: Primitives exported by ``M06-UI-02`` verbatim (zero ad-hoc control overrides)"
    Add-Line "  - **Depends**: ``M06-UI-02``"
    Add-Line "  - **Contract Lock**: Modal ``z-50`` & ``max-height: 90dvh`` + Escape close; Error Toast ``z-60`` persists; DataTable reflows to cards <640px."
    Add-Line "  - **Action**: Implement composite components composing ``M06-UI-02`` primitives verbatim."
    Add-Line "  - **Out of Scope**: No screen pages or API calls."
    Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-UI-03`` + ``$TypecheckCmd`` + ``$BuildCmd``"
    Add-Line "  - **Expected**: ``verify-task`` (``uiux_audit.py``) and build exit 0."
    Add-Line "  - **Source trace**: ``COMPONENT_REQUIREMENTS.md 3.2``"
    Add-Line "  - **Human Check**: Verify Escape closes modal, table reflows at 375px, and error toast stays until dismissed."
    Add-Line "  - **Exports / Handoff**:"
    Add-Line "  - **Evidence**:"
    Add-Line ""
    Add-Line "---"
    Add-Line ""
}

# Sprint 5: Frontend Screens (1-to-1 Parity + Live BE Wire-Up)
Add-Line "## Sprint 5: Frontend Screens (M06-FE -- 1-to-1 SITEMAP Parity + Live BE Wire-Up)"
Add-Line ""

$feDep = if ($hasUi) { '``M06-BE-01``, ``M06-UI-03``' } else { '``M06-BE-01``' }
$feIndex = 1
if (Test-Path $SitemapPath) {
    $sitemapLines = Get-Content $SitemapPath | Where-Object {
        $_ -match "SCR-([A-Z]+-)?[0-9]+" -and $_ -notmatch "mermaid" -and $_ -notmatch "Total Screens"
    } | Select-Object -Unique

    foreach ($line in $sitemapLines) {
        $padId = "{0:D2}" -f $feIndex
        $scrMatch = [regex]::Match($line, "SCR-([A-Z]+-)?[0-9]+")
        $scrId = if ($scrMatch.Success) { $scrMatch.Value } else { "SCR-$padId" }
        $routeMatch = [regex]::Match($line, "(/[a-zA-Z0-9_\-/:*]+)")
        $route = if ($routeMatch.Success) { $routeMatch.Value } else { "/" }
        $cleanLine = ($line -replace "\|", " ").Trim()

        Add-Line "- [ ] **M06-FE-${padId}: Screen View [$scrId] $cleanLine**"
        Add-Line "  - **Files**: ``$FeDir/*``"
        Add-Line "  - **Read First**: ``$DesignPath``, ``docs/design/screens/<role>/$scrId.html``, ``docs/specs/STATE_COPY.md``, ``Exports / Handoff`` of Sprint 3 & Sprint 4, ``$SkillDir\templates\04-dev-execution\checklists\FRONTEND_CHECKLIST.md``"
        Add-Line "  - **Must Reuse**: Components in ``$UiDir/*`` verbatim (zero ad-hoc inline buttons/inputs/modals)"
        Add-Line "  - **Depends**: $feDep"
        Add-Line "  - **Prototype**: ``docs/design/screens/<role>/$scrId.html``"
        Add-Line "  - **Route**: ``$route``"
        Add-Line "  - **API / Data Binding**: Wire directly to corresponding Sprint 2/3 backend endpoint(s) from ``$FsdPath`` -- zero hardcoded mock arrays or dummy UUIDs."
        Add-Line "  - **Contract Lock**: Exact layout/hierarchy from ``$scrId.html``; 5-state matrix (idle/loading/empty/error/success); record ``/* $scrId */`` port traceability in code comment/test/screen-map (zero leaked ``SCR-``/``REQ-`` in rendered UI copy)."
        Add-Line "  - **Action**: Port frozen prototype for ``$scrId`` and wire live data loading, form submission, and real server error toasts."
        Add-Line "  - **Out of Scope**: Do NOT implement other ``SCR-xx`` screens or modify unrelated backend endpoints."
        Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-FE-${padId}`` + ``$TypecheckCmd`` + ``(Invoke-WebRequest -Uri $BaseUrl$route -UseBasicParsing).StatusCode``"
        Add-Line "  - **Expected**: ``verify-task`` (``uiux_audit.py``) exit 0; HTTP ``200``/``307``; live API round-trip works."
        Add-Line "  - **Source trace**: ``$scrId``, ``SITEMAP.md``, ``DESIGN_SPEC.md``"
        Add-Line "  - **Human Check**: Open ``docs/design/screens/<role>/$scrId.html`` and ``$BaseUrl$route`` side by side at 1440px & 375px and test live data/error flows."
        Add-Line "  - **Exports / Handoff**:"
        Add-Line "  - **Evidence**:"
        Add-Line ""
        $feIndex++
    }
}

if ($feIndex -eq 1) {
    Add-Line "- [ ] **M06-FE-01: Primary Screen View & Shell Navigation**"
    Add-Line "  - **Files**: ``$FeDir/*``"
    Add-Line "  - **Read First**: ``$DesignPath``, ``docs/design/screens/``, ``docs/specs/STATE_COPY.md``, ``$SkillDir\templates\04-dev-execution\checklists\FRONTEND_CHECKLIST.md``"
    Add-Line "  - **Must Reuse**: Components in ``$UiDir/*`` verbatim"
    Add-Line "  - **Depends**: ``M06-BE-01``"
    Add-Line "  - **API / Data Binding**: Wire directly to Sprint 2/3 backend endpoints -- zero mock-only arrays."
    Add-Line "  - **Contract Lock**: 5-state matrix; zero leaked ``SCR-``/``REQ-`` UI copy; zero horizontal overflow at 375px."
    Add-Line "  - **Action**: Port frozen prototype screens and wire live backend actions/queries."
    Add-Line "  - **Out of Scope**: No unrelated backend schema changes."
    Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-FE-01`` + ``$TypecheckCmd`` + ``$BuildCmd``"
    Add-Line "  - **Expected**: ``verify-task`` (``uiux_audit.py``) and build exit 0."
    Add-Line "  - **Source trace**: ``SITEMAP.md``, ``DESIGN_SPEC.md``"
    Add-Line "  - **Human Check**: Compare running app at ``$BaseUrl`` side by side against prototype at 1440px & 375px."
    Add-Line "  - **Exports / Handoff**:"
    Add-Line "  - **Evidence**:"
    Add-Line ""
}

Add-Line "---"
Add-Line ""
Add-Line "## Sprint 6: External Integrations & Webhooks (M06-INT -- mark ``M06-INT: N/A -- <reason>`` if none)"
Add-Line ""
Add-Line "- [ ] **M06-INT-01: Third-Party Webhooks & Gateway Integration**"
Add-Line "  - **Files**: ``$BeDir/webhooks/*``"
Add-Line "  - **Read First**: ``$FsdPath`` (Integrations), ``$SkillDir\templates\04-dev-execution\checklists\INTEGRATION_CHECKLIST.md``, official gateway SDK docs"
Add-Line "  - **Must Reuse**: Real ledger/order tables from Sprint 1 & idempotency guard"
Add-Line "  - **Depends**: ``M06-BE-01``"
Add-Line "  - **Contract Lock**: Constant-time HMAC/signature verification (``401``/``403`` invalid); duplicate event ignored idempotently."
Add-Line "  - **Action**: Implement gateway adapter and idempotent webhook receiver with signature & replay protection."
Add-Line "  - **Out of Scope**: No unrelated UI screens."
Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-INT-01`` + ``$TestCmd`` + ``curl`` proving invalid signature rejected and duplicate event is no-op."
Add-Line "  - **Expected**: ``verify-task`` & tests exit 0; zero duplicate ledger entries."
Add-Line "  - **Source trace**: ``FSD.md Integrations``"
Add-Line "  - **Human Check**: Confirm raw logs prove invalid signature rejection and identical DB balance on replay."
Add-Line "  - **Exports / Handoff**:"
Add-Line "  - **Evidence**:"
Add-Line ""
Add-Line "---"
Add-Line ""
Add-Line "## Sprint 7: Testing & Hard Release Gate (M06-TEST & M06-GATE)"
Add-Line ""
Add-Line "- [ ] **M06-TEST-01: Integration & E2E Critical User Journeys**"
Add-Line "  - **Files**: ``tests/*``"
Add-Line "  - **Read First**: ``docs/specs/PRD.md`` (Acceptance Criteria), ``docs/specs/wireflows/``"
Add-Line "  - **Must Reuse**: Seeded accounts from Sprint 1 & real running app/DB"
Add-Line "  - **Depends**: ``M06-FE-01``, ``M06-INT-01``"
Add-Line "  - **Contract Lock**: Covers happy + sad paths for every P0 flow; condition-based waits only (no blind sleep)."
Add-Line "  - **Action**: Write and execute SIT + E2E tests covering core P0 journeys."
Add-Line "  - **Out of Scope**: Do NOT alter production code unless fixing a verified bug."
Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-TEST-01`` + ``$TestCmd``"
Add-Line "  - **Expected**: 100% assertions pass, exit 0."
Add-Line "  - **Source trace**: ``PRD.md Acceptance-Criteria``"
Add-Line "  - **Human Check**: Confirm full test output has zero skipped P0 journeys."
Add-Line "  - **Exports / Handoff**:"
Add-Line "  - **Evidence**:"
Add-Line ""
Add-Line "- [ ] **M06-GATE-01: Production Build, Evidence Manifest, Review Log & Gate Validation**"
Add-Line "  - **Files**: ``RUNBOOK_LOCAL.md``, ``VERIFY_LOCAL.md``, ``AI_REVIEW_LOG.md``, ``DEVELOPMENT_PROGRESS_TRACKER.md``, ``artifacts/final-evidence.md``"
Add-Line "  - **Read First**: ``./VERIFY_LOCAL.md``, ``./RUNBOOK_LOCAL.md``, ``$SkillDir\templates\04-dev-execution\AI_CODE_REVIEW_CHECKLIST_TEMPLATE.md``"
Add-Line "  - **Must Reuse**: All raw outputs captured across Sprints 0-7"
Add-Line "  - **Depends**: ``M06-TEST-01``"
Add-Line "  - **Contract Lock**: Zero agent git commits/pushes; ``VERIFY_LOCAL.md`` includes human-only checks for runtime contrast (DevTools/computed) and interactive components (dropdown/popover/modal); ``validate-gate.ps1 M06`` exits ``0`` (or ``5``)."
Add-Line "  - **Action**: Complete ``VERIFY_LOCAL.md``, ``AI_REVIEW_LOG.md``, and ``DEVELOPMENT_PROGRESS_TRACKER.md``, run build + ``check_evidence.py`` + ``validate-gate.ps1 M06``, then hand off to human for git commit/merge/tag."
Add-Line "  - **Out of Scope**: Zero git mutations by agent."
Add-Line "  - **Verify**: ``& '$SkillDir\scripts\verify\verify-task.ps1' M06-GATE-01`` + ``$TypecheckCmd`` + ``$BuildCmd`` + ``& '$SkillDir\scripts\gates\validate-gate.ps1' M06``"
Add-Line "  - **Expected**: Build, ``check_evidence.py``, and ``validate-gate.ps1 M06`` exit 0 (or 5)."
Add-Line "  - **Source trace**: ``M06 STEP 7-8``"
Add-Line "  - **Human Check**: Review ``git diff``, ``AI_REVIEW_LOG.md``, and commit/merge to ``staging`` from your terminal."
Add-Line "  - **Exports / Handoff**:"
Add-Line "  - **Evidence**:"
Add-Line ""

[System.IO.File]::WriteAllText($Dest, $sb.ToString(), [System.Text.Encoding]::UTF8)

Write-Host "OK $Dest generated successfully (stack: $Stack, DB -> Auth -> BE -> UI -> FE+WireUp order)!" -ForegroundColor Green
