# FastAPI Architecture Guide

## Directory Structure

```text
app/
├── api/
│   ├── v1/
│   │   ├── endpoints/
│   │   │   ├── auth.py
│   │   │   └── items.py
│   │   └── router.py
├── core/
│   ├── config.py         # Pydantic BaseSettings
│   ├── security.py       # Password hashing & JWT
│   └── database.py       # Async SQLAlchemy engine & session factory
├── models/               # SQLAlchemy ORM models
│   └── item.py
├── schemas/              # Pydantic validation schemas
│   └── item.py
├── services/             # Core business logic
└── main.py               # FastAPI application entrypoint
```

## Architectural Rules

1. **Layer Separation**: Endpoints in `api/` handle HTTP parsing and status codes. Business logic belongs in `services/`. Database queries execute via `AsyncSession`.
2. **Migrations**: Manage all database DDL changes using Alembic (`alembic revision --autogenerate`). Never create tables via `Base.metadata.create_all()` in production.
3. **Configuration**: Environment variables must load through `pydantic-settings` with strict types and defaults.

---

## Key Architecture Decisions (ADR-lite)

Every architectural boundary choice records its context, decision, and at least one rejected alternative.

### D-01: Single Deployable Application Monolith
- **Context**: Solo or lean team delivery targeting fast iteration with minimal operational overhead.
- **Decision**: Ship a single modular application matching the locked M05 stack before splitting services.
- **Rejected**: Premature microservices — multiplies deployment surface, network hops, and maintenance cost without traffic justification.

### D-02: Managed Primary Database
- **Context**: No dedicated DBA or 24/7 on-call rotation; needs automated backups and point-in-time recovery.
- **Decision**: Use a managed database matching the local development engine (same schema and migrations).
- **Rejected**: Self-managed raw DB on an unmanaged VM — shifts failover, patching, and backup drills onto solo capacity.
