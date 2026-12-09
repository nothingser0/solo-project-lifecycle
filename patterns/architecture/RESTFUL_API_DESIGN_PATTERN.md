# RESTful API Design & Resource Modeling Pattern

> **Module**: M05 (Architecture & Specs) & M06 (Development Execution)  
> **Source**: Adapted from Roy Fielding's REST Dissertation, Richardson Maturity Model, industrial REST API design references, and `addyosmani/agent-skills` (`api-and-interface-design`, MIT — Hyrum's Law, untrusted third-party response boundary, and atomic Idempotency-Key implementation rules).  
> **Scope**: Authoritative engineering rules for designing clean, predictable, resource-oriented RESTful APIs. Covers noun-based resource paths, HTTP method semantics, pagination/filtering query parameters, and robust error handling contracts.

---

## 0. The Four API Design Laws

An API is a product, and most of its consumers are not humans reading your UI — they are automations, mobile clients, and other services. A bad API cannot be quietly fixed after release, so the design laws are worth stating before any convention.

| Law | What it means in practice |
| :--- | :--- |
| **Appeal to laziness** | Make the intuitive path the correct one. If a caller has to read documentation to do the obvious thing, the API is wrong. |
| **Be opinionated** | Pick one convention and enforce it, even when several are defensible. An inconsistent API forces every consumer to re-learn it. |
| **Never surprise** | Predictability beats cleverness. If list responses are sorted by created date, they are sorted that way on every endpoint, forever. |
| **Hard to misuse** | Validate rigorously and reject unsupported input. An API that silently accepts nonsense guarantees the client ships bugs. |

A good API is **learnable** (usable with minimal documentation), **readable** (the consuming code stays clean), and **evolvable** (designed simply enough to absorb change without breaking callers).

---

## 1. Core Resource-Oriented Design Rules

### A. Nouns, Not Verbs (Resource Paths)
* URIs must represent **resources (nouns)** in plural form, never RPC-style remote procedure actions.
* *Prohibited*: `POST /getUsers`, `POST /updateUserProfile`, `DELETE /deleteOrder?id=123`.
* *Enforced*: 
  - `GET /api/v1/users` (List users)
  - `POST /api/v1/users` (Create user)
  - `GET /api/v1/users/{id}` (Get specific user)
  - `PATCH /api/v1/users/{id}` (Partial update user)
  - `DELETE /api/v1/users/{id}` (Delete user)

### B. Hierarchical Sub-Resources
* When a resource belongs to another parent resource, reflect the hierarchy in the URI path:
  - `GET /api/v1/users/{user_id}/orders` (List orders belonging to user)
  - `GET /api/v1/users/{user_id}/orders/{order_id}` (Get specific order for user)
* *Nesting limit*: Do not nest more than **2 levels deep** (`/parents/{id}/children/{id}/grandsons` becomes unmaintainable; use flat query filters instead: `/grandsons?child_id={id}`).

---

## 2. HTTP Method & Status Code Semantics

| HTTP Method | Idempotent? | Safe? | Typical Action | Success Status Code |
| :--- | :---: | :---: | :--- | :--- |
| **GET** | Yes | Yes | Retrieve resource(s) | `200 OK` |
| **POST** | No | No | Create new resource | `201 Created` (with `Location` header) |
| **PUT** | Yes | No | Replace resource entirely | `200 OK` or `204 No Content` |
| **PATCH** | No | No | Partial update of resource | `200 OK` or `204 No Content` |
| **DELETE**| Yes | No | Delete resource | `200 OK` or `204 No Content` |

### Mandatory Status Code Standard
* `200 OK`: Request succeeded for GET, PATCH, PUT, DELETE.
* `201 Created`: POST resource creation succeeded. Include `Location: /api/v1/resources/{id}`.
* `204 No Content`: Successful action that returns no body (e.g. DELETE or background trigger).
* `400 Bad Request`: Client validation error (malformed JSON, invalid Zod schema).
* `401 Unauthorized`: Missing or invalid authentication token.
* `403 Forbidden`: Authenticated user lacks RBAC permissions for the action.
* `404 Not Found`: Resource ID does not exist.
* `409 Conflict`: Unique constraint violation (e.g. email already registered).
* `429 Too Many Requests`: Rate limit exceeded (`Retry-After` header required).
* `500 Internal Server Error`: Unhandled server exception.

---

## 3. Query Parameters: Pagination, Filtering & Sorting

Never dump unfiltered tables. All list endpoints MUST implement standard query parameters:

### A. Pagination (Cursor / Keyseting Preferred)
* **Cursor Pagination** (`limit`, `cursor` / `starting_after`): Mandatory for large datasets or infinite scrolls.
  - `GET /api/v1/orders?limit=20&cursor=eyJjcmVhdGVkX2F0Ijoi...`
* **Offset Pagination** (`limit`, `offset`): Acceptable for small admin tables where total count is strictly needed.
  - `GET /api/v1/users?limit=10&offset=20` (Max `limit <= 100`).

### B. Filtering & Sorting
* **Filtering**: Use exact field names or operators as query params:
  - `GET /api/v1/invoices?status=pending&created_gte=2026-01-01`
* **Sorting**: Prefix with `-` for descending order:
  - `GET /api/v1/products?sort=-created_at,price` (Sort by created_at DESC, then price ASC).

---

## 4. Standardized JSON Error Response Envelope

All API error responses must adhere to a predictable JSON structure (RFC 7807 Problem Details compliant):

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid request payload.",
    "status": 400,
    "details": [
      {
        "field": "email",
        "issue": "Invalid email address format."
      }
    ],
    "timestamp": "2026-10-18T10:00:00Z",
    "path": "/api/v1/users"
  }
}
```

---

## 5. Honouring `Idempotency-Key`, Boundaries & Hyrum's Law

Accepting an `Idempotency-Key` header is only the contract; honouring it carelessly is worse than not supporting it because callers assume retries are safe (retries spike precisely during outages, making duplicates correlated, not rare).

| Rule | Standard / Anti-Pattern to Reject |
| :--- | :--- |
| **Derive from intent, not attempt** | Key comes from the client or initiating immutable ID (`charge:v1:{orderId}`). Never generate `randomUUID()` per retry, never append `Date.now()`, and never key on `{userId}:{amount}` (collapses two legitimate identical charges). |
| **Claim atomically (zero TOCTOU)** | Claim via a **database unique constraint** (`INSERT { key, state: 'in_progress', requestHash }`), catching unique violations to replay/reject. Never `SELECT` then `INSERT` — concurrent retries will both pass the read and double-execute. |
| **Guard the payload (`requestHash`)** | Reusing an existing key with a different request body MUST fail loudly (`422` `IDEMPOTENCY_KEY_REUSED`), never silently return the first response. |
| **Explicit in-flight duplicate policy** | Choose intentionally when a duplicate arrives while request #1 is still running: **`409 Conflict`** (simplest/safest), bounded wait, or **`202` + status URL**. Never let request #2 execute because #1 "looks stuck". |
| **Three outcomes (`success`, `failure`, `unknown`)** | A provider timeout means fate is *unknown*, not failed. Persist the intent *before* calling out so crash recovery reconciles rather than blindly double-charging. |
| **Retention > longest retry chain** | Key TTL must outlive every re-delivery path (including DLQ replays and provider dispute windows — a 24h TTL behind a 7-day DLQ guarantees duplicates). |

**Boundary & Evolution Guardrails**:
- **Validate at edges — including third-party API responses**: treat every external/third-party response as **untrusted data** (validate shape and sanitize before using in logic or UI; a drifting or compromised upstream can return wrong types or injection payloads). Avoid redundant re-validation between already-typed internal functions.
- **Hyrum's Law**: any observable behavior (undocumented quirks, ordering, error phrasing) becomes a de facto consumer contract — never leak internal implementation details, and prefer additive optional fields over breaking modifications.

---

## 6. Inbound Webhook Security & Reliability Contract

When accepting third-party webhooks (payments, messaging, KYC, SaaS sync):

- **Verify signatures over exact raw request bytes**: compute HMAC/signature digests on the unparsed raw request body (never re-serialized JSON, which breaks key order and whitespace), compare digests or shared secret headers in **constant time** (`crypto.timingSafeEqual`), and support secret rotation when the provider issues versioned headers (e.g., Standard Webhooks / Svix `webhook-id`, `webhook-timestamp`, `webhook-signature`).
- **Replay & duplicate defense**: enforce a strict **timestamp freshness window** (typically ±5 minutes) to reject replayed requests, and claim each delivery's provider event ID via a **unique database constraint** before mutating domain state.
- **Fast `2xx` acknowledgement**: persist the verified event and return `2xx` quickly, handing slow work (PDFs, emails, external API calls) off to an async queue/worker so provider timeouts never trigger retry storms.
