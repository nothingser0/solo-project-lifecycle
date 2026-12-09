# AI Full-Stack Delivery Workflow & Multi-Role Dispatch Pattern

> **Module**: M06 (Development Execution), M07 (Quality Assurance), & M10 (Deployment)  
> **Source**: Adapted from a published AI full-stack delivery workflow master-control system.  
> **Scope**: Multi-role AI orchestration framework featuring 17 distinct technical roles (Product Manager, PM, UI/UX, API Designer, Frontend, Backend, Fullstack, DB, QA, Automation QA, DevOps, SRE, Security, Reverse/Pentest, Data Analyst, AI/ML, Tech Writer), routing tables, self-evolution protocols, and field-journal experience capture.

---

## 1. Multi-Role Master Control Architecture

When executing complex end-to-end software delivery, tasks are never handled by a monolithic AI prompt. Instead, they follow a strict **Master Control Routing System**:

### A. Standard Execution Pipeline
```
Input → Classify → Route → Execute → Verify → Document → Learn
```

> **Authority guardrail**: Conceptual multi-role routing pattern only. Within `solo-project-lifecycle`, **human-only boundaries in `docs/AUTHORITY.md` always win** — AI agents NEVER commit/push, deploy to production, self-sign UAT, or invent files outside the project's `docs/WHERE_THINGS_GO.md` layout.

1. **Intake & Classification**: Receive task input, check completeness, and identify missing prerequisites (`docs/pm/PROJECT_STATE.md`).
2. **Role Routing**: Match task intent/keywords to the appropriate lifecycle module (`docs/modules/NN_*.md`) and active `TODO.md` task.
3. **Role Check-in**: Declare active engineering lens clearly before acting.
4. **Gotchas & Learnings Query**: Check `AGENTS.md` §3A (Project Gotchas) and `CONTEXT.md` Decision Log for known pitfalls.
5. **Tool & Environment Bootstrap**: Verify tool requirements against `RUNBOOK_LOCAL.md` and the locked M05 stack before running commands.
6. **Execution & Collaboration**: Execute design, coding, or testing **within agent authority only** (production deployment, git push, and commercial sign-offs remain `HUMAN-ONLY`).
7. **Acceptance & Handoff**: Prepare UAT packets (`templates/06-qa-uat/UAT_SIGNOFF_TEMPLATE.md`) for **human/client sign-off** (never self-approve), and log post-task gotchas in `AGENTS.md` §3A / `LEARNINGS.md`.

---

## 2. 17 Specialized Technical Workflows

| Role Workflow | Focus & Deliverables |
| :--- | :--- |
| **Product Manager** | PRD, user stories, feature triage, acceptance criteria. |
| **Project Manager** | Sprint planning, risk tracking, milestone breakdown. |
| **UI/UX Designer** | High-fidelity interactive HTML/CSS prototypes (`docs/design/screens/`), design systems, accessibility checks (never low-fi wireframes). |
| **API Designer** | OpenAPI/Swagger specs, RESTful resource modeling. |
| **Frontend Engineer** | Component architecture, responsive UI, client state. |
| **Backend Engineer** | Server business logic, ORM/DB queries, controllers. |
| **Fullstack Engineer** | End-to-end integration, API-to-UI wiring. |
| **Database Engineer** | Schema DDL, indexes, migrations, query tuning. |
| **QA Engineer** | Test cases, SIT validation, regression testing. |
| **Automation QA** | Playwright/Vitest E2E test scripts. |
| **DevOps Engineer** | CI/CD pipelines, Dockerfiles, GitHub Actions. |
| **SRE / Operations** | Monitoring, logging, uptime probes, alerting. |
| **Security Engineer** | Vulnerability scanning, auth audits, OWASP top 10. |
| **Reverse / Pentest** | Security probing, CTF analysis, penetration testing. |
| **Data Analyst** | ETL pipelines, SQL queries, metric dashboards. |
| **AI / ML Engineer** | LLM prompt engineering, RAG pipelines, API integration. |
| **Technical Writer** | System documentation, API references, runbooks. |

---

## 3. Strict Collaboration & Handoff Rules
* **No Premature Execution**: Never start executing without complete input; ask clarifying questions if requirements are ambiguous.
* **No Silent Failures**: If a command or tool fails twice, immediately pivot strategies and notify the user.
* **Mandatory Handoff**: Feature development flows sequentially: `Product Manager` → `Project Manager` → `UI/UX` → `API Designer` → `Database` → `Backend` → `Frontend` → `QA` → `DevOps` → `Tech Writer`.
