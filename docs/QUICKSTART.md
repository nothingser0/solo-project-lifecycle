# Quick Start MVP Guide (<4 Weeks)

> **Target**: Solo developers building simple MVPs (1-5 P0 features max, < Rp 20 million (~$1,250), < 4 weeks)  
> **Philosophy**: Ship working software fast, skip documentation overhead

---

## ⚠️ CRITICAL: Project Directory Setup

**Project initialization workflow**: Create project folder, initialize git, then generate docs.

> **Where does a given file go?** `docs/WHERE_THINGS_GO.md` — one page, 11 project folders + the project root, three deciding questions. Read it before writing a document into a folder you picked yourself.

```bash
# Step 1: Create project directory
mkdir ~/projects/my-mvp-app
cd ~/projects/my-mvp-app

# Step 2: Initialize git
git init

# Step 3: Generate specifications & planning docs
# Framework generates (full map: docs/WHERE_THINGS_GO.md):
#   - ./AGENTS.md        (Live root harness active from Day 1; upgraded with locked stack rules in M06)
#   - ./DESIGN.md        (Added directly at project root during M04-LITE)
#   - ./TODO.md          (Added directly at project root during M06 STEP 5; Small = 3 root harness files, Medium+ = 9)
#   - docs/pm/           (PM documents: state, scope, plans, reports)
#   - docs/specs/        (PRD, FSD, SITEMAP, DESIGN_SPEC - the build contract)
#   - docs/design/       (inspiration/, screens/<role>/, shared/)
#   - docs/qa/           (UAT_SIGNOFF_SMALL.md, SECURITY_CHECKLIST_SMALL.md)
#   - contracts/         (only for client delivery)

# Step 4: Safe scaffold in M06 (never clobber ./AGENTS.md, ./DESIGN.md, or docs/)
# Run framework CLI into a temporary _scaffold/ folder, merge into ./ without overwriting existing root harness files, then remove _scaffold/:
#   npx create-next-app@latest _scaffold --typescript --tailwind --app
#   # Merge _scaffold/* (excluding boilerplate AGENTS.md) into ./ then rm -rf _scaffold/
#   # Upgrade ./AGENTS.md with templates/04-dev-execution/<stack>/AGENTS.md and generate ./TODO.md
ls -1 | grep -E '^(AGENTS|TODO|DESIGN)\.md$'
```

**Why live root harness + `_scaffold/` merge?**
- AI coding agents automatically load `./AGENTS.md` and `./DESIGN.md` from project root during M00–M05 planning & prototyping (no dead staging folder)
- Framework CLIs (`create-next-app`, `laravel new`, `create-expo-app`) run cleanly inside `_scaffold/` even when `docs/` and `./AGENTS.md` already exist
- Merging `_scaffold/` into `./` without overwriting existing root harness files preserves all rules and prevents duplicate-path drift

---

## When to Use This Guide

✅ **Use this if**:
- MVP / proof-of-concept (< 4 weeks timeline)
- 1-3 core features only
- Solo founder (you are owner & developer)
- Budget < Rp 20 million (~$1,250)
- Tech stack familiar (no learning curve)

❌ **Don't use this if**:
- Client project (requires formal contract → use full framework)
- Team > 1 developer
- Budget > Rp 50 million (~$3,150)
- Compliance required (banking, healthcare, government)
- >3 months timeline

---

## The Small-Path MVP Flow (Skip the Heavy Modules)

This guide follows the canonical **Small path** (same as `SKILL.md` and `SCALE_WORKFLOWS.md`):

```
Intake → M04-LITE → M05 → [STOP] → M06 (+security) → M09-LITE → [STOP] → M10 → M12-LITE
```

Duration: **<4 weeks**. The two phase `[STOP]`s (after M05, before M10) sit alongside the Core Rule 3 ask-first stops (Intake, M04 Step 0.5 & Component Showcase, M05 stack lock, M06 TODO review & 1-task-per-turn).

```
Week 1: Idea → Specs (2 days)
Week 2-3: Build (10 days)
Week 4: Deploy (2 days)
```

### Skip These Modules
- ❌ M00 (Market Research) → Validate AFTER launch
- ❌ M01 (Feasibility) → Just build it *(the 4D brief is waived; the solo-capacity/High-Water-Mark classifier still runs, so a `Scale: small` claim must match your Intake answers)*
- ❌ M02 (Scope) → Keep it in your head or 1-page doc
- ❌ M03 (Legal/SOW) → No client = no contract
- ❌ Full DESIGN.md exhaustive spec → Use compact `M04-LITE` (`docs/modules/variants/04_UIUX_LITE.md`: human reference in `docs/design/inspiration/` + SVG logo/favicon + compact `DESIGN.md`, `SITEMAP.md`, `COMPONENT_REQUIREMENTS.md`, `DESIGN_SPEC.md`, and interactive HTML screens for key flows)
- ⛔ **Not skippable at any scale**: place ≥1 design reference in `docs/design/inspiration/` **before** M04-LITE produces anything visual (logo, SITEMAP, components, `DESIGN.md`). No human reference → the agent stops and asks; it never invents one.
- ❌ Full architecture topology (M05 STEP 3-4) → Single server is fine
- ❌ Analytics instrumentation → Add post-launch (M13)
- ❌ M07 (QA/SIT) → Manual testing only
- ❌ M08 (Data Migration) → No legacy data
- ❌ M09 full (UAT) → light M09-LITE: 1 recorded tester (self-tester for solo)
- ❌ M11 (BAST & Handover) → No external client handover
- ❌ M13 (Operations & Growth) → Defer to post-launch

### Do These Only (Small-path modules)
- ✅ Intake (9 fields — 6 core + 3 escalation → `docs/pm/PROJECT_STATE.md`; mandatory at every scale)
- ✅ M04-LITE (UI/UX) → 1 day design (`docs/modules/variants/04_UIUX_LITE.md`) — starts only after the human's reference lands in `docs/design/inspiration/`
- ✅ M05 (Architecture) → 1 day specs (Section 5 of `PROJECT_LITE.md`: stack lock + DDL + API list + security blueprint + Module 04 handoff), then the **human** writes the sign-off in Section 6 — the gate rejects placeholder answers and blank sign-off rows, and an AI agent may never sign
- ✅ M06 (Development + security checklist) → 10 days coding
- ✅ M09-LITE (1 recorded tester in `docs/qa/UAT_SIGNOFF_SMALL.md`; self-tester for solo)
- ✅ M10 (Deployment) → 1 day launch
- ✅ M12-LITE (Ops) → Self-maintain via `docs/pm/RUNBOOK_OPS.md` (copied from `templates/08-maintenance-ops/RUNBOOK_OPS.md`)

> 💡 **For Solo SaaS with Multiple Features (6-15 P0)**:
> Do NOT skip market validation completely. Use the **Solo SaaS Path** defined in `SKILL.md`:
> `M00-lite → M01 → M02 → M04 → M05 → M06 → M07 → M10 → M12 → M13`
> (Validates demand with 5 user interviews and waitlist test via `templates/01-discovery-commercial/M00_LITE_TEMPLATE.md`).

---

## Day-by-Day Execution

### Day 1: Intake & Specs (4 hours)

**Output**:
1. `docs/pm/PROJECT_STATE.md` (9 Intake fields — mandatory at every scale; stop and confirm before drafting specs)
2. `./PROJECT_LITE.md` (core specs: Problem, Solution, 1–5 P0 features, Stack Lock with 8 answers + human `Stack-Locked-by:`, DDL, API list, security blueprint, Module 04 handoff, and human Section 6 sign-off)

**Agent workflow**:
```bash
# Read templates from skill repo, write to user's project directory
# 1. Intake: copy templates/essentials/INTAKE_GATE.md -> docs/pm/PROJECT_STATE.md (ask 9 fields, END TURN)
# 2. Specs:  copy templates/03-architecture-specs/PROJECT_LITE_TEMPLATE.md -> ./PROJECT_LITE.md
# 3. Fill sections:
#    1. Problem (3 sentences)
#    2. Solution & scope (1-5 P0 features max)
#    3. Tech stack (ask 8 M05 questions -> human locks stack)
#    4. Database schema (3-5 tables max) + API list + security blueprint
```

**MVP Problem Statement** (3 sentences):
```markdown
## Problem
[WHO] has problem [WHAT] because [WHY].
Currently they solve it by [CURRENT_SOLUTION].
This costs them [TIME/MONEY/FRUSTRATION].
```

**MVP Solution** (5 bullets max):
```markdown
## Solution
- Feature 1: [verb + noun + outcome]
- Feature 2: [verb + noun + outcome]
- Feature 3: [verb + noun + outcome]
- Non-feature: We will NOT build [scope boundary]
- Success metric: [1 number you track]
```

**Tech Stack Decision** (pick one row):
```markdown
| Stack | Best For | Setup Time |
|-------|----------|------------|
| Next.js 15 + Supabase | Web app, rapid prototyping | 1 hour |
| Laravel 11 + MySQL | CRUD-heavy, familiar with PHP | 2 hours |
| Django + PostgreSQL | Data-heavy, admin panel needed | 2 hours |
| Vite + Firebase | Frontend-only, no backend logic | 30 min |
```

**Database Schema** (SQL DDL only, 3-5 tables max):
```sql
-- Example: Todo App MVP
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE todos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  title VARCHAR(255) NOT NULL,
  completed BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Max 5 tables for MVP. More = not MVP.
```

---

### Day 2: Design — M04-LITE (4 hours)

**Prerequisite (BLOCKER)**: Human places ≥1 design reference in `docs/design/inspiration/` before any design file is generated (`docs/modules/variants/04_UIUX_LITE.md`).

**Outputs** (saved under `docs/design/`, `docs/specs/`, and project root `./DESIGN.md`):
- `docs/design/inspiration/notes.md` (Visual DNA analysis citing the human reference)
- `docs/design/brand/logo.svg` & `docs/design/brand/favicon.svg` (crisp vector SVG)
- `./DESIGN.md` (concrete token scale with `px` units — live at project root)
- `docs/specs/SITEMAP.md`, `docs/specs/COMPONENT_REQUIREMENTS.md`, `docs/specs/DESIGN_SPEC.md` (with human Design Freeze sign-off)
- `docs/design/components/index.html` & key interactive HTML screens in `docs/design/screens/<role>/`

**Agent workflow**:
```bash
# Follow docs/modules/variants/04_UIUX_LITE.md step-by-step:
# 1. Wait for human reference in docs/design/inspiration/
# 2. Extract Visual DNA into docs/design/inspiration/notes.md + ./DESIGN.md
# 3. Generate SVG logo + favicon, Component Showcase, and key HTML screens
# 4. Obtain human Design Freeze sign-off before entering M05 / M06
```

**MVP Design Tokens** (15 min):
```markdown
## Colors
- Primary: Zinc-900 (dark mode: Zinc-50)
- Accent: Blue-600
- Error: Red-600
- Success: Green-600

## Typography
- Font: Inter (system fallback: sans-serif)
- Scale: text-sm, text-base, text-lg, text-xl

## Spacing
- Base: 4px (Tailwind default)
- Scale: 2, 4, 8, 16, 24, 32, 48

## Components
- Use shadcn/ui Button, Input, Card, Badge
- NO custom components for MVP
```

**Skip**:
- ❌ Heavy Figma production decks (build lightweight interactive HTML screens directly in `docs/design/screens/`)
- ❌ Elaborate brand books (a clean monogram SVG in `docs/design/brand/logo.svg` + `favicon.svg` is enough — after human reference Step 0.5)
- ❌ Custom illustrations (use semantic Lucide/Heroicons SVGs — never unicode emoji in shipped UI)
- ❌ Exhaustive secondary edge screens beyond the 1–5 P0 core journeys

---

### Day 3-12: Build (10 days @ 8 hours/day)

**Pre-build setup**:

1. **Safe scaffold via `_scaffold/`** (Day 3 morning — preserves `./AGENTS.md`, `./DESIGN.md`, `docs/`):
   ```bash
   # Next.js
   npx create-next-app@latest _scaffold --typescript --tailwind --app

   # Laravel
   composer create-project laravel/laravel _scaffold

   # Django
   mkdir _scaffold && django-admin startproject myproject _scaffold
   ```
   Move `_scaffold/` contents (including dotfiles like `.gitignore`, excluding any boilerplate `AGENTS.md`) into `./` without overwriting `./AGENTS.md`, `./DESIGN.md`, `./PROJECT_LITE.md`, or `docs/`, then `rm -rf _scaffold/`.

2. **Upgrade & complete root harness (Small = 3 files; Medium+ = 9 files)**:
   ```bash
   # 1. Upgrade ./AGENTS.md with templates/04-dev-execution/<stack>/AGENTS.md (replacing generic M00 phase rules)
   # 2. Keep ./DESIGN.md untouched (authored in M04-LITE)
   # 3. Generate ./TODO.md from templates/04-dev-execution/TODO_TEMPLATE.md (Medium+ also adds CONTEXT.md, ARCHITECTURE.md, CONVENTIONS.md, .env.example, RUNBOOK_LOCAL.md, VERIFY_LOCAL.md)
   ```

3. **Verify harness installed (Small)**:
   ```bash
   ls -1 | grep -E '^(AGENTS|TODO|DESIGN)\.md$'
   # Expected: 3 files total on Small (Medium+ expects 9 files including .env.example)
   ```

**Week 1 (Day 3-7): Backend + Auth**
- Day 3: Scaffold + harness deployment + DB migrations
- Day 4: Auth (register, login, logout)
- Day 5-7: Core feature 1 (CRUD endpoints)

**Week 2 (Day 8-12): Frontend + Integration**
- Day 8-9: Core feature 1 (UI)
- Day 10: Core feature 2 (backend + frontend)
- Day 11: Core feature 3 (backend + frontend)
- Day 12: Polish + manual testing

**Development Checklist** (atomic tasks):
```markdown
Backend (5 days):
- [ ] Scaffold project (npx create-next-app / composer create-project)
- [ ] Setup DB connection + migrations
- [ ] Auth: POST /api/auth/register (hash password Argon2)
- [ ] Auth: POST /api/auth/login (return HttpOnly cookie)
- [ ] Auth: POST /api/auth/logout
- [ ] Auth: GET /api/auth/me (current user)
- [ ] Feature 1: GET /api/[resource] (list with pagination)
- [ ] Feature 1: POST /api/[resource] (create with Zod validation)
- [ ] Feature 1: PATCH /api/[resource]/:id (update)
- [ ] Feature 1: DELETE /api/[resource]/:id (soft delete)

Frontend (5 days):
- [ ] Layout: Header + Sidebar (collapsible)
- [ ] Auth: Login page (/login)
- [ ] Auth: Register page (/register)
- [ ] Dashboard: Landing page after login
- [ ] Feature 1: List page (table with search + pagination)
- [ ] Feature 1: Create form (modal or dedicated page)
- [ ] Feature 1: Edit form
- [ ] Feature 1: Delete confirmation dialog
- [ ] Feature 2 & 3: Repeat CRUD pattern
- [ ] Error handling: Toast notifications (Sonner)

Testing (1 day):
- [ ] Smoke test: Register → Login → Create → Edit → Delete
- [ ] Test on Chrome + Safari
- [ ] Test on desktop + mobile viewport
```

**MVP Engineering Rules**:
1. **No premature abstractions**: Keep modules flat and readable; refactor only after traction
2. **Focused verification**: Run typecheck, build, and real HTTP/DB probes per task (`M06` 1-task-per-turn); defer exhaustive E2E suites until post-launch
3. **No premature optimization**: Avoid caching layers or microservices before real bottlenecks appear
4. **Design tokens still apply**: Use `DESIGN.md` tokens and Tailwind classes — no arbitrary inline styles, no `: any`, no `console.log`, no `window.alert`/`confirm`, no broken P0 flows
5. **Security baseline stays non-negotiable**: Hash passwords (Argon2/bcrypt), enforce server-side authorization checks, validate inputs (Zod), and complete `docs/qa/SECURITY_CHECKLIST_SMALL.md`

---

### Day 13-14: Deploy (2 days)

**Day 13: Staging & Production Deploy (`HUMAN-ONLY` — AI agents never run deploy commands)**
```bash
# HUMAN-ONLY: run from your own terminal after M09-LITE sign-off
# Next.js → Vercel (5 min)
vercel --prod

# Laravel → Laravel Forge or DigitalOcean (2 hours)
# Django → Railway or Render (30 min)

# Configure:
- [ ] Environment variables (.env)
- [ ] Database (PostgreSQL/MySQL)
- [ ] Domain (optional, use [project].vercel.app for MVP)
```

**Day 14: Production Launch**
```bash
# Pre-launch checklist (30 min):
- [ ] HTTPS enabled (auto via Vercel/Railway)
- [ ] Signup works end-to-end
- [ ] Core feature 1 works
- [ ] Core feature 2 works
- [ ] Core feature 3 works
- [ ] Error tracking (Sentry free tier)

# Launch:
- [ ] Share link with 5 beta users
- [ ] Monitor errors via Sentry
- [ ] Fix critical bugs within 24 hours
```

---

## MVP Don'ts (Common Traps)

❌ **Don't**:
1. Build admin panel (use database GUI tool)
2. Build user settings page (hardcode defaults)
3. Build email verification (skip for MVP, add later)
4. Build password reset (users can re-register)
5. Build complex multi-tier RBAC matrices (keep it to single user role or basic `user`/`admin` separation with real ownership checks — never make every user an admin)
6. Build notifications (email users manually)
7. Build export CSV (users can screenshot)
8. Build dark mode (pick one, usually light)
9. Build mobile app (PWA is enough)
10. Build API documentation (you're the only user)

✅ **Do instead**:
- Focus on 1 core workflow end-to-end
- Launch in 2-4 weeks
- Get 10 users using it
- Iterate based on real feedback

---

## Post-Launch (Week 5+)

**When MVP proves traction** (>10 active users, >50% retention):
1. Read full framework `docs/README.md`
2. Add proper monitoring + analytics (M13)
3. Write tests for critical paths (M07)
4. Refactor code (remove copy-paste)
5. Add admin panel
6. Scale infrastructure (M13 scaling signals)

**When MVP fails** (<5 users, <20% retention):
- Pivot or kill
- Don't waste time polishing a product nobody wants
- Total time wasted: 2-4 weeks (acceptable)

---

## MVP Success Metrics

Track 1 number only:
- **SaaS**: Weekly Active Users (WAU)
- **Marketplace**: Transactions per week
- **Content**: Daily content submissions
- **Community**: Daily messages sent

If number grows week-over-week → MVP working → invest more.  
If number flat/declining → MVP failing → pivot or stop.

---

## Templates You Actually Need

**Agent workflow**: Read templates from skill repo `templates/` directory, write to user's project working directory:

```bash
# Agent instructions (not shell commands):
# 1. Core specs - Read from skill, write to user project root
#    Source: skill://solo-project-lifecycle/templates/03-architecture-specs/PROJECT_LITE_TEMPLATE.md
#    Target: ./PROJECT_LITE.md

# 2. Design tokens - Read from skill, write directly to project root
#    Source: skill://solo-project-lifecycle/templates/02-design/DESIGN_MD_TEMPLATE.md
#    Target: ./DESIGN.md

# 3. Deployment checklist - Read from skill, write to docs/pm/
#    Source: skill://solo-project-lifecycle/templates/07-release-handover/DEPLOYMENT_PROTOCOL_TEMPLATE.md
#    Target: docs/pm/DEPLOYMENT_PROTOCOL.md

# 4. Ops runbook (M12-LITE) - Read from skill, write to docs/pm/
#    Source: skill://solo-project-lifecycle/templates/08-maintenance-ops/RUNBOOK_OPS.md
#    Target: docs/pm/RUNBOOK_OPS.md
```

Total documentation: 3 files, <5 pages.  
Total time on docs: 4 hours.  
Time saved: 32 hours (vs full framework).

---

## When to Upgrade to Full Framework

Upgrade when:
- ✅ MVP has >50 active users
- ✅ Raising funding or signing first client
- ✅ Hiring second developer (need proper docs)
- ✅ Compliance required (banking, healthcare)
- ✅ Scope reaches **6+ P0 features**, adds payment webhooks / sensitive PII, or requires client contract gates (High-Water Mark upgrades to **Medium / Solo SaaS**)

Then read:
- `docs/modules/02_DISCOVERY_SCOPE.md` (scope protection)
- `docs/modules/03_LEGAL_SOW_CHARTER.md` (contracts)
- `docs/modules/05_ARCHITECTURE_SPECS.md` section 6 (scaling & infrastructure)
- `docs/modules/07_QUALITY_ASSURANCE_SIT.md` (testing)

---

## FAQ

**Q: Can I skip design entirely?**  
A: No. Spend 4 hours on `./DESIGN.md` (tokens live at project root). Ugly UI = 0 users.

**Q: Can I use WordPress/Bubble/Webflow?**  
A: Yes if truly no-code. But if you write ANY custom code, use proper framework (Next.js/Laravel).

**Q: Should I buy domain + hosting first?**  
A: No. Use free tier (Vercel/Railway/Supabase). Buy domain only after 10 users.

**Q: What if I need payments?**  
A: Adding a payment gateway / financial webhooks triggers the **High-Water Mark** rule — reclassify from Small to **Solo SaaS** or **Client (Medium)** (`SKILL.md`). Use hosted checkout (Stripe Checkout / Midtrans Snap / Xendit Invoice) instead of custom card forms.

**Q: What if I need authentication?**  
A: Supabase Auth or NextAuth. Don't build custom auth for MVP.

**Q: My MVP is taking >4 weeks. What's wrong?**  
A: You're building too many features. Cut scope to 3 max. If still >4 weeks, your tech stack too slow (switch to Next.js + Supabase).

---

**Remember**: MVP = Minimum **Viable** Product, not Minimum **Valuable** Product.  
Viable = works end-to-end, users can complete 1 core workflow.  
Polish, features, scale = post-launch.

**Ship in under 4 weeks or don't ship at all.**
