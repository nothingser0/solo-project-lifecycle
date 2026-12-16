# Solo Software Lifecycle Orchestrator

> **This file is a human-facing overview.** The agent-facing entry point is [`SKILL.md`](../SKILL.md). Quick start: [`QUICKSTART.md`](./QUICKSTART.md) · Role authority: [`AUTHORITY.md`](./AUTHORITY.md) · Folder map: [`WHERE_THINGS_GO.md`](./WHERE_THINGS_GO.md).

Software operational framework for solo developers executing projects from Small (MVP) to Enterprise scale with scope protection, AI automation, and tiered quality gates.

---

## 1. Core Solo Rules

1. **Defensive Scope Management**: any feature addition without formal documentation is unpaid work.
2. **Single PIC Rule**: on Medium+ projects the Client designates one absolute Person in Charge.
3. **Locked Client Dependencies**: release schedules shift automatically with client delays in data/access/approvals.
4. **Uncompromising Gates**:
   - No coding without signed SOW + Down Payment (client work).
   - No production domain pointing without UAT pass.
   - No code/credential handover without 100% final settlement + signed BAST.
5. **Stops are per-gate plus mandatory ask-first stops** (see `SKILL.md` Rule 3): halt at commercial/delivery `[GATE]`s (M03 / M09 / M11 for client work) and Small's two phase stops (after M05, before M10), **and never chain past Core Rule 3 ask-first stops** (Intake, M04 Step 0.5 & Component Showcase, M05 stack lock, M06 TODO review & 1-task-per-turn, M07 SIT approval, M08 data sign-off). Only consecutive non-stop steps chain with artifact summaries.

---

## 2. Project Scale Matrix

| Scale | Boundaries | Specs & Design | QA & UAT | Release |
| :--- | :--- | :--- | :--- | :--- |
| **Small (MVP / Portfolio)** | <4 weeks, 1–5 P0, `auth-only` ok, no financial mutation | `PROJECT_LITE.md` + M04-LITE | Smoke + security checklist small | PaaS deploy, email BAST (client) |
| **Medium (Solo SaaS / Client)** | 1–3 months, 6–15 P0, payments/PII (industry standard) | Modular PRD, Design System, FSD, API contract | SIT, signed PIC UAT | CI/CD, stamped BAST, 60-day warranty |
| **Large (Full Platform)** | 3–6 months, 16–25 P0, multi-system/branch (industry standard) | Formal PRD/FSD, WBS, solo risk acceptance (`Team-Size: 1`) or human-confirmed `Team-Size: 2+` (`Team-Confirmed-By:`) | Full test pyramid, basic pentest | Zero-downtime, 90-day warranty |
| **Enterprise (Phased / Non-Delegable)** | >25 P0 (**Phased Build** in waves ≤15 P0/wave) OR formal assurance/legacy (**Advisory Only**) | Full governance pack (Phased `M00–M13` via risk acceptance / `Team-Confirmed-By:` OR `A00–A04` blueprint) | Third-party pentest, DR drill | Build in Release Waves (capacity-only) OR `A00–A04` Advisory (no solo coding on non-delegable) |

**Warranty**: Small 30d · Medium 60d · Large/Enterprise 90d.

---

## 3. Folder Hygiene (absolute)

- **`docs/pm/`**: initiation, scoping, governance reports (`PROJECT_STATE.md`, `IDEA_BRIEF.md`, `SCOPE_STATEMENT.md`, `BAST.md`, `RUNBOOK_OPS.md`, `WARRANTY_POLICY.md`…).
- **`contracts/`**: signed commercial instruments (`SOW_CONTRACT.md`, `SOW_SMB.md`, `NDA.md`, `CONSULTING_AGREEMENT.md`).
- **`docs/specs/`**: technical specs (`PRD.md`, `FSD.md`, `DESIGN_SPEC.md`, `SITEMAP.md`).
- **Root (`./`)**: ONLY the 9 AI harness files (`AGENTS.md`, `CONTEXT.md`, `ARCHITECTURE.md`, `DESIGN.md`, `CONVENTIONS.md`, `.env.example`, `TODO.md`, `RUNBOOK_LOCAL.md`, `VERIFY_LOCAL.md`), `README.md`, and framework configs. Never planning docs in root.
- **Small path exception**: root harness = `AGENTS.md` + `TODO.md` + `DESIGN.md` only.

---

## 4. Module Index

Modules live in `docs/modules/` — each is a compact runbook (≤~4.5k tokens) with a companion deep-dive in `docs/modules/deep-dives/`.

| # | Module | Gate |
| :--- | :--- | :--- |
| M00 | Product Discovery & Strategy (`00_PRODUCT_DISCOVERY_STRATEGY.md`) | — |
| M01 | Idea & Feasibility (`01_IDEA_FEASIBILITY.md`) | — |
| M02 | Discovery & Scope (`02_DISCOVERY_SCOPE.md`) | — |
| M03 | Legal SOW & Charter (`03_LEGAL_SOW_CHARTER.md`) | **[GATE 1]** Commercial (client) |
| M04 | UI/UX & Prototyping (`04_UIUX_PROTOTYPING.md`, LITE: `variants/04_UIUX_LITE.md`) | — |
| M05 | Architecture & Specs (`05_ARCHITECTURE_SPECS.md`) | — |
| M06 | Development Execution (`06_DEVELOPMENT_EXECUTION.md`) | — |
| M07 | QA & SIT (`07_QUALITY_ASSURANCE_SIT.md`) | — |
| M08 | Data Migration & Seeding (`08_DATA_MIGRATION_SEEDING.md`) | — |
| M09 | Client UAT & Sign-off (`09_UAT_CLIENT_SIGNOFF.md`) | **[GATE 2]** Validation (client) |
| M10 | Deployment & Go-Live (`10_DEPLOYMENT_PRODUCTION.md`) | — |
| M11 | Handover & BAST (`11_HANDOVER_BAST.md`) | **[GATE 3]** Settlement (client) |
| M12 | Warranty & SLA (`12_WARRANTY_SLA_RETAINER.md`) | — |
| M13 | Product Operations (`13_PRODUCT_OPERATIONS_ITERATION.md`) | — |
| A00–A04 | Enterprise Advisory (`A00_ENTERPRISE_ADVISORY_SERIES.md`) | advisory only |

**Progressive loading**: load ONE module file when entering its phase. Never preload all modules. Human-reference catalogs (`docs/INDEX.json`, `references/taxonomy/`) must not be loaded by agents.

---

## 5. Automation & Tooling

- **Gate validation**: `./scripts/gates/validate-gate.sh <MODULE>` (bash; the `.ps1` twin is a thin wrapper that runs from your project directory and needs a real bash — Git for Windows or a WSL distro). Exit codes: `0` pass · `1` fail · `2` HARD BLOCK (non-delegable Enterprise scope or unconfirmed `Team-Size >= 2` / missing risk acceptance) · `3` RETEST (M00's 2.0–4.9% waitlist band — not passed, re-test after one sprint) · `4` PROVISIONAL_PENDING_M00 (M01's M00-research-not-done state — not passed) · `5` CAPACITY OVERRIDE ACCEPTED (`validate-gate.sh` itself: a capacity-only `Large` or `Enterprise (Phased Build)` scope whose artefacts otherwise pass exits 5 under a human-signed risk acceptance; always surfaced, never a clean pass; a real artefact failure still exits 1).
- **Scale classifier**: `./scripts/gates/classify-scale.sh docs/pm/PROJECT_STATE.md` (structured-field parsing).
- **Scaffold**: `./scripts/scaffold/init-project.sh <dir> <scale>` (proportional per scale).
- **Package version check**: `./scripts/verify/check-package-versions.sh <framework>` — see [`PACKAGE_VERSION_AUTO_CHECK.md`](./PACKAGE_VERSION_AUTO_CHECK.md).
- **Integrity suite**: `./scripts/verify/verify-all.sh` (also runs in CI).
- **Evals**: `evals/` — 20 behavioral scenarios (gate stopping, anti-hallucination, classifier, secret sanitization, per-task human verification, anti-yes-man, change fence, design reference & logo craft).
