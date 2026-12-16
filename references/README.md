# References Library Catalog

Comprehensive index of the engineering guides, checklists, playbooks, stack quickstarts and pre-sales references in the `references/` directory — **across 13 directories, this index included**. See [`docs/INDEX.json`](../docs/INDEX.json) for the authoritative machine-verified inventory.

---

> **On catalogue coverage.** This file lists the curated references. A further set of files is marked `"cataloged": false` in `docs/INDEX.json`: they are reachable by path from the modules and patterns that need them, but they are not part of this curated table. That flag is deliberate, not an omission — `docs/INDEX.json` is the authoritative inventory, and `verify-links.js` proves every one of those paths resolves.

## Directory Structure

```
references/
├── checklists/          (4 files)  - Feasibility criteria, evaluation checklists, elicitation guides
├── taxonomy/            (2 files)  - 250 industry software archetypes, 1,000 project catalog
├── playbooks/           (2 files)  - AI-assisted development, scale workflows
├── architecture/        (4 files)  - BOTEC sizing, quality attributes & risk, senior-architect assessment, production reality checklist (111 items)
├── ba/                  (2 files)  - Use case specification craft, requirements traceability & RTM
├── design/              (15 files) - Style Movements Atlas (70+ web styles), Font Pairing Guide, AI writing tells, content quality, motion, logo craft, design-to-code fidelity, design catalog
├── growth/              (2 files)  - Product growth patterns
├── pm/                 (14 files)  - Prioritization, analytics, communication, testing, tooling, stakeholder decoding, Kanban card craft, A/B test analysis
├── pre-sales/           (3 files)  - Discovery call checklists, proposals, quotation templates
├── solo/                (4 files)  - Solo developer architecture, patterns, standards, UI/UX
├── process/             (1 file)   - Anti-yes-man critical pushback rule
├── stacks/              (9 files)  - Decision metrics, 2026 support matrix & anti-overkill, quickstarts
└── technical/          (13 files)  - Deep research, design systems, APM, compliance, animation, hydration policy, tooling comparison, evidence manifest guide
```

---

## 1. Checklists (`references/checklists/`)

| File | Purpose | Referenced In |
|---|---|---|
| [`FEASIBILITY_CRITERIA.md`](./checklists/FEASIBILITY_CRITERIA.md) | 4-dimensional feasibility scoring rubric (Technical, Economic, Operational, Legal) | Module 01 |
| [`MODULE_01_ACTION_ITEMS_CHECKLIST.md`](./checklists/MODULE_01_ACTION_ITEMS_CHECKLIST.md) | Post-feasibility execution checklist: Market validation, formula audit, security baseline | Module 01 |
| [`MODULE_02_EVALUATION_CHECKLIST.md`](./checklists/MODULE_02_EVALUATION_CHECKLIST.md) | MoSCoW quality check, INVEST user stories, database validation, NFR realism check | Module 02 |
| [`REQUIREMENT_ELICITATION_GUIDE.md`](./checklists/REQUIREMENT_ELICITATION_GUIDE.md) | 5-pillar elicitation question bank and red-flags detection for client discovery | Module 02 |

---

## 2. Taxonomy & System Catalogs (`references/taxonomy/`)

| File | Purpose | Referenced In |
|---|---|---|
| [`SYSTEM_ARCHETYPES_250.md`](./taxonomy/SYSTEM_ARCHETYPES_250.md) | Standard 250 industry software archetypes, acronyms, and classification definitions | Module 00, 01 |
| [`PROJECT_CATALOG_1000.md`](./taxonomy/PROJECT_CATALOG_1000.md) | 1,000 deduplicated system ideas across 4 implementation tiers (Small, Medium, Large, Enterprise) | Module 00, 01, 05 |

---

## 3. Playbooks (`references/playbooks/`)

| File | Purpose | Referenced In |
|---|---|---|
| [`SCALE_WORKFLOWS.md`](./playbooks/SCALE_WORKFLOWS.md) | Tiered execution workflows across Small (MVP), Medium, Large, and Enterprise scales | Module 00–13 |
| [`AI_ASSISTED_DEVELOPMENT.md`](./playbooks/AI_ASSISTED_DEVELOPMENT.md) | Prompt engineering patterns, multi-file AI orchestration, pre-merge review protocol | Module 06, 07 |

---

## 4. Product Management (`references/pm/`)

| File | Purpose | Referenced In |
|---|---|---|
| [`AB_TEST_ANALYSIS_GUIDE.md`](./pm/AB_TEST_ANALYSIS_GUIDE.md) | Statistical significance, SRM check, sample size/power, guardrail audit, decision matrix (Ship/Extend/Stop) | Module 13 |
| [`PM_ANALYTICS_SETUP_GUIDE.md`](./pm/PM_ANALYTICS_SETUP_GUIDE.md) | Event taxonomy, funnel design, metric baselines (Mixpanel, GA4, PostHog) | Module 06 |
| [`PM_COMMUNICATION_GUIDE.md`](./pm/PM_COMMUNICATION_GUIDE.md) | Stakeholder management, status updates, client expectation setting, meeting cadences | Module 02 |
| [`PM_CONTINUOUS_IMPROVEMENT_GUIDE.md`](./pm/PM_CONTINUOUS_IMPROVEMENT_GUIDE.md) | Post-launch iteration loops, NPS feedback, bug triage, retrospective facilitation | Module 13 |
| [`PM_PRIORITIZATION_FRAMEWORKS.md`](./pm/PM_PRIORITIZATION_FRAMEWORKS.md) | RICE scoring formula, reach/impact/confidence rubrics, backlog prioritization worksheets | Module 01, 13 |
| [`PM_TOOLS_SETUP_GUIDE.md`](./pm/PM_TOOLS_SETUP_GUIDE.md) | Configuration guide for Linear, Jira, GitHub Projects, Notion for solo dev workflows | Module 01 |
| [`PM_USER_TESTING_GUIDE.md`](./pm/PM_USER_TESTING_GUIDE.md) | User testing facilitation scripts, usability test plans, SUS scoring calculation | Module 04 |
| [`INDUSTRY_TOOLS_ADAPTER.md`](./pm/INDUSTRY_TOOLS_ADAPTER.md) | Integration bridge for Notion databases, Linear/Jira CSV import, and remote Figma MCP | Module 01, 04 |
| [`KANBAN_CARD_CRAFT_GUIDE.md`](./pm/KANBAN_CARD_CRAFT_GUIDE.md) | Reusable standard for Solo Kanban & Jira optimization: Workflow & WIP limits, field automation (Assignee/Labels/Due date), punchy scannable card structure, work-type examples | Module 02, 06 |
| [`EPIC_BREAKDOWN_PATTERNS.md`](./pm/EPIC_BREAKDOWN_PATTERNS.md) | Vertical slicing & epic decomposition patterns (SPIDR, workflow steps, data variations) | Module 02, 06 |
| [`FEATURE_FINANCIAL_INVESTMENT_FRAMEWORK.md`](./pm/FEATURE_FINANCIAL_INVESTMENT_FRAMEWORK.md) | ROI, payback period, and build-vs-buy financial evaluation for proposed features | Module 01, 13 |
| [`PRODUCT_SUNSET_AND_EOL_GUIDE.md`](./pm/PRODUCT_SUNSET_AND_EOL_GUIDE.md) | Graceful deprecation, customer migration, and end-of-life communication protocol | Module 13 |
| [`PROOF_OF_LIFE_PROBE_GUIDE.md`](./pm/PROOF_OF_LIFE_PROBE_GUIDE.md) | Live smoke & proof-of-life probes for validating running services without fake mocks | Module 06, 07 |
| [`STAKEHOLDER_REQUEST_DECODING_PLAYBOOK.md`](./pm/STAKEHOLDER_REQUEST_DECODING_PLAYBOOK.md) | Translating vague stakeholder feature asks into underlying jobs, constraints, and scope options | Module 02 |

---

## 5. Pre-Sales (`references/pre-sales/`)

| File | Purpose | Referenced In |
|---|---|---|
| [`DISCOVERY_CALL_CHECKLIST.md`](./pre-sales/DISCOVERY_CALL_CHECKLIST.md) | Pre-sales client intake questionnaire, budget qualification, timeline reality checks | Module 00 |
| [`PROPOSAL_DECK.md`](./pre-sales/PROPOSAL_DECK.md) | Commercial proposal slide outline, pitch structure, scope packaging, value pricing | Module 00 |
| [`QUOTATION_EMAIL.md`](./pre-sales/QUOTATION_EMAIL.md) | Professional quotation email templates, payment milestone terms, engagement options | Module 03 |

---

## 6. Solo Engineering (`references/solo/`)

| File | Purpose | Referenced In |
|---|---|---|
| [`SOLO_ARCHITECTURE_GUIDE.md`](./solo/SOLO_ARCHITECTURE_GUIDE.md) | Boring Tech Ladder, PostgreSQL JSONB, Modular Monoliths, PaaS hosting prioritization | Module 05 |
| [`SOLO_DEVELOPMENT_PATTERNS.md`](./solo/SOLO_DEVELOPMENT_PATTERNS.md) | Zod runtime guards, AES-256-GCM encryption, pessimistic locking, presigned URLs | Module 06 |
| [`SOLO_ENGINEERING_STANDARDS.md`](./solo/SOLO_ENGINEERING_STANDARDS.md) | Git branching, OWASP compliance, N+1 query prevention, connection pooling, asset budgets | Module 06 |
| [`SOLO_UIUX_GUIDE.md`](./solo/SOLO_UIUX_GUIDE.md) | Solo dev UI/UX efficiency, design tokens in Markdown, WCAG contrast, Design Freeze | Module 04 |

---

## 7. Tech Stacks (`references/stacks/`)

| File | Purpose | Referenced In |
|---|---|---|
| [`STACK_DECISION_METRICS.md`](./stacks/STACK_DECISION_METRICS.md) | Build time, incremental compile, cold start benchmarks across major web frameworks | Module 05 |
| [`STACK_SUPPORT_MATRIX.md`](./stacks/STACK_SUPPORT_MATRIX.md) | Supported language & framework evaluation matrix, tooling maturity, verification gates | Module 05 |
| [`DJANGO_QUICKSTART.md`](./stacks/DJANGO_QUICKSTART.md) | Django (v5–v6+) + Python 3.12+ + PostgreSQL 16+ + Celery setup & live version verification guide | Module 06 |
| [`GO_QUICKSTART.md`](./stacks/GO_QUICKSTART.md) | Go (v1.23–v1.27+) + Fiber/Echo/Chi + PostgreSQL 16+ setup & live version verification guide | Module 06 |
| [`LARAVEL_QUICKSTART.md`](./stacks/LARAVEL_QUICKSTART.md) | Laravel (v11–v13+) + PHP 8.3+ + MySQL/PostgreSQL + Livewire/Inertia setup & live version verification guide | Module 06 |
| [`NEXTJS_QUICKSTART.md`](./stacks/NEXTJS_QUICKSTART.md) | Next.js (v15–v16+) + React 19+ + TypeScript + Prisma/Supabase setup & live version verification guide | Module 06 |
| [`FASTAPI_QUICKSTART.md`](./stacks/FASTAPI_QUICKSTART.md) | FastAPI + Python 3.12+ + SQLAlchemy Async + Alembic + Pytest/Ruff/Mypy quickstart | Module 05, 06 |
| [`EXPO_QUICKSTART.md`](./stacks/EXPO_QUICKSTART.md) | Expo Router (React Native) + SecureStore + React Query mobile architecture & verification | Module 05, 06 |
| [`SVELTEKIT_QUICKSTART.md`](./stacks/SVELTEKIT_QUICKSTART.md) | SvelteKit + Svelte 5 + Drizzle + Zod full-stack TypeScript quickstart | Module 05, 06 |

---

## 8. Technical Engineering & Research (`references/technical/`)

| File | Purpose | Referenced In |
|---|---|---|
| [`AI_DEVELOPMENT_TOOLS_COMPARISON.md`](./technical/AI_DEVELOPMENT_TOOLS_COMPARISON.md) | Benchmark & selection guide for AI coding assistants (Cursor, Claude Code, Windsurf) | Module 04, 06 |
| [`APM_PROFILING_RUNBOOK.md`](./technical/APM_PROFILING_RUNBOOK.md) | Application Performance Monitoring (APM), tracing slow queries, CPU/memory bottleneck analysis | Module 06 |
| [`ASSET_MANAGEMENT_GUIDE.md`](./technical/ASSET_MANAGEMENT_GUIDE.md) | Optimization protocols for images (WebP/AVIF), SVGs, custom fonts, favicon bundles | Module 04 |
| [`COMPLIANCE_MONITORING_AUTOMATION.md`](./technical/COMPLIANCE_MONITORING_AUTOMATION.md) | Automated compliance auditing, vulnerability scanning pipelines, UU PDP compliance | Module 07 |
| [`DATA_ASSETS_MANAGEMENT.md`](./technical/DATA_ASSETS_MANAGEMENT.md) | Regulatory data versioning, seed data structure, lookup tables, multi-tenant asset management | Module 05, 08 |
| [`DEEP_RESEARCH_METHODOLOGY.md`](./technical/DEEP_RESEARCH_METHODOLOGY.md) | Domain knowledge acquisition, competitive intelligence gathering, regulatory research | Module 00 |
| [`DESIGN_SYSTEM_GUIDE.md`](./technical/DESIGN_SYSTEM_GUIDE.md) | Design system token hierarchies, component architecture, Storybook integration | Module 04 |
| [`FIGMA_MCP_SETUP.md`](./technical/FIGMA_MCP_SETUP.md) | Figma MCP server installation, live design synchronization, token extraction workflows | Module 04 |
| [`HYDRATION_FREE_RENDERING.md`](./technical/HYDRATION_FREE_RENDERING.md) | Server-first rendering: no-hydration decision ladder, deterministic date/number formatting, per-stack notes (Next/Nuxt/SvelteKit/Remix/Astro/MERN) | Module 06, 07 |
| [`MOBILE_ARCHITECTURE_GUIDE.md`](./technical/MOBILE_ARCHITECTURE_GUIDE.md) | Mobile viewport responsiveness, touch ergonomics, PWA configuration, cross-platform layouts | Module 04 |
| [`UI_COMPONENT_ANIMATION_LIBRARY.md`](./technical/UI_COMPONENT_ANIMATION_LIBRARY.md) | Production micro-interaction animation patterns, Framer Motion/CSS transitions | Module 04 |
| [`SEO_PERFORMANCE_CHECKLIST.md`](./technical/SEO_PERFORMANCE_CHECKLIST.md) | Pre-launch SEO metadata, OpenGraph, robots/sitemap, and Core Web Vitals checklist | Module 07, 10 |
| [`EVIDENCE_MANIFEST_GUIDE.md`](./technical/EVIDENCE_MANIFEST_GUIDE.md) | Verifiable completion evidence manifests (`check_evidence.py`) and anti-stub rules | Module 06, 07 |

---

## 9. Design & Brand Craft (`references/design/`)

| File | Purpose | Referenced In |
|---|---|---|
| [`WEB_STYLE_MOVEMENTS_ATLAS.md`](./design/WEB_STYLE_MOVEMENTS_ATLAS.md) | 6 style families covering 70+ web movements (Swiss Grid, Neo-Brutalism, Glassmorphism, Dark Luxury, CAD/HUD, Pixel, Organic) + CSS physics & audit waivers | Module 04 |
| [`FONT_PAIRING_GUIDE.md`](./design/FONT_PAIRING_GUIDE.md) | Curated webfont pairings per Style Family, verified weight tables, CDN/self-hosting snippets, and M04 typography checklist | Module 04 |
| [`AI_DEFAULTS_REFERENCE.md`](./design/AI_DEFAULTS_REFERENCE.md) | Measured model defaults, calm-white slop checks, mobile-native tells, fix-cost ladder | Module 04, 06 |
| [`COLOR_PALETTE_ATLAS.md`](./design/COLOR_PALETTE_ATLAS.md) | 8 domain light/dark color systems with WCAG AA/AAA contrast ratios and CSS variables | Module 04 |
| [`UI_LAYOUT_RECIPES.md`](./design/UI_LAYOUT_RECIPES.md) | Concrete layout blueprints (SaaS Landing, Dashboard Shell, Dense Table, QRIS Checkout, Auth) | Module 04 |
| [`AI_WRITING_TELLS.md`](./design/AI_WRITING_TELLS.md) | AI copywriting anti-slop tells and natural editorial rewriting rules | Module 04, 06 |
| [`BRAND_VOICE_GUIDE.md`](./design/BRAND_VOICE_GUIDE.md) | Tone-of-voice matrix, brand lexicon, and microcopy calibration | Module 04 |
| [`CONTENT_QUALITY_SCORECARD.md`](./design/CONTENT_QUALITY_SCORECARD.md) | Scoring rubric for landing/UI copy clarity, specificity, and conversion readiness | Module 04, 13 |
| [`DESIGN_TO_CODE_FIDELITY_GUIDE.md`](./design/DESIGN_TO_CODE_FIDELITY_GUIDE.md) | Pixel/token parity checklist and `compare_png.py` visual diff protocol | Module 04, 06 |
| [`LOGO_DESIGN_CRAFT_GUIDE.md`](./design/LOGO_DESIGN_CRAFT_GUIDE.md) | Vector mark geometry, outline conversion, optical balance, and `svg_audit.py` standards | Module 04 |
| [`MOTION_PERSONALITY_GUIDE.md`](./design/MOTION_PERSONALITY_GUIDE.md) | Movement-aligned easing, duration budgets, and tactile interaction personality | Module 04 |
| [`UI_MOTION_GUIDELINES.md`](./design/UI_MOTION_GUIDELINES.md) | Functional motion grammar, `prefers-reduced-motion`, and GPU-composited transitions | Module 04, 06 |
| [`catalog/`](./design/catalog/palettes.json) | 300-item structured design catalog ([`palettes.json`](./design/catalog/palettes.json), [`fonts.json`](./design/catalog/fonts.json), [`websites.json`](./design/catalog/websites.json)), queried via `scripts/design/design-picker.js` | Module 04 |

---

## 10. Architecture, BA, Growth & Process (`references/architecture/`, `ba/`, `growth/`, `process/`)

| File | Purpose | Referenced In |
|---|---|---|
| [`BACK_OF_THE_ENVELOPE_CAPACITY_PLAYBOOK.md`](./architecture/BACK_OF_THE_ENVELOPE_CAPACITY_PLAYBOOK.md) | QPS, storage, bandwidth, and latency sizing calculations | Module 05 |
| [`PRODUCTION_DISTRIBUTED_SYSTEMS_CHECKLIST.md`](./architecture/PRODUCTION_DISTRIBUTED_SYSTEMS_CHECKLIST.md) | 111 distributed production realities, CAP trade-offs, and failure modes | Module 05, 07 |
| [`QUALITY_ATTRIBUTES_AND_RISK_FRAMEWORK.md`](./architecture/QUALITY_ATTRIBUTES_AND_RISK_FRAMEWORK.md) | ISO-style quality scenarios (availability, latency, security, maintainability) | Module 05 |
| [`SENIOR_ARCHITECT_ASSESSMENT_PLAYBOOK.md`](./architecture/SENIOR_ARCHITECT_ASSESSMENT_PLAYBOOK.md) | Structured architecture review, coupling/boundary audit, and risk sign-off | Module 05 |
| [`REQUIREMENTS_TRACEABILITY_AND_RTM_GUIDE.md`](./ba/REQUIREMENTS_TRACEABILITY_AND_RTM_GUIDE.md) | End-to-end Requirements Traceability Matrix (Scope → PRD → FSD → TODO → UAT) | Module 02, 05 |
| [`USE_CASE_SPECIFICATION_CRAFT_GUIDE.md`](./ba/USE_CASE_SPECIFICATION_CRAFT_GUIDE.md) | Preconditions, main flow, alternate/exception paths, and postconditions craft | Module 02 |
| [`BEHAVIORAL_PSYCHOLOGY_FRAMEWORK.md`](./growth/BEHAVIORAL_PSYCHOLOGY_FRAMEWORK.md) | Ethical habit loops, onboarding friction removal, and activation triggers | Module 13 |
| [`ENGINEERING_AS_MARKETING_PLAYBOOK.md`](./growth/ENGINEERING_AS_MARKETING_PLAYBOOK.md) | Free micro-tools, calculators, and interactive lead magnets for SaaS growth | Module 00, 13 |
| [`ANTI_YES_MAN.md`](./process/ANTI_YES_MAN.md) | Mandatory critical pushback protocol against scope creep and over-engineering | Module 00–13 |


