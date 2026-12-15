# FastAPI Quickstart (Python API & AI Backends)

> **Purpose**: Production-ready FastAPI project layout, dependency rules, and verification commands for **M05–M06**.
> **Package Versions**: Always query live versions via `./scripts/verify/check-package-versions.sh fastapi` before locking `FSD.md`.

---

## 1. Recommended Stack Shape

- **Runtime**: Python 3.12+ with `uv` (or `pip` + `venv`)
- **Framework**: `fastapi` + `uvicorn[standard]` + `pydantic` v2 + `pydantic-settings`
- **Database & Migrations**: `sqlalchemy[asyncio]` + `asyncpg` (PostgreSQL) + `alembic`
- **Testing & Linting**: `pytest` + `httpx` (AsyncClient) + `ruff` + `mypy`

## 2. Folder Layout

```text
app/
├── main.py              # FastAPI app factory, CORS, healthcheck
├── core/
│   ├── config.py        # BaseSettings (.env.local)
│   ├── security.py      # JWT / Argon2 / API key verification
│   └── db.py            # AsyncEngine & sessionmaker
├── modules/
│   └── <domain>/        # router.py, service.py, schemas.py, models.py
alembic/                 # Versioned migrations (never auto-create_all in prod)
tests/
```

## 3. Guardrails & Verify Probes

- **No `Base.metadata.create_all` in production**: all schema changes go through `alembic upgrade head`.
- **Health endpoint**: `GET /health` must execute `SELECT 1` against DB before returning `200 OK`.
- **Verify command**: `ruff check . && mypy app && pytest -q`
