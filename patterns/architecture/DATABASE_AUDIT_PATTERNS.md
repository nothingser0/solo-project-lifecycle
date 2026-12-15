# Database Query, Pagination & Audit Trail Patterns

> **Purpose**: Prevent common production database bottlenecks (N+1 queries, slow offset pagination, missing audit trails) and align data deletion with UU PDP.
> **Scope**: Load during **M05–M06** when locking DDL and writing data-access layers.

---

## 1. Pagination & N+1 Prevention

- **Never use `OFFSET` on growing tables (>10k rows)**: use keyset/cursor pagination (`WHERE (created_at, id) < ($1, $2) ORDER BY created_at DESC, id DESC LIMIT 25`).
- **Eager-load relations**: ban queries inside loops (`for (const order of orders) { await db.getItems(order.id) }`). Use joins or `WHERE id IN (...)` batching.
- **Required Indexes**: Every foreign key (`*_id`), status filter column, and `(tenant_id, created_at DESC)` composite query path must have an explicit index in the migration file.

## 2. Audit Trail & UU PDP Deletion

- **Immutable Audit Log Table**: Record `(id, actor_id, action, entity_type, entity_id, diff_json, ip_address, created_at)` for financial mutations, role changes, and record deletions.
- **Soft-Delete vs Anonymization**:
  - Business records tied to invoices/tax (SOW/accounting): **soft-delete** (`deleted_at`) or archive, never hard-delete.
  - Personal data upon UU PDP erasure request: **anonymize PII columns** (`email = 'deleted_<id>@anonymized.local'`, `name = 'Deleted User'`, `phone = NULL`) while preserving referential integrity on financial ledgers.

## 3. Transaction & Locking Rules

- Wrap multi-table financial or inventory mutations in a single DB transaction (`BEGIN ... COMMIT`) with `SELECT ... FOR UPDATE` or atomic conditional updates (`UPDATE stock SET qty = qty - $1 WHERE id = $2 AND qty >= $1`).
