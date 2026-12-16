# Template Library Catalog

Index of the templates in `templates/`. **Fast-track index with the most-used templates: [`essentials/README.md`](./essentials/README.md)** — start there.

> Loading guidance: copy only the template(s) for the module you are entering. Do not read this catalog wholesale during a project; it is a directory map, not a work list.

---

## Directory Overview

```
templates/
├── 00-pre-sales-enterprise/     RFP responses, enterprise POC evaluation plans
├── 01-discovery-commercial/     Market research, scope statement, SOW contracts, MoSCoW
├── 02-design/                   UI/UX specifications, design tokens, component APIs, sitemaps
├── 02-legal-commercial/         Financial tracking ledger, SMB simplified SOW
├── 03-architecture-specs/       Full PRD, technical FSD, system design docs, project lite
├── 03-governance/               Enterprise governance: ADRs, CAB, RACI, GDPR, SOC2, risk matrices
├── 04-dev-execution/            9 AI harness files, stack templates (Next.js, Laravel, Go, etc.),
│                                examples/TODO_EXAMPLE_POS_RETAIL.md (full worked sprint plan)
├── 05-data-migration/           Data migration plans, reconciliation sheets, lite ETL
├── 06-qa-uat/                   SIT workbooks, security audits, pentest scope, UAT sign-offs
├── 07-release-handover/         Deployment protocols, rollback plans, training plans, BAST
├── 08-maintenance-ops/          SLA retainer contracts, warranty policies, incident response
├── 09-product-growth/           Event taxonomies, analytics plans, A/B testing, dashboards
├── by-use-case/                 Fast-track task guides (MVP, client commercial, legal-vault example)
├── essentials/                  Fast-track index + LITE bodies for the Small path
└── ui/                          UI runtime assets (motion tokens, scroll-scrub engine, standalone viewer)
```

## Per-directory quick map

| Directory | Use when entering | Highlights |
| :--- | :--- | :--- |
| `00-pre-sales-enterprise/` | Enterprise pre-engagement | `RFP_RESPONSE_TEMPLATE.md`, `POC_PLAN_TEMPLATE.md`, `CONSULTING_AGREEMENT_TEMPLATE.md`, `WBS_PHASING_TEMPLATE.md` |
| `01-discovery-commercial/` | M00–M02 | `M00_LITE_TEMPLATE.md`, `IDEA_BRIEF_TEMPLATE.md`, `SCOPE_STATEMENT_TEMPLATE.md`, `USE_CASE_SPECIFICATION_TEMPLATE.md`, `MEETING_NOTES_TEMPLATE.md`, `SOW_CONTRACT_CONSOLIDATED_TEMPLATE.md`, `MARKET_RESEARCH_TEMPLATE.md` |
| `02-design/` | M04 | `DESIGN_MD_TEMPLATE.md`, `DESIGN_SPEC_TEMPLATE.md`, `SITEMAP_TEMPLATE.md`, `COMPONENT_REQUIREMENTS_TEMPLATE.md`, `LOGO_DESIGN_BRIEF_TEMPLATE.md`, `references/prototype-output/examples/` (Golden Component Showcase, Public Landing & Workspace); LITE bodies in `essentials/` |
| `02-legal-commercial/` | M03 (small client) | `SOW_SMB.md`, `NDA_TEMPLATE.md`, `CHANGE_REQUEST_TEMPLATE.md` |
| `03-architecture-specs/` | M05 | `PROJECT_LITE_TEMPLATE.md`, `PRD_FINAL_TEMPLATE.md`, `FSD_TECHNICAL_TEMPLATE.md`; Large/Enterprise only via `references/playbooks/SCALE_WORKFLOWS.md` M05B: `SYSTEM_DESIGN_DOC_TEMPLATE.md`, `CAPACITY_PLANNING_TEMPLATE.md`, `DISASTER_RECOVERY_PLAN_TEMPLATE.md` |
| `03-governance/` | Enterprise / Large | ADR, RACI, CAB, SOC2/ISO, data policies, `DATA_PROTECTION_ADDENDUM.md` (UU PDP DPA, M03); `DECISION_LOG_TEMPLATE.md` (cross-phase decision ledger, any scale) |
| `04-dev-execution/` | M06 | 9 harness files (AGENTS/CONTEXT/ARCHITECTURE/DESIGN/CONVENTIONS/TODO/RUNBOOK_LOCAL/VERIFY_LOCAL/.env.example), per-stack AGENTS/CONVENTIONS, `examples/` worked sprint plan |
| `05-data-migration/` | M08 | `DATA_MIGRATION_PLAN_TEMPLATE.md`, `DATA_MIGRATION_LITE.md`, `RECONCILIATION_REPORT_TEMPLATE.md` |
| `06-qa-uat/` | M07/M09 | `SIT_WORKBOOK_TEMPLATE.md`, `SECURITY_CHECKLIST_SMALL.md`, `UAT_SIGNOFF_SMALL.md`, `UAT_WORKBOOK_TEMPLATE.md` |
| `07-release-handover/` | M10/M11 | `DEPLOYMENT_PROTOCOL_TEMPLATE.md`, `ROLLBACK_PLAN_TEMPLATE.md`, `GO_LIVE_REPORT_TEMPLATE.md`, `BAST_TEMPLATE.md`, `HANDOVER_PROTOCOL_TEMPLATE.md` |
| `08-maintenance-ops/` | M11/M12 | `WARRANTY_POLICY_TEMPLATE.md`, `SLA_RETAINER_CONTRACT_TEMPLATE.md`, `RUNBOOK_OPS.md`, `INCIDENT_RESPONSE_TEMPLATE.md`, `PROJECT_CLOSURE_REPORT_TEMPLATE.md` (client-facing, M11), `PROJECT_RETROSPECTIVE_TEMPLATE.md` (internal, M11) |
| `09-product-growth/` | M13 | `METRICS_BASELINE_REPORT_TEMPLATE.md`, `GROWTH_EXPERIMENTS_BACKLOG_TEMPLATE.md`, `AB_TEST_REPORT_TEMPLATE.md` |
| `by-use-case/` | — | Index READMEs per workflow + `examples/legal-vault/` worked example |
| `essentials/` | Small path | `INTAKE_GATE.md`, `PROJECT_STATE_TEMPLATE.md`, `LITE_*.md` bodies, fast-track index |
| `ui/` | M04/M06/M07 | [motion-tokens.css](./ui/motion-tokens.css), [glass-and-elevation.css](./ui/glass-and-elevation.css), [charts-core.tsx](./ui/charts-core.tsx), [charts.css](./ui/charts.css), [component-stress-harness.tsx](./ui/component-stress-harness.tsx), [interactive-html-demo.tsx](./ui/interactive-html-demo.tsx), [proposal-deck-starter.html](./ui/proposal-deck-starter.html), [scroll-scrub-engine.js](./ui/scroll-scrub-engine.js), [scroll-world-index.html](./ui/scroll-world-index.html), [app-shell.html](./ui/app-shell.html), [auth-card.html](./ui/auth-card.html), [bento-grid.html](./ui/bento-grid.html), [checkout-qris.html](./ui/checkout-qris.html), [command-palette.html](./ui/command-palette.html), [data-table-filter.html](./ui/data-table-filter.html), [pricing-matrix.html](./ui/pricing-matrix.html), [toast-dialog.html](./ui/toast-dialog.html) |

## Full Inventory (secondary & specialist templates)

The quick map above lists only the most-used templates. Everything else lives here so you never have to `ls` or guess. Copy on demand — do not read this table wholesale.

| Directory | Secondary / specialist templates |
| :--- | :--- |
| `01-discovery-commercial/` | `B2B_COLD_OUTREACH_PLAYBOOK.md`, `BACKLOG_TEMPLATE.md`, `BUSINESS_PROCESS_FLOW_TEMPLATE.md`, `COMMUNICATION_PLAN_TEMPLATE.md`, `COMPETITIVE_ALTERNATIVE_PAGE_TEMPLATE.md`, `COMPETITIVE_LANDSCAPE_TEMPLATE.md`, `INTERVIEW_GUIDE_TEMPLATE.md`, `PROBLEM_FRAMING_CANVAS_TEMPLATE.md`, `PRODUCT_STRATEGY_TEMPLATE.md`, `MOSCOW_MATRIX.md`, `REQUIREMENT_MATRIX_TEMPLATE.md`, `REQUIREMENTS_AMBIGUITY_CHECKLIST.md`, `RISK_REGISTER_TEMPLATE.md`, `SOLO_SAAS_CHARTER_TEMPLATE.md`, `STAKEHOLDER_MAP_TEMPLATE.md`, `USER_RESEARCH_REPORT_TEMPLATE.md`, `VERIFICATION_PLAN_TEMPLATE.md`, `WORKING_BACKWARDS_PR_FAQ_TEMPLATE.md`; requirement-type registers: `BUSINESS_RULES_REGISTER_TEMPLATE.md`, `ASSUMPTIONS_CONSTRAINTS_TEMPLATE.md`, `REQUIREMENTS_REGISTER_TEMPLATE.md`; brand layer: `BRAND_POSITIONING_BRIEF_TEMPLATE.md`, `BRAND_NAMING_WORKSHEET_TEMPLATE.md`, `BRAND_MESSAGING_HIERARCHY.md` |
| `02-design/` | `AB_TEST_HYPOTHESIS_TEMPLATE.md`, `COMPONENT_API_SPEC_TEMPLATE.md`, `DESIGN_SYSTEM_AUDIT_TEMPLATE.md`, `DESIGN_TOKENS_SPEC_TEMPLATE.md`, `SCENARIOS_WF_TEMPLATE.md`, `SCREEN_PROMPT_TEMPLATE.md`, `USABILITY_TEST_PLAN_TEMPLATE.md`, `02-design/references/inspiration-template/NOTES_TEMPLATE.md`, `02-design/references/prototype-output/`, `STATE_COPY_TEMPLATE.md` |
| `02-legal-commercial/` | `CONTRACT_REVIEW_TEMPLATE.md`, `FINANCIAL_TRACKING.md` |
| `03-architecture-specs/` | `ARCHITECTURE_DEBT_AND_DRIFT_REGISTER_TEMPLATE.md`, `CAPACITY_PLANNING_TEMPLATE.md`, `CODE_REVIEW_PATTERN_CHECKLIST_TEMPLATE.md`, `DATABASE_SCHEMA_TEMPLATE.md`, `DESIGN_PATTERN_DECISION_TREE_TEMPLATE.md`, `DISASTER_RECOVERY_PLAN_TEMPLATE.md`, `ENTERPRISE_ARCHITECTURE_BLUEPRINT_TEMPLATE.md`, `THREAT_MODEL_STRIDE_TEMPLATE.md` |
| `03-governance/` | `AUDIT_TRAIL_REQUIREMENTS.md`, `COMMUNICATION_PLAN.md`, `DATA_PROTECTION_ADDENDUM.md`, `DATA_CLASSIFICATION_POLICY.md`, `DATA_RETENTION_POLICY.md`, `GDPR_COMPLIANCE_CHECKLIST.md`, `GOVERNANCE_HANDOVER_PACK_TEMPLATE.md`, `INCIDENT_RESPONSE_PLAN.md`, `RACI_MATRIX.md`, `SOC2_ISO27001_COMPLIANCE.md`, `STAKEHOLDER_REGISTER.md`, `ADR_TEMPLATE.md`, `RISK_ASSESSMENT_MATRIX.md`, `VENDOR_COMPARISON_MATRIX.md`, `VENDOR_PROCUREMENT_SCHEDULE_TEMPLATE.md` |
| `04-dev-execution/` | `AGENTS_TEMPLATE.md`, `ARCHITECTURE_TEMPLATE.md`, `CONTEXT_TEMPLATE.md`, `CONVENTIONS_TEMPLATE.md`, `DEVELOPMENT_PROGRESS_TRACKER.md`, `ENV_EXAMPLE_TEMPLATE.md`, `TODO_TEMPLATE.md`, `RUNBOOK_LOCAL_TEMPLATE.md`, `VERIFY_LOCAL_TEMPLATE.md`, `AI_CODE_REVIEW_CHECKLIST_TEMPLATE.md`, `AI_PROMPT_LIBRARY_TEMPLATE.md`, `API_DOCUMENTATION_GUIDE.md`, `IAC_GUIDE.md`, `LEARNINGS_TEMPLATE.md`, `PERFORMANCE_PROFILING_GUIDE.md`, `RELEASE_WORKFLOW.md`, `SEED_DATA_TEMPLATE.md`, `PROJECT_CI_TEMPLATE.yml`, `eslint.ai-slop.config.mjs`, `ruff.ai-slop.toml`, `golangci.ai-slop.yml`, `semgrep-ai-slop.yml`, `TODO_VERIFICATION_SCRIPT.sh`, `scripts/` (`check-dependencies.sh`, `smoke-test-routes.sh`, `smoke-test-routes.ps1`), `checklists/` (`BACKEND_CHECKLIST.md`, `FRONTEND_CHECKLIST.md`, `INTEGRATION_CHECKLIST.md`), per-stack `AGENTS.md`/`ARCHITECTURE.md`/`CONVENTIONS.md`/`ENV_EXAMPLE.md`/`.env.example` |
| `06-qa-uat/` | `BUG_REPORT.md`, `BUG_TRIAGE_MATRIX.md`, `DEMO_FEEDBACK_FORM.md`, `DEMO_SCRIPT.md`, `FEEDBACK_MATRIX.md`, `PENTEST_SCOPE_TEMPLATE.md`, `SECURITY_AUDIT_TEMPLATE.md`, `UAT_SIGNOFF_TEMPLATE.md`, `UAT_TRAINING_SCRIPT.md`, `UAT_WORKBOOK_SMALL.md`, `POLISH_AUDIT_TEMPLATE.md`, `ACCESSIBILITY_AUDIT_TEMPLATE.md`, `METADATA_AND_SEO_AUDIT_TEMPLATE.md`, `fixtures/` (`midtrans-webhook-settlement.json`, `xendit-webhook-paid.json`, `test-webhook.sh`) |
| `07-release-handover/` | `BAST_EMAIL_SMALL.md`, `CHANGELOG_TEMPLATE.md`, `CI_CD_WORKFLOW_TEMPLATE.md`, `CREDENTIALS_VAULT.md`, `RELEASE_APPROVAL_CHECKLIST.md`, `TRAINING_PLAN.md`, `USER_MANUAL_TEMPLATE.md` |
| `08-maintenance-ops/` | `BACKUP_RESTORE_PROCEDURES.md`, `CAPACITY_PLANNING_GUIDE.md`, `SLA_SLO_DEFINITIONS.md`, `WARRANTY_POLICY_SMALL.md` |
| `09-product-growth/` | `ANALYTICS_IMPLEMENTATION_PLAN_TEMPLATE.md`, `CHURN_PREVENTION_PLAYBOOK.md`, `DASHBOARD_SPEC_TEMPLATE.md`, `EVENT_TAXONOMY_TEMPLATE.md`, `FEATURE_SUNSET_CHECKLIST.md`, `ONBOARDING_ACTIVATION_PLAYBOOK.md`, `PRODUCT_HEALTH_DASHBOARD_TEMPLATE.md`, `SAAS_PRICING_MONETIZATION_GUIDE.md` |
| `essentials/` | `INTAKE_GATE.md`, `PROJECT_STATE_TEMPLATE.md`, `SOLO_CAPACITY_RISK_ACCEPTANCE.md`, `LITE_COMPONENT_REQUIREMENTS_TEMPLATE.md`, `LITE_DESIGN_SPEC_TEMPLATE.md`, `LITE_NOTES_TEMPLATE.md`, `LITE_SITEMAP_TEMPLATE.md` |
| `00-pre-sales-enterprise/` | `RFP_RESPONSE_TEMPLATE.md`, `POC_PLAN_TEMPLATE.md`, `CONSULTING_AGREEMENT_TEMPLATE.md`, `WBS_PHASING_TEMPLATE.md` |

For a machine-readable inventory, see `docs/INDEX.json` (human reference only — **never load it into agent context**; it is large and adds no execution value).
