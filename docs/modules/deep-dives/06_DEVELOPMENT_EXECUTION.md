# Module 06 Deep Dive: Development Execution (Extended Examples)

## Contents

- [Code Style Rules (per-stack AGENTS.md)](#code-style-rules-per-stack-agentsmd)
- [Anti-Pattern Detection](#anti-pattern-detection)
- [Database Migration Anti-Patterns](#database-migration-anti-patterns)
- [Dependency Compatibility & Pre-Install Checks](#dependency-compatibility-pre-install-checks)
- [Known Security Risks](#known-security-risks)
- [9-File Harness: Staging & Deployment](#9-file-harness-staging-deployment)
- [Anti-AI-Slop Directives](#anti-ai-slop-directives)
- [Phase-0 Gate Check & Extended Checklists](#phase-0-gate-check-extended-checklists)
- [Example FSD.md Header](#example-fsdmd-header)
- [Module 04 Handoff Strategy](#module-04-handoff-strategy)


> Verbatim extended examples extracted from `docs/modules/06_DEVELOPMENT_EXECUTION.md` (runbook). Read the runbook first; consult this file for full details.

## Code Style Rules (per-stack AGENTS.md)

**Stack-specific differences**:

**Next.js AGENTS.md** (example):
```markdown
## Code Style Rules
- Use Server Components by default
- No `any` types - strict TypeScript
- Zod validation for all API inputs
- File naming: kebab-case
```

**Laravel AGENTS.md** (example):
```markdown
## Code Style Rules
- Use Form Requests for validation
- No raw SQL queries - use Eloquent
- Follow PSR-12 coding standard
- File naming: PascalCase for classes, kebab-case for views
```

**Django AGENTS.md** (example):
```markdown
## Code Style Rules
- Use Django Forms / DRF Serializers for validation
- No raw SQL queries - use Django ORM
- Follow PEP 8 style guide
- File naming: snake_case
```

---
## Anti-Pattern Detection

### Anti-Pattern Detection (AI SLOP Prevention)

Agent must verify scaffold matches FSD.md with expanded checks:

```python
# Pseudo-code verification
def verify_scaffold_matches_fsd():
    fsd_stack = parse_fsd_stack("docs/specs/FSD.md")  # "Laravel 11"
    
    # 1. Framework type check
    if fsd_stack.startswith("Laravel"):
        if not exists("composer.json"):
            raise Error("FSD says Laravel, but no composer.json found. Wrong scaffold.")
        if exists("package.json") and "next" in read("package.json"):
            raise Error("FSD says Laravel, but scaffolded Next.js. Re-scaffold.")
        
        # Version check
        composer = json.load("composer.json")
        laravel_version = composer["require"]["laravel/framework"]
        if "11." not in laravel_version and fsd_stack == "Laravel 11":
            warn("FSD specifies Laravel 11, but scaffolded version mismatch. Consider downgrade.")
    
    elif fsd_stack.startswith("Next.js"):
        if not exists("package.json"):
            raise Error("FSD says Next.js, but no package.json found.")
        pkg = json.load("package.json")
        if "next" not in pkg.get("dependencies", {}):
            raise Error("FSD says Next.js, but package.json missing 'next' dependency.")
        
        # 2. Major version match (CRITICAL)
        next_version = pkg["dependencies"]["next"]
        fsd_version = parse_version(fsd_stack)  # "Next.js 15" → 15
        actual_version = parse_major(next_version)  # "^16.0.0" → 16
        
        if actual_version != fsd_version:
            raise Error(f"BLOCKING: FSD specifies Next.js {fsd_version}, scaffolded {actual_version}. "
                       f"Version mismatch causes API incompatibilities. "
                       f"Fix: npx create-next-app@{fsd_version} or update FSD.md")
        
        # 3. Tailwind version detection (affects AGENTS.md syntax)
        if "tailwindcss" in pkg.get("dependencies", {}):
            tw_version = parse_major(pkg["dependencies"]["tailwindcss"])
            if tw_version >= 4:
                warn("Tailwind v4 detected. Uses CSS-first config (not tailwind.config.js). "
                     "AGENTS.md/CONVENTIONS.md must reference v4 syntax.")
                return {"framework": "nextjs", "tailwind_version": 4}
            else:
                return {"framework": "nextjs", "tailwind_version": 3}
    
    elif fsd_stack.startswith("Django"):
        if not exists("manage.py"):
            raise Error("FSD says Django, but no manage.py found. Wrong scaffold.")
    
    return {"framework": fsd_stack.split()[0].lower()}

# 4. Package manager fallback strategy
def install_dependencies_with_fallback():
    """
    Attempt npm install with timeout fallback to pnpm.
    User feedback: npm timeout loop (3x) wasted 6 minutes.
    """
    try:
        run("npm install", timeout=120)  # 2 min timeout
    except TimeoutError:
        warn("npm install timeout (1st attempt). Retrying once...")
        try:
            run("npm install", timeout=120)
        except TimeoutError:
            warn("npm install timeout (2nd attempt). Switching to pnpm...")
            if not command_exists("pnpm"):
                run("npm install -g pnpm")
            run("pnpm install")  # pnpm usually faster for large node_modules
```

**Verification gates**:
1. **Framework type mismatch** → STOP, re-scaffold correct framework
2. **Major version mismatch** → BLOCKING, fix before proceeding (causes API breaks)
3. **Tailwind v4 detected** → Adjust harness files to use v4 syntax (CSS-first config)
4. **npm timeout (2x)** → Auto-switch to pnpm (avoid 3rd retry loop)

**Post-scaffold checklist**:
```bash
# Verify scaffold output structure
- [ ] Framework files exist (package.json / composer.json / manage.py)
- [ ] Major version matches FSD.md (Next.js 15 = 15.x, not 16.x)
- [ ] Tailwind version checked (v3 vs v4 affects config syntax)
- [ ] Dependencies installed (with fallback strategy if timeout)
- [ ] No blocking advisories (eslint-config-next version mismatch, etc.)
- [ ] Peer dependencies resolved (check pnpm/npm warnings)
- [ ] No deprecated packages (search for deprecation warnings in install output)
```

**If blocking issues found**: Fix IMMEDIATELY before generating harness files. Harness files (AGENTS.md, CONVENTIONS.md) embed framework/library syntax that must match actual versions.
## Database Migration Anti-Patterns

### Database Migration Anti-Patterns

**Common errors caught from user feedback**:

#### 1. Foreign Key Forward Reference (Topological Sort)
```sql
-- ❌ WRONG: References table not yet created
CREATE TABLE time_entries (
  id UUID PRIMARY KEY,
  invoice_id UUID REFERENCES invoices(id)  -- invoices doesn't exist yet!
);

CREATE TABLE invoices (
  id UUID PRIMARY KEY
);

-- ✅ CORRECT: Parent tables first
CREATE TABLE invoices (
  id UUID PRIMARY KEY
);

CREATE TABLE time_entries (
  id UUID PRIMARY KEY,
  invoice_id UUID REFERENCES invoices(id)  -- invoices exists now
);
```

**Rule**: Topological sort - tables with no foreign keys first, then tables that reference them.

**Dependency order example**:
1. `users` (no deps)
2. `profiles` → users
3. `clients` → users
4. `projects` → clients
5. `invoices` → projects
6. `time_entries` → invoices
7. `expenses` → invoices

#### 2. UUID Generation Function (Modern Postgres)
```sql
-- ❌ WRONG: Requires uuid-ossp extension
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4()
);

-- ✅ CORRECT: Built-in Postgres 13+ (Supabase default)
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid()
);
```

**Rule**: For Supabase/modern Postgres (13+), always use `gen_random_uuid()` (no extension needed).

#### 3. Peer Dependencies Check
```bash
# After npm/pnpm install, check for warnings:
pnpm install
# Look for: [WARN] unmet peer dependency "@supabase/supabase-js@^2.0.0"

# Fix immediately:
pnpm add @supabase/supabase-js
```

**Rule**: Read install warnings. Unmet peer dependencies = runtime errors.

#### 4. Deprecated Packages
```bash
# Check deprecation warnings during install:
npm WARN deprecated @supabase/auth-helpers-nextjs@0.10.0

# ✅ Remove immediately, find replacement:
npm uninstall @supabase/auth-helpers-nextjs
# Use @supabase/ssr instead (current recommended)
```

**Rule**: Deprecation warning = immediate action. Don't proceed with deprecated packages.

## Dependency Compatibility & Pre-Install Checks

**CRITICAL: Check compatibility BEFORE installing any package.**

### Pre-Install Verification Workflow

```bash
# STEP 1: Check peer dependencies (MANDATORY)
npm info <package-name> peerDependencies

# STEP 2: Check deprecation status
npm view <package-name> deprecated

# STEP 3: Check current stable version
npm view <package-name> version

# STEP 4: If installing, pin to compatible version
pnpm add <package-name>@<compatible-version>
```

### Common Compatibility Matrices

#### Next.js Ecosystem (v15.x)
```
next@15.x requires:
  - react@18.x (NOT 19.x)
  - @types/react@18.x (NOT 19.x)
  - eslint-config-next@15.x (must match next version)
  - tailwindcss@3.x (v4 has breaking changes)
```

#### Form Validation Stack
```
react-hook-form@7.x + Zod validation:
  - zod@3.x (v4 has breaking changes with existing ecosystem)
  - @hookform/resolvers@3.x (v5 requires Zod v4, breaks with v3)
```

#### Supabase Auth Stack
```
✅ CURRENT (2026):
  - @supabase/ssr@latest (official auth solution)
  - @supabase/supabase-js@2.x (peer dependency)

❌ DEPRECATED:
  - @supabase/auth-helpers-nextjs (discontinued, no security updates)
  - @supabase/auth-helpers-react (discontinued)
```

### Critical Dependency Errors (User-Reported)

#### Error 1: Zod v4 Incompatibility
```bash
# ❌ WRONG: Installs v4.6.5 (breaks react-hook-form)
pnpm add zod

# ✅ CORRECT: Pin to v3.x
pnpm add zod@^3.23.8

# Verify compatibility:
npm info react-hook-form peerDependencies
# Shows: "zod": "^3.0.0" → v4 NOT supported
```

**Why v4 breaks**: API changes in `.refine()`, `.transform()`, schema composition.

#### Error 2: @hookform/resolvers Version Mismatch
```bash
# ❌ WRONG: v5 requires Zod v4
pnpm add @hookform/resolvers@latest  # installs v5.9.1

# ✅ CORRECT: v3.x for Zod v3
pnpm add @hookform/resolvers@^3.9.1

# Runtime error if mismatched:
# TypeError: zodResolver is not a function
```

#### Error 3: Type Package Version Mismatch
```bash
# ❌ WRONG: @types/react v19 with React v18
pnpm add @types/react@latest

# ✅ CORRECT: Types must match runtime
pnpm add @types/react@18.3.11 @types/react-dom@18.3.1

# Verify:
grep '"react"' package.json  # Check React version
grep '@types/react' package.json  # Must match major version
```

### Font Loading Fallback Strategy

**Problem**: `next/font/google` CDN timeouts (network blocking/slow).

```typescript
// ❌ FRAGILE: Depends on Google Fonts CDN
import { Geist } from 'next/font/google'

const geist = Geist({ subsets: ['latin'] })

// ✅ RELIABLE: Local font package (no network dependency)
import { GeistSans } from 'geist/font/sans'
import { GeistMono } from 'geist/font/mono'

// Install first:
// pnpm add geist
```

**Rule**: Prefer local font packages over CDN for dev reliability.

### Deprecated Package Handling

```bash
# Check before install:
npm view @supabase/auth-helpers-nextjs deprecated
# Output: "Package discontinued. Use @supabase/ssr"

# If deprecated found:
# 1. Find official replacement (check package README or migration guide)
# 2. DO NOT INSTALL deprecated package
# 3. Use replacement immediately

# Example migration:
pnpm remove @supabase/auth-helpers-nextjs
pnpm add @supabase/ssr @supabase/supabase-js
```

**Deprecation types**:
- **Critical**: Security vulnerabilities (Next.js CVE warnings) → upgrade ASAP or document risk
- **High**: Runtime packages discontinued → find replacement before install
- **Low**: Dev dependencies (ESLint) → lower priority, but track for future upgrade

### Security Vulnerability Handling

```bash
# Example: Next.js 15.0.3 CVE warning
npm WARN deprecated next@15.0.3: CVE-2025-66478

# Decision matrix:
# 1. FSD locks version → Document as known risk in README
# 2. No spec lock → Upgrade to patched version
# 3. Critical CVE + locked → Escalate to user for spec change approval
```

**Documentation template**:
```markdown
## Known Security Risks

- **next@15.0.3**: CVE-2025-66478 (unspecified vulnerability)
  - Status: Tracked, locked per FSD.md requirement
  - Mitigation: [describe workaround if available]
  - Upgrade path: [when spec allows upgrade to 15.0.4+]
```

---
## 9-File Root Harness: Progressive Lifecycle & Safe `_scaffold/` Merge

⚠️ **CRITICAL: Live Root Harness + Safe `_scaffold/` Merge**

**Harness files live directly at project root (`./`) progressively from M00 onward — no `docs/harness-root/` staging folder.**

**Why live root + `_scaffold/` merge?**
- AI coding agents automatically load `./AGENTS.md` and `./DESIGN.md` from project root during M00–M05 planning & prototyping
- Framework CLIs (`create-next-app`, `laravel new`, `create-expo-app`) require an empty target folder, so running them into temporary `_scaffold/` avoids conflicts with existing `docs/`, `./AGENTS.md`, and `./DESIGN.md`
- Upgrading `./AGENTS.md` to the locked `{stack}` template in M06 STEP 2 ensures zero framework boilerplate survives

**Timeline**:
1. **M00 (`init-project`)**: Live `./AGENTS.md` copied from `templates/04-dev-execution/AGENTS_TEMPLATE.md` directly at project root (all scales)
2. **M04 (UI/UX)**: `./DESIGN.md` written directly at project root
3. **M05 (Architecture, Medium+)**: `./CONTEXT.md` and `./ARCHITECTURE.md` written directly at project root
4. **M06 STEP 1 (Safe Scaffold)**: Run framework CLI into temporary `_scaffold/`, merge into `./` without overwriting existing root harness files or `docs/`, then delete `_scaffold/`
5. **M06 STEP 2 (Upgrade & Complete Root Harness)**: Upgrade `./AGENTS.md` with locked `{stack}` rules and add the remaining coding harness files (`CONVENTIONS.md`, `.env.example`, `RUNBOOK_LOCAL.md`, `VERIFY_LOCAL.md`, plus `TODO.md` in STEP 5)

---

⚠️ **CRITICAL PRE-FLIGHT WARNING: Framework-Specific AGENTS.md Conflicts**

Multiple frameworks auto-generate conflicting `AGENTS.md` or similar files inside `_scaffold/`:
- **Next.js**: `create-next-app` generates 9-line boilerplate `AGENTS.md` — **never** let it overwrite your root `./AGENTS.md`
- **Laravel**: No conflict (Laravel does not generate AGENTS.md)
- **Rails**: Generates `README.md` (rename to `README_FRAMEWORK.md` if needed)
- **Django**: No conflict

**Agent root harness upgrade workflow (MANDATORY in M06 STEP 2 after `_scaffold/` merge)**:

```
Target: ./ (project root)

  Files (Medium+: 9 total; Small: AGENTS.md, DESIGN.md, TODO.md):
    - AGENTS.md (live since M00 -> upgraded with templates/04-dev-execution/{stack}/AGENTS.md; never Next.js boilerplate)
    - DESIGN.md (live since M04 -> preserved verbatim)
    - CONTEXT.md (created M05 or M06 STEP 2 from CONTEXT_TEMPLATE.md)
    - ARCHITECTURE.md (created M05 or M06 STEP 2 from {stack}/ARCHITECTURE.md)
    - CONVENTIONS.md (created M06 STEP 2 from {stack}/CONVENTIONS.md)
    - TODO.md (generated M06 STEP 5 from TODO_TEMPLATE.md + FSD/SITEMAP)
    - .env.example (created M06 STEP 2 from {stack}/.env.example or ENV_EXAMPLE_TEMPLATE.md)
    - VERIFY_LOCAL.md (created M06 STEP 2, finalized STEP 8 from VERIFY_LOCAL_TEMPLATE.md)
    - RUNBOOK_LOCAL.md (created M06 STEP 2, finalized STEP 8 from RUNBOOK_LOCAL_TEMPLATE.md)
```

**Note**: VERIFY_LOCAL.md and RUNBOOK_LOCAL.md require project-specific generation.
Templates contain placeholders that MUST be replaced with FSD endpoints, stack commands, and actual screens.

**NEVER skip the M06 STEP 2 upgrade!** Framework boilerplate lacks engineering standards.

---

*AI coding tool evaluation & selection guide: `references/technical/AI_DEVELOPMENT_TOOLS_COMPARISON.md`*

Before triggering AI agents to write code, ensure all required control files are complete in the project root folder:

**Prerequisites**: Safe `_scaffold/` merge completed in STEP 1.

**Progressive root creation workflow (M00–M06)**:
```
Agent reads templates from skill:// and writes directly to project root (./):
  Source: skill://solo-project-lifecycle/templates/04-dev-execution/{stack}/ (plus universal templates)
  Target: ./ (project root)

  Already live at root before M06:
    - M00: ./AGENTS.md (universal rules; upgraded to {stack}/AGENTS.md in M06 STEP 2)
    - M04: ./DESIGN.md (tokens & visual rules)
    - M05 (Medium+): ./CONTEXT.md, ./ARCHITECTURE.md

  Added/upgraded at M06 STEP 2 & STEP 5:
    - ./AGENTS.md -> upgraded from skill://templates/04-dev-execution/{stack}/AGENTS.md
    - ./CONVENTIONS.md, ./.env.example -> from skill://templates/04-dev-execution/{stack}/
    - ./TODO.md -> generated from skill://templates/04-dev-execution/TODO_TEMPLATE.md + FSD tables + SITEMAP screens
    - ./VERIFY_LOCAL.md -> generated from skill://templates/04-dev-execution/VERIFY_LOCAL_TEMPLATE.md + FSD endpoints + stack commands
    - ./RUNBOOK_LOCAL.md -> generated from skill://templates/04-dev-execution/RUNBOOK_LOCAL_TEMPLATE.md + stack-specific commands

  Generation process:
    1. Read FSD.md: extract tables, endpoints, security features
    2. Read SITEMAP.md: extract screens
    3. Read ARCHITECTURE.md: extract stack (nextjs|laravel|django|go|expo|...)
    4. Substitute placeholders in templates with actual project data
    5. Write generated files directly to ./ (project root)
```
**Safe scaffold & root harness verification workflow (M06 STEP 1–2)**:
```
⛔ STRICT ORDER — run top to bottom, NEVER reorder:

  # Step 1: Scaffold into temporary _scaffold/ (never directly into a non-empty root)
  #   e.g. pnpm create next-app@latest _scaffold --typescript --tailwind --app
  #   Remove framework boilerplate _scaffold/AGENTS.md if generated, merge remaining files
  #   into ./ without overwriting existing root harness files or docs/, then:
  rm -rf _scaffold/

  # Step 2: Upgrade ./AGENTS.md to locked {stack} rules and add remaining root harness files
  #   (Small: AGENTS.md, DESIGN.md, TODO.md | Medium+: all 9 files including .env.example)

  # Step 3: Verify required harness files are present in root
  ls -1 | grep -E '^(AGENTS|CONTEXT|ARCHITECTURE|DESIGN|CONVENTIONS|TODO|RUNBOOK_LOCAL|VERIFY_LOCAL)\.md$'
  ls -1 .env.example
  # Expected: 9 files total on Medium+ (3 on Small):
    AGENTS.md, ARCHITECTURE.md, CONTEXT.md, CONVENTIONS.md, DESIGN.md,
    TODO.md, .env.example, VERIFY_LOCAL.md, RUNBOOK_LOCAL.md
```
### Stack-Specific Template Examples

#### Next.js AGENTS.md (TypeScript Strict Mode)
```markdown
# AI Agent Guidelines - Next.js Project
```
## Anti-AI-Slop Directives

### Anti-AI-Slop Code Directives (Enforced across all AGENTS.md)
Every stack-specific `AGENTS.md` strictly bans these AI coding defects:
1. **Banned: Redundant & Obvious Comments**: No commenting what the code clearly does (e.g., `// Add 1 to x` above `x += 1`). No leaving `// TODO: Implement later` stubs in production files. No commented-out dead code.
2. **Banned: Silent Failures**: No `try { ... } catch {}` that swallows errors. All failures must be logged, rethrown, or surfaced as a typed error.
3. **Banned: Dead Code & Unused Imports**: No unreachable branches, unused variables, or orphaned imports.
4. **Race Conditions (Mandatory)**: Any read-modify-write on shared state (stock, balances, counters, booking slots, status transitions) must be atomic — DB transaction + row lock, unique constraint, or compare-and-swap. Webhooks/payment callbacks must be idempotent. Never check-then-act across two queries.
5. **Banned: Hallucinated Libraries & APIs**: No importing uninstalled or fictitious packages. Verify all dependencies exist before importing.

Related bans (security-focused, in every stack file): hardcoded secrets, unvalidated inputs, and raw SQL string concatenation.

> **Verification**: `validate-gate.sh M06` mechanically scans source for type-suppression escape hatches, placeholder TODO stubs, hardcoded secrets, narrating comments, and unlocked read-modify-write statements.

---

## Phase-0 Gate Check & Extended Checklists

### STEP 0 Gate-Check Script (PowerShell, from runbook v1)

```powershell
# GATE CHECK - Module 06 Phase 0: Verify locked stack decision exists
$state = if (Test-Path "docs/pm/PROJECT_STATE.md") { Get-Content "docs/pm/PROJECT_STATE.md" -Raw } else { "" }
$isSmall = ($state -match "(?i)Scale:\s*small") -or ((Test-Path "PROJECT_LITE.md") -and -not (Test-Path "docs/pm/PROJECT_STATE.md"))

if ($isSmall) {
    if (-not (Test-Path "PROJECT_LITE.md")) {
        Write-Error "GATE FAILED: PROJECT_LITE.md not found. Fast-Track Small Scale requires PROJECT_LITE.md."
        exit 1
    }
    Write-Host "PHASE 0 PASSED: Small Scale Fast-Track detected via PROJECT_LITE.md"
} else {
    if (-not (Test-Path "docs/specs/FSD.md")) {
        Write-Error "GATE FAILED: FSD.md not found. Module 06 requires FSD.md from Module 05."
        exit 1
    }
    $fsdContent = Get-Content "docs/specs/FSD.md" -Raw
    if ($fsdContent -notmatch "Stack Decision LOCKED:") {
        Write-Error "GATE FAILED: FSD.md missing locked stack decision. Re-run Module 05 questionnaire & lock stack."
        exit 1
    }
    if ($fsdContent -match "Stack Decision LOCKED:\s*(.+)") {
        Write-Host "PHASE 0 PASSED: Locked stack detected: $($matches[1].Trim())"
    }
    if ($fsdContent -notmatch "Module 04 Handoff Strategy") {
        Write-Error "GATE FAILED: FSD.md missing 'Module 04 Handoff Strategy' section. Update FSD.md."
        exit 1
    }
    Write-Host "FSD.md verification complete. Proceeding to scaffold..."
}
```

### Enforcement map (which script checks what)

| STEP | Claim in the runbook | Enforced by |
|---|---|---|
| 0 | FSD has `Stack Decision LOCKED:` + `Module 04 Handoff Strategy` | `validate-gate.sh M06` (blocking) and `M05` (producer side) |
| 1 | Scaffold command strictly from FSD | `verify-framework-version.sh` scaffold-type guard |
| 2 | All 9 harness files in root, not staged | `validate-gate.sh M06` |
| 3 | Lockfile major.minor == FSD pinned versions | `verify-framework-version.sh` |
| 5 | TODO covers 100% of FSD/PROJECT_LITE items; `M06-SETUP-03` pre-read | `validate-gate.sh M06` |
| 6 | One task per turn; `[x]` carries a human approval line | `validate-gate.sh M06` (`check_task_approval`) |

### Scaffold Gate: Verify Scaffold Matches FSD (pseudo-code)

```python
def verify_scaffold_matches_fsd():
    fsd_stack = parse_fsd_stack("docs/specs/FSD.md")  # e.g. "Laravel 11"
    if fsd_stack.startswith("Laravel"):
        if not exists("composer.json"): raise Error("FSD says Laravel, but no composer.json. Wrong scaffold.")
        if exists("package.json") and "next" in read("package.json"): raise Error("FSD says Laravel, but scaffolded Next.js. Re-scaffold.")
        laravel_version = json.load("composer.json")["require"]["laravel/framework"]
        if "11." not in laravel_version and fsd_stack == "Laravel 11": warn("Laravel version mismatch vs FSD.")
    elif fsd_stack.startswith("Next.js"):
        pkg = json.load("package.json")
        if "next" not in pkg.get("dependencies", {}): raise Error("package.json missing 'next'.")
        # Major version match (CRITICAL): FSD "Next.js 15" vs resolved "^16.0.0" -> BLOCKING
        if parse_major(pkg["dependencies"]["next"]) != parse_version(fsd_stack):
            raise Error(f"BLOCKING: version mismatch. Fix: npx create-next-app@{fsd_version} or update FSD.md")
        # Tailwind version detection (affects AGENTS.md syntax)
        if parse_major(pkg["dependencies"]["tailwindcss"]) >= 4:
            warn("Tailwind v4 detected. CSS-first config (not tailwind.config.js). Harness files must use v4 syntax.")
    elif fsd_stack.startswith("Django"):
        if not exists("manage.py"): raise Error("FSD says Django, but no manage.py. Wrong scaffold.")
    return {"framework": fsd_stack.split()[0].lower()}

def install_dependencies_with_fallback():
    # npm timeout loop (3x) wasted 6 minutes in the field -> switch to pnpm after 2 timeouts
    try: run("npm install", timeout=120)
    except TimeoutError:
        try: run("npm install", timeout=120)
        except TimeoutError:
            if not command_exists("pnpm"): run("npm install -g pnpm")
            run("pnpm install")
```

**Verification gates**: (1) framework type mismatch -> STOP, re-scaffold; (2) major version mismatch -> BLOCKING, fix first; (3) Tailwind v4 -> adjust harness files to v4 syntax; (4) npm timeout 2x -> auto-switch to pnpm.

### Post-Scaffold Checklist

```bash
# - [ ] Framework files exist (package.json / composer.json / manage.py)
# - [ ] Major version matches FSD.md (Next.js 15 = 15.x, not 16.x)
# - [ ] Tailwind version checked (v3 vs v4 affects config syntax)
# - [ ] Dependencies installed (fallback strategy if timeout)
# - [ ] No blocking advisories (e.g., eslint-config-next version mismatch)
# - [ ] Peer dependencies resolved (no [WARN] unmet peer)
# - [ ] No deprecated packages (search install output for deprecation warnings)
```

### Module Completion Checklist (Full Body)

**Pre-handoff quality gates:**
- Scaffold verification: framework type matches FSD; major version matches FSD; Tailwind version detected; dependencies installed; peer dependencies resolved (no `[WARN] unmet peer`); no deprecated packages in package.json/composer.json; no blocking advisories.
- Dependency compatibility (MANDATORY): `npm info <key-packages> peerDependencies`; Zod compatible with react-hook-form (v3.x, NOT v4); `@hookform/resolvers` matches Zod (v3.x for Zod v3); `@types/react` matches react major (18.x for react 18); `eslint-config-next` matches `next`; no deprecated packages (`npm view <pkg> deprecated`); local font packages preferred over CDN; spec-locked CVEs documented.
- Harness files live & upgraded at root: all 9 present in `./` (`AGENTS.md` upgraded to locked `{stack}`, `ARCHITECTURE.md`, `CONTEXT.md`, `CONVENTIONS.md`, `DESIGN.md`, `TODO.md`, `.env.example`, `RUNBOOK_LOCAL.md`, `VERIFY_LOCAL.md`; check with `cat AGENTS.md`).
- Smoke test: dev server starts (`npm run dev` / `php artisan serve`); no import errors on first load; linter runs clean (`npm run lint`); type check passes (`pnpm run type-check` or `tsc --noEmit`); no peer dependency warnings in `pnpm list`; database connection works (if applicable).

**NEVER declare "M06 complete" with outstanding checkboxes. "Deployed" != "Verified" - test execution required.**

### Template Selection Matrix (Stack-Specific Harness Paths)

| Template File | Next.js Path | Laravel Path | Django Path | Go Path | Expo Path |
|---|---|---|---|---|---|
| AGENTS.md | `templates/04-dev-execution/nextjs/AGENTS.md` | `templates/04-dev-execution/laravel/AGENTS.md` | `templates/04-dev-execution/django/AGENTS.md` | `templates/04-dev-execution/go/AGENTS.md` | `templates/04-dev-execution/expo/AGENTS.md` (+ `expo/README.md`) |
| ARCHITECTURE.md | `templates/04-dev-execution/nextjs/ARCHITECTURE.md` | `templates/04-dev-execution/laravel/ARCHITECTURE.md` | `templates/04-dev-execution/django/ARCHITECTURE.md` | `templates/04-dev-execution/go/ARCHITECTURE.md` | Generate from FSD boundaries; see Expo guide |
| CONVENTIONS.md | `templates/04-dev-execution/nextjs/CONVENTIONS.md` | `templates/04-dev-execution/laravel/CONVENTIONS.md` | `templates/04-dev-execution/django/CONVENTIONS.md` | `templates/04-dev-execution/go/CONVENTIONS.md` | Generate from FSD and Expo guide |

### Extended Stack Scaffold Commands (Non-Primary Stacks)

| Detected Stack | Scaffold Command | ORM/Migration Tool |
|---|---|---|
| Expo / React Native | `npx create-expo-app@latest <proj> --template <template compatible with FSD-locked SDK>`; pin the FSD `expo` package with npm and commit `package-lock.json` | Expo Router / SQLite or selected FSD data layer |
| Remix | `npx create-remix@latest` | Prisma / Drizzle |
| SvelteKit | `npm create svelte@latest` | Prisma / Drizzle |
| Astro | `npm create astro@latest` | Prisma (API routes) |
| Laravel + Inertia | `composer create-project laravel/laravel && php artisan inertia:install vue` | Eloquent + Inertia |
| FastAPI | `mkdir myproject && poetry init` | SQLAlchemy / Tortoise ORM |
| Rails | `rails new myproject --database=postgresql --css=tailwind` | ActiveRecord |
| Spring Boot | `curl https://start.spring.io/starter.zip -o myproject.zip` | JPA / Hibernate |

### FSD.md Extraction Examples (Stack Config, Handoff, DB Syntax)

```markdown
## Example FSD.md Header
Stack Decision LOCKED: Laravel Monolith (Option A)
**Chosen Stack**:
- Frontend: Laravel Blade + Inertia.js (Vue 3)
- Backend: Laravel 11
- Database: MySQL 8
- Deployment: DigitalOcean Droplet 4GB
- Monitoring: Laravel Telescope
```

Agent extracts: `frontend_framework` = "Laravel Blade + Inertia.js"; `backend_framework` = "Laravel 11"; `database` = "MySQL 8"; `orm_tool` = "Eloquent".

```markdown
## Module 04 Handoff Strategy
**Compatibility Level**: Level 4 (Hybrid - Inertia.js)
**Conversion Plan**:
1. Extract 18 Vue components from component specs
2. Setup Inertia.js in Laravel (ziggy routes, Vite config)
3. Create Laravel routes for every page
**Estimated Conversion Time**: 5-7 days
```

Agent extracts: `compatibility_level` = 4; `conversion_approach` = "Hybrid - Inertia.js"; `estimated_days` = 5-7.

```markdown
### Framework Versions (Pinned)
- **Framework**: Next.js ^15.0.3 (App Router)
- **Language / Runtime**: Node.js 22 LTS
- **ORM / Driver**: Drizzle ORM
```

**M06 STEP 3 parses this section**, and both shapes are accepted:
the **template form** above (stack name inside the value) and the **bare form**
`- Next.js: 15.0.3`. `verify-framework-version.sh` compares major.minor against the
lockfile and reports the Tailwind major. A FSD that follows the shipped
`FSD_TECHNICAL_TEMPLATE.md` must never fail its own version gate — that regression is
guarded by `scripts/verify/test-gate-regressions.sh`.

```sql
-- FSD.md contains MySQL syntax (NOT PostgreSQL) -> use matching migration tool
CREATE TABLE users (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

### Self-Verification Commands (GATE Exit Protocol)

```text
terminal('pnpm run type-check')  -> Exit code 0 (no TypeScript errors)
terminal('pnpm run test:smoke')  -> All assertions passed
terminal('pnpm audit')           -> No critical vulnerabilities
read VERIFY_LOCAL.md             -> Documented test results exist
terminal('git log -1')           -> Latest commit exists on staging branch
```

Approval prompt to user: *"All core features have been developed and verified locally (Smoke Test PASS). Is this development output approved before we initiate the next phase?"*

## Runbook Step Originals (moved 2026-11-04)

The runbook now carries the condensed form of these steps. Original text verbatim:

### STEP 3 (original)

**STEP 3 — Version gate (MANDATORY).** Run `./scripts/verify/verify-framework-version.sh` (or `.ps1`). It checks the scaffold manifest type matches FSD, then lockfile vs FSD `Framework Versions (Pinned)`: **major.minor exact**. Current lockfile comparators: Next.js, Laravel, Django, FastAPI, Go, SvelteKit, Nuxt, Rails, and Expo (Expo requires npm `package-lock.json` and runs `npx expo install --check` plus `npx expo-doctor@latest`). Tailwind v3/v4 is reported where applicable. Mismatch or missing comparator → FAIL. Other stacks in `STACK_SUPPORT_MATRIX.md` are tracked/recommended but are not M06 gate-ready until both scaffold/harness guidance and bash + PowerShell lockfile comparators exist. Never claim STEP 3 passed when the verifier says the pin is UNVERIFIED. Anti-overkill (`references/stacks/STACK_SUPPORT_MATRIX.md`): Small = no Docker/microservices; Medium = monolith (no Kafka/K8s); Large = modular monolith + DB + Redis. Drift → prune.

### STEP 5 (original)

**STEP 5 — Generate TODO.md** via `templates/04-dev-execution/TODO_TEMPLATE.md`. Read PRD/FSD/SITEMAP/COMPONENT_REQUIREMENTS/DESIGN_SPEC (or PROJECT_LITE.md). **100% Multi-Document Specification Decomposition (Anti-Bundling Standard)**:
- **1-to-1 Screen Parity with SITEMAP (SCR-01..SCR-N)**: Every screen listed in `SITEMAP.md` MUST have an individual `M06-FE-xx` task. Compressing or bundling multiple screens into generic placeholders (e.g. "Core Screens") is strictly forbidden.
- **Dedicated Auth & RBAC Tasks**: If authentication, sessions, or role guards are specified in FSD/SITEMAP, TODO MUST include explicit `M06-AUTH-xx` tasks (or `M06-SETUP-xx` / `M06-BE-xx`) for auth configuration, login/logout screens, and route middleware guards.
- **UI Design System & Primitives (COMPONENT_REQUIREMENTS)**: When `COMPONENT_REQUIREMENTS.md` is present, reusable UI primitives (Button, Input, Badge, etc.) and composite patterns (Card, DataTable, Modal, ConfirmDialog) MUST be established in a dedicated sprint or prerequisite tasks before screen assembly.
- **Database & Business Logic 1-to-1 Mapping**: 1 task per DB table/model migration + seeder idempotency (`M06-DB-xx`), and 1 task per major server action/business engine (`M06-BE-xx`).
- **Enterprise WBS Phasing Scope Boundary**: For projects originating from Enterprise WBS Decomposition (`A01_WORK_BREAKDOWN_PHASING.md`), `TODO.md` MUST strictly scope tasks only for the **active contracted Phase** (e.g. Phase 1 MVP, 8–15 P0 features). Generating multi-phase monolithic TODO backlogs is strictly prohibited.
- Exactly 7 closed categories across all scales: `M06-{SETUP|DB|BE|FE|INT|TEST|GATE}-xx` (sub-categories are expressed strictly via sprint headings/titles, no ad-hoc prefixes); mandatory `M06-SETUP-03` specs pre-read (gate-checked). Each task: **Verify** {stack cmd}, **Expected** {criteria}, **Evidence** {output}.
- **Approval Protocol**: When the human replies with "approve", "approved", "acc", or "ok lanjut", the agent immediately marks `- [x]`, appends `Evidence: <raw output>`, and writes `Approved: YYYY-MM-DD by <name>`.
- 🛑 **END TURN after writing TODO.md** — present task count and coverage mapping; wait for user confirmation BEFORE implementing the first task.

### STEP 6 (original)

**STEP 6 — Implement per TODO (DB → API → prototype).** **One task per turn**: implement → run `Verify` → audit 10-Check S.U.P.E.R review card & telemetry drift check (`patterns/architecture/SUPER_ARCHITECTURE_AND_ADAPTIVE_CONTROL_PATTERN.md`) → enforce agent execution guardrails (zero scratchpad comments, edit-over-create file hygiene per `patterns/architecture/AI_AGENT_SYSTEM_PROMPT_ENGINEERING_PATTERN.md`) → report Evidence → 🛑 **END TURN**. Human approves before `[x]` and the next task; `Approved: <date> by <name>` is **gate-enforced** (self-ticked tasks fail). Batch only when the user names task IDs.
- **Evidence must resolve, not just be cited**: when a task produces a visible surface or a file artifact, run `python3 scripts/verify/check_evidence.py . --report artifacts/final-evidence.md` before claiming completion. `validate-gate.sh M06` runs `check_evidence.py` automatically to confirm cited files exist and are non-empty, and rejects reusing one artifact across unrelated task categories — it proves files exist, not that tests passed or current code was run. State what you looked at and what you did **not** verify.
- **Zero UI Invention from Scratch (1-to-1 Prototype Conversion)**: For every frontend screen task (`M06-FE-xx`), the agent MUST port the layout, component hierarchy, Tailwind styling, and micro-interactions directly from `docs/design/screens/<screen>.html`. Inventing divergent card styles (e.g. replacing dark/colored hero cards with plain white boxes), inconsistent filters, or unapproved layouts from memory is STRICTLY FORBIDDEN.
- **Zero Spec Identifier Leaks in Customer UI**: Internal spec codes (`SCR-xx`, `REQ-xx`, `M06-FE-xx`, `FSD-xx`) MUST NEVER be rendered into user-facing headings, badges, labels, or subtitles. Strip all specification metadata during frontend component assembly.
- **Anti-False-Verification Mandate (The 404 Route Defense)**:
  - For every frontend route/screen task (`M06-FE-xx`), the `Verify` command MUST directly test that specific route via automated HTTP probe (e.g. `curl -fsSL -o /dev/null -w "%{http_code}" http://localhost:3000/<route>` or PowerShell `Invoke-WebRequest` asserting HTTP 200/307) or production build manifest check (`npm run build`).
  - An agent is **STRICTLY PROHIBITED** from running unrelated unit tests (e.g. `npm test` on backend calculations) and presenting exit code 0 as evidence for a frontend UI task.
  - A route returning **HTTP 404** or an unhandled client/server crash when visited is an immediate critical defect that blocks approval.
- **DB & Seed Idempotency**: stack ORM migrations; pooling; FK-column indexes; reversible; **all seeder scripts MUST be 100% idempotent** (using deterministic static UUIDs / UPSERT / `ON CONFLICT DO NOTHING`) so executing the seeder 10x never produces duplicate records or violates unique constraints.
- **API**: endpoints per FSD, Zod/schema validation + 3 pillars — Security: encryption, HttpOnly cookies, parameterized queries; Performance: N+1 prevention, caching, indexing, bounded pagination (`limit <= 100`); Resources: connection pooling (PgBouncer/Supavisor), streaming, memory.
- **Frontend Mutation Guardrails**: all mutating forms MUST bind to loading/submitting states (`disabled={isSubmitting}`) with visual indicators to prevent client-side double submits and duplicate records.
- **Concurrency, Deadlock Prevention & Hygiene**:
  - Read-modify-write on stock/balance/counter/status MUST be atomic (tx + row lock, unique constraint, or CAS); webhooks idempotent.
  - **Deadlock Prevention Protocol**: Any transaction acquiring row-level locks on multiple records across tables or rows MUST acquire locks in a globally deterministic order (strictly `ORDER BY id ASC` or deterministic primary key sort) to mathematically prevent database deadlocks (PostgreSQL error `40P01`).
  - **Graceful Shutdown Protocol**: Server entrypoints and background workers MUST intercept `SIGTERM` and `SIGINT` signals to reject new incoming traffic, drain in-flight jobs/requests, and cleanly close database pools within a 10s grace timeout (prevents corrupted transactions during deploys).
  - No comments that restate code, no stubs, no commented-out code. Details: deep dive.
- **Prototype**: per FSD `Module 04 Handoff Strategy` (Levels 1-4); **UI 100% identical to frozen prototype**; static screens first (Sprint 3), data-backed after DB+API.
- **5 UI states** per screen (idle/loading/success/error/empty).
- **Zero Raw Browser Alerts Mandate**: Using `window.alert()`, `confirm()`, or `prompt()` is strictly forbidden as amateur AI slop. All notifications and user confirmations MUST use custom design-calibrated Toasts (e.g. Sonner/hot-toast) and styled Dialog Modals (with `backdrop-blur-sm`, `rounded-2xl`, and micro-interaction animations).
- **Error Boundaries & Unhandled Exception Defense**: Frontend MUST implement nested and root Error Boundaries (`error.tsx` in Next.js / boundary component) with reset action to eliminate White Screen of Death; Backend MUST catch unhandled rejections with structured logging.
- **Hydration-free UI (SSR stacks)**: if a view is correct without hydration, it must be built that way. No `Date.now()`/`new Date()`/`Math.random()`/`localStorage`/bare `toLocaleString()` during the initial render; every date/number formatter passes an explicit `locale` + `timeZone`; `'use client'` only on the smallest leaf that needs interaction, each one recorded in `VERIFY_LOCAL.md` §4C. Ladder: `references/technical/HYDRATION_FREE_RENDERING.md`; console proof required per `VERIFY_LOCAL.md` §4C.
- **Consumer mapping**: user-facing → UI exists; webhook → provider config; cron → caller in RUNBOOK_LOCAL.md; jobs → worker verified.
- **DB Defense (backend twin of Route Defense)**: A `M06-DB-*` task's `Verify` must prove the schema against a **real database instance**, never against a mock. Three probes, each pasted raw into `Evidence`:
  - **Reversibility**: `migrate up` $\rightarrow$ `migrate down` $\rightarrow$ `migrate up` all succeed.
  - **Idempotency**: running the seeder twice leaves no duplicate rows — report the before/after `COUNT(*)`, not a pass/fail assertion.
  - **Index usage**: `EXPLAIN` on one key query shows the intended index is used.
  A green unit/integration test whose repository layer is stubbed is **not** setup evidence — it is the same fabricated claim as citing unrelated unit tests as UI proof. Test-runner output (vitest, jest, pytest) is evidence only for the level it actually exercises: a mocked repo proves wiring, not schema. If no reachable database exists, state "DB not verified" explicitly rather than claiming completion.
- **Defect Triage Protocol (Bug vs CR Boundary)**:
  - **Bug**: Functionality violates locked `PRD.md` / `FSD.md` / Acceptance Criteria $\rightarrow$ fixed immediately at zero cost.
  - **Change Request (CR)**: Any modification of behavior or additional capability outside locked specs $\rightarrow$ diverted to `change-requests/CR-*.md` with fee & timeline impact; never implemented during sprint.

### Pre-merge AI review callout (original)

> **Pre-merge AI review (log in `AI_REVIEW_LOG.md`)**: review the actual diff against its TODO task and locked acceptance criteria; trace changed files and behavior to source requirement IDs; verify new dependencies/APIs against the selected stack's current official docs; inspect security-sensitive paths changed (auth, input, data access, secrets, external calls); run only the repository's applicable lint/typecheck/test/build commands and record exact output. Classify each finding (blocker / fix now / accepted risk / out of scope); fix blockers and in-scope defects, route scope changes through CR, and record accepted risks with owner/date. Review is a distinct pass from executing the task's `Verify` command.
