# Database Schema & Migration Specification (Large / Enterprise)

> **Purpose**: Dedicated SQL DDL, indexing, RLS policy, and partition blueprint for **Large (20–35 tables)** and **Enterprise (40+ tables)** projects when full DDL is too large for `docs/specs/FSD.md`.
> **Parent Spec**: Referenced from `docs/specs/FSD.md` (which retains the high-level entity summary, API contracts, and concurrency invariants).
> **Output**: `docs/specs/DATABASE_SCHEMA.md`

---

## 1. Schema Governance & Naming Rules

- **Primary Keys**: `uuid DEFAULT gen_random_uuid()` (or ULID/UUIDv7 for time-ordered index locality).
- **Timestamps**: `timestamptz NOT NULL DEFAULT now()` (`created_at`, `updated_at`, optional `deleted_at` for soft-delete).
- **Monetary Values**: `BIGINT` minor units (or `NUMERIC(18,2)`) — never `FLOAT` or `DOUBLE PRECISION`.
- **Multi-Tenancy**: Every tenant-scoped table includes `tenant_id uuid NOT NULL` with a composite index `(tenant_id, created_at DESC)` and Row-Level Security (RLS) policy.

---

## 2. Entity & Table Inventory

| Domain | Table Name | Purpose | Tenant-Scoped | Retention / Deletion Rule |
| :--- | :--- | :--- | :---: | :--- |
| Core Auth | `users` | Account identity & role | Yes | Anonymize PII on UU PDP erasure |
| Core Auth | `tenants` | Organization / workspace | Root | Soft-delete + 90-day archive |
| Ledger | `audit_logs` | Immutable mutation trail | Yes | Append-only (never delete) |

---

## 3. Core SQL DDL

```sql
CREATE TABLE tenants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  status text NOT NULL DEFAULT 'active',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES tenants(id),
  email text NOT NULL UNIQUE,
  role text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_users_tenant_created ON users (tenant_id, created_at DESC);
```

---

## 4. Row-Level Security (RLS) & Concurrency Checks

```sql
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

CREATE POLICY users_tenant_isolation ON users
  USING (tenant_id = current_setting('app.current_tenant_id', true)::uuid);
```

- **Locking**: Financial/inventory mutations must use `BEGIN ... COMMIT` with `SELECT ... FOR UPDATE` or atomic conditional updates (`CHECK (balance >= 0)`).
- **Migrations**: Every schema change must include a tested down/rollback migration and pass idempotent seed verification.
