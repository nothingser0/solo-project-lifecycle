# TODO.md — FastAPI (Python) Worked Example

> **Stack**: FastAPI + Python 3.12 + SQLAlchemy Async + Alembic + PostgreSQL + Pytest + Ruff  
> **Reference**: `references/stacks/FASTAPI_QUICKSTART.md` · `templates/04-dev-execution/ruff.ai-slop.toml`

---

## 0. Locked Stack Command Map

| Slot | Locked Value |
| :--- | :--- |
| **Locked Stack** | `FastAPI 0.115+ / Python 3.12` |
| **Migrations Dir** | `alembic/versions/` |
| **Backend / API Dir** | `app/modules/` |
| **Dev Server & Base URL** | `uvicorn app.main:app --reload` (`http://localhost:8000`) |
| **Typecheck / Static Check** | `ruff check . && mypy app` |
| **Test Command** | `pytest -q` |

---

## Sprint 0: Environment & Healthcheck

- [ ] **M06-SETUP-01: FastAPI Core Config & DB Healthcheck**
  - **Read First**: `docs/specs/FSD.md §2`, `references/stacks/FASTAPI_QUICKSTART.md`
  - **Depends**: `None`
  - **Files**: `app/main.py`, `app/core/config.py`, `app/core/db.py`, `tests/test_health.py`
  - **Verify**: `ruff check . && mypy app && pytest tests/test_health.py -q` and `curl -sf http://localhost:8000/health/ready`
  - **Human Check**: Confirm `/health/ready` returns `200 OK` only when PostgreSQL is running.
  - **Exports / Handoff**: `app.core.db.get_session`, `GET /health/live`, `GET /health/ready`
  - **Evidence**: `PENDING`

## Sprint 1: Database & Migrations

- [ ] **M06-DB-01: Core Tenant, User & Quota Tables (Alembic)**
  - **Read First**: `docs/specs/FSD.md §3`, `patterns/architecture/DATABASE_AUDIT_PATTERNS.md`
  - **Depends**: `M06-SETUP-01`
  - **Files**: `app/modules/auth/models.py`, `alembic/versions/0001_core_tables.py`, `app/seed.py`
  - **Verify**: `alembic upgrade head && alembic downgrade -1 && alembic upgrade head && python -m app.seed`
  - **Human Check**: Verify `tenants`, `users`, and `workspace_quotas` exist with composite indexes.
  - **Exports / Handoff**: `User`, `Tenant`, `WorkspaceQuota` SQLAlchemy models
  - **Evidence**: `PENDING`

## Sprint 2: Auth & Domain Service

- [ ] **M06-BE-01: Workspace Quota Service & Chat Endpoint (Thin Router + Timeout)**
  - **Read First**: `docs/specs/FSD.md §4`, `patterns/architecture/LLM_INTEGRATION_GUARDRAILS.md`
  - **Depends**: `M06-DB-01`
  - **Files**: `app/modules/copilot/schemas.py`, `app/modules/copilot/service.py`, `app/modules/copilot/router.py`, `tests/test_copilot.py`
  - **Verify**: `ruff check . && mypy app && pytest tests/test_copilot.py -q`
  - **Human Check**: Verify `POST /api/v1/copilot/chat` enforces `tenant_id` ownership, `timeout=25`, and returns `429` when quota is exhausted.
  - **Exports / Handoff**: `POST /api/v1/copilot/chat`, `consume_workspace_quota()`
  - **Evidence**: `PENDING`
