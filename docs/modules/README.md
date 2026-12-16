# Lifecycle Modules Catalog (M00 - M13)

Sequential 14-module delivery framework for solo developers, covering initiation, specification, execution, handover, and ongoing operations. Each module file is a compact runbook (inputs → steps → outputs → gate criteria, target ≤~4.5k tokens); extended material lives in `deep-dives/` and is loaded only when a step requires depth.

**Load discipline**: runbook headers list `📖 Optional refs (do NOT preload)`. Load a runbook first and follow its steps; open an optional ref or deep-dive **only** when a step names it. Copy-ready templates (`**Templates to copy**`) are read at execution time, not upfront. Small pieces needed on every run (RICE formula, pre-merge review, research method, feasibility scoring) are inlined in the runbook itself.

---

## Module Index & Quality Gates

| ID | Module Name | Primary Artifacts | Gate Checkpoint | File |
|---|---|---|---|---|
| **M00** | Product Discovery & Strategy | `MARKET_RESEARCH.md`, `COMPETITIVE_LANDSCAPE.md` | Pre-flight validation | [`00_PRODUCT_DISCOVERY_STRATEGY.md`](./00_PRODUCT_DISCOVERY_STRATEGY.md) |
| **M01** | Idea & Feasibility | `IDEA_BRIEF.md` (4D Scoring, 1.0–5.0) | Dimension Floor + scale classifier | [`01_IDEA_FEASIBILITY.md`](./01_IDEA_FEASIBILITY.md) |
| **M02** | Discovery & Scope Definition | `SCOPE_STATEMENT.md` (MoSCoW, RBAC) | Scope Lock | [`02_DISCOVERY_SCOPE.md`](./02_DISCOVERY_SCOPE.md) |
| **M03** | Legal SOW & Charter | `SOW_CONTRACT.md` | **Gate 1: Commercial (DP & SOW)** | [`03_LEGAL_SOW_CHARTER.md`](./03_LEGAL_SOW_CHARTER.md) |
| **M04** | UI/UX Design & Prototyping | `DESIGN.md`, `DESIGN_SPEC.md` | Design Freeze | [`04_UIUX_PROTOTYPING.md`](./04_UIUX_PROTOTYPING.md) ([LITE](./variants/04_UIUX_LITE.md)) |
| **M05** | Architecture & Specifications | `PRD.md` + `FSD.md` (Small: `PROJECT_LITE.md` §5; Medium+ also `docs/governance/ADR.md`; Large/Enterprise add `SYSTEM_DESIGN_DOC.md`, `CAPACITY_PLANNING.md`, `DISASTER_RECOVERY_PLAN.md` via M05B — a playbook section of `SCALE_WORKFLOWS.md`, not a standalone gate) | Tech Spec Sign-off (human; gate-enforced: scale classifier + ≥1 endpoint heading or `N/A`, `Stack Decision LOCKED:` + 8 real answers + `Stack-Locked-by:`, security blueprint, `Module 04 Handoff Strategy`; idempotency/RLS conditional on Intake) | [`05_ARCHITECTURE_SPECS.md`](./05_ARCHITECTURE_SPECS.md) |
| **M06** | Development Execution | 9 AI Harness Files on Medium+ (`AGENTS.md`, `TODO.md`, etc.); 3 files on Small (`AGENTS.md`, `TODO.md`, `DESIGN.md`) | Harness & Smoke Gate | [`06_DEVELOPMENT_EXECUTION.md`](./06_DEVELOPMENT_EXECUTION.md) |
| **M07** | Quality Assurance & SIT | `SIT_WORKBOOK.md`, `SECURITY_AUDIT.md` | Sandbox Integration Pass | [`07_QUALITY_ASSURANCE_SIT.md`](./07_QUALITY_ASSURANCE_SIT.md) |
| **M08** | Data Migration & Seeding | `DATA_MIGRATION_PLAN.md`, `MIGRATION_RECONCILIATION_REPORT.md` | Data Hygiene Sign-off | [`08_DATA_MIGRATION_SEEDING.md`](./08_DATA_MIGRATION_SEEDING.md) |
| **M09** | Client UAT & Sign-off | `UAT_WORKBOOK.md`, `UAT_SIGNOFF_REPORT.md` | **Gate 2: Validation (PIC Sign-off)** | [`09_UAT_CLIENT_SIGNOFF.md`](./09_UAT_CLIENT_SIGNOFF.md) |
| **M10** | Deployment & Go-Live | `DEPLOYMENT_PROTOCOL.md`, `ROLLBACK_PLAN.md` | Production Gate (No Friday) | [`10_DEPLOYMENT_PRODUCTION.md`](./10_DEPLOYMENT_PRODUCTION.md) |
| **M11** | Handover & BAST | `BAST.md`, `HANDOVER_PROTOCOL.md` | **Gate 3: Settlement & Handover** | [`11_HANDOVER_BAST.md`](./11_HANDOVER_BAST.md) |
| **M12** | Warranty & SLA Retainer | `WARRANTY_POLICY.md`, `SLA_RETAINER_CONTRACT.md` | Warranty Transition | [`12_WARRANTY_SLA_RETAINER.md`](./12_WARRANTY_SLA_RETAINER.md) |
| **M13** | Product Operations & Iteration | `METRICS_BASELINE_REPORT.md`, `GROWTH_EXPERIMENTS_BACKLOG.md` | Continuous Iteration | [`13_PRODUCT_OPERATIONS_ITERATION.md`](./13_PRODUCT_OPERATIONS_ITERATION.md) |
| **A00-A04** | Enterprise Advisory Series (Non-Delegable / Advisory) | C4 Model, STRIDE, WBS Phasing, RFP Procurement Pack | Non-Delegable Hard Block (`exit 2`) | [`A00_ENTERPRISE_ADVISORY_SERIES.md`](./A00_ENTERPRISE_ADVISORY_SERIES.md) |

---

## Usage by Scale

- **Small (MVP)**: Intake → `M04-LITE → M05 → [STOP] → M06 (+security) → M09-LITE → [STOP] → M10 → M12-LITE` (`PROJECT_LITE.md`).
- **Solo SaaS**: `M00-lite → M01 → M02 → M04 → M05 → M06 → M07 → M10 → M12 → M13`.
- **Medium (client)**: `M01 → M02 → M03 [GATE] → M04 → M05 → M06 → M07 → M09 [GATE] → M10 → M11 [GATE] → M12`.
- **Large (16–25 P0) & Enterprise (Phased Build, >25 P0 capacity-only)**: Phased `M00 → M13` (Release Waves ≤15 P0/wave on Enterprise Phased Build) via signed `docs/pm/SOLO-CAPACITY-RISK-ACCEPTANCE.md` (`exit 5`) or human-confirmed `Team-Size: 2+` (`Team-Confirmed-By:`, `exit 0`).
- **Enterprise (Non-Delegable — formal assurance / legacy-core at any size)**: ⛔ Advisory only via `A00 → A04` (`exit 2`, no solo coding).
