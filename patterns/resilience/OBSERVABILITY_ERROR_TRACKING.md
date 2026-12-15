# Observability, Structured Logging & Error Tracking

> **Purpose**: Production logging, correlation IDs, healthchecks, and error alerting standards for **M06–M12**.
> **Scope**: Prevents silent production failures and PII/secret leaks in log aggregators (UU PDP compliant).

---

## 1. Structured JSON Logging Rules

- Emit single-line JSON logs in production (`{ "ts", "level", "reqId", "route", "status", "latencyMs", "msg" }`).
- **Never log raw secrets or PII**: redact `authorization`, `cookie`, `password`, `token`, `nik`, `ktp`, and full credit-card/account numbers at the logger middleware level.
- **Zero `console.log` debug leftovers** in shipped routes; use a centralized logger with `info | warn | error` levels.

## 2. Request Correlation & Error Tracking

- Attach `X-Request-Id` (UUID v4) at the edge/middleware if not supplied by upstream, and return it in error responses (`{ "error": "...", "requestId": "..." }`) so support tickets map 1-to-1 to server logs.
- Wire unhandled exceptions (`5xx`) to an error tracker (e.g., Sentry) with release version tag and environment (`staging` vs `production`).

## 3. Liveness vs. Readiness Healthchecks

- `GET /health/live`: returns `200 OK` immediately if the process event loop is responsive.
- `GET /health/ready`: executes a lightweight DB ping (`SELECT 1`) and critical dependency check; returns `503` if unavailable so load balancers do not route traffic to broken instances.
