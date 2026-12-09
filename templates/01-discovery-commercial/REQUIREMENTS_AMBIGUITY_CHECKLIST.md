# Requirements Ambiguity & Edge-Case Checklist

> **Module**: M02 (Scope Lock) & M05 (Architecture Specs)  
> **Source**: Adapted from Business Analysis Requirements Elicitation & Ambiguity Hunter patterns.  
> **Objective**: Eliminate vague client statements and undefined edge cases before locking the Scope of Work (SOW) or Functional Specification Document (FSD).

---

## 1. Vague Words Detector (Banned in SOW / FSD)

Never accept vague adjectives from clients or yourself. Replace each with measurable technical parameters:

| Vague Client Term | The Hidden Trap | Concrete Specification Requirement |
| :--- | :--- | :--- |
| *"Fast / Quick"* | Client expects instantaneous response under bad 4G network. | Define P95 latency (e.g. `P95 ≤ 300ms` for API, LCP `< 2.5s` on mobile). |
| *"Real-time"* | Requires expensive WebSocket servers vs simple polling. | Specify: WebSocket sync, Server-Sent Events (SSE), or polling interval (e.g. `every 30s`). |
| *"User-friendly"* | Subjective opinion used to demand infinite UI redesigns. | Define exact step count (e.g. `Checkout completed in ≤ 3 screens`). |
| *"Secure"* | Unbounded legal liability if an incident occurs. | Reference specific baseline (e.g. `OWASP Top 10, bcrypt hash cost 12, TLS 1.3`). |
| *"Seamless export"* | Format, volume, and filtering left undefined. | Define format, record limit, and timeout (e.g. `CSV/XLSX up to 10,000 rows within 5s`). |
| *"Flexible search"* | Expects Elasticsearch / AI semantic search on day 1. | Define exact mechanism: `ILIKE text match` vs `PostgreSQL pg_trgm fuzzy`. |
| *"Automated sync"* | Retry rules and failure alerts undefined. | Define schedule and error handling: `Cron daily at 02:00 UTC with email alert on failure`. |

---

## 2. The 5-Surface Edge-Case & Recovery Catalog (Mandatory for Every Feature)

Before marking any feature as "Scope Locked", verify how the system handles all 5 failure surfaces — specifying **not just error detection, but the exact user-facing message, data-preservation rule, and recovery path**, prioritized by `likelihood × impact`:

### A. Zero / Empty State
- [ ] What does the user see when they have 0 records? (Clear empty state graphic + Call-to-Action button, not a blank white screen).
- [ ] What happens when a search/filter returns 0 matches? (Informative message + "Clear filters" action).

### B. Extreme / Heavy State
- [ ] What happens if the text input is 10,000 characters or contains foreign unicode/emojis? (DB varchar limit, validation error toast).
- [ ] What happens if a user uploads a 500 MB file instead of a 2 MB avatar? (Client-side pre-validation + Cloudflare/Nginx 10 MB payload hard cap).
- [ ] What happens if a merchant has 50,000 inventory items? (Cursor-based pagination with `MAX_LIMIT=100`, never `SELECT *` unindexed).

### C. Network & Interruption State
- [ ] What happens if the user loses connection mid-transaction? (Client idempotency key prevents duplicate charges).
- [ ] What happens if a third-party webhook fails or arrives out of order? (HMAC verification + deduplication table with replay defense).

### D. Concurrency & Race State
- [ ] What happens when a user double-clicks submit or two users edit the same record simultaneously? (Optimistic locking / version check, button disable during flight, explicit conflict resolution UX).
- [ ] What happens if underlying data changes between page load and save? (Server re-validates authoritative state; never trust stale client totals or stock counts).

### E. Boundary Offsets, Auth Expiry & Recovery Paths
- [ ] Are exact range boundaries tested (`0`, `1`, `max`, `max + 1`, negative values, timezone/DST rollover, pagination end)?
- [ ] What happens on expired session or permission revoked mid-form? (Preserve draft or re-auth cleanly without silent data loss).
- [ ] Does every error state define **(1)** plain user message, **(2)** whether user input is preserved, and **(3)** the exact retry/recovery action?

### F. Probabilistic / AI-Output Acceptance Criteria Guardrail
- Deterministic rules use binary Given/When/Then scenarios. Any **rate-based or LLM-output requirement** (e.g. *"≥ 90% of summaries cite real fields"*) CANNOT be signed off with one GWT example — record the **named evaluation sample/dataset, pass threshold, and deterministic fallback behavior** before scope lock.

---

## 3. Ambiguity Sign-Off Gate

| Check | Status | Notes |
| :--- | :--- | :--- |
| **Zero banned vague words in SOW / FSD** | `[PASS / FAIL]` | All performance, search, and export specs are quantified. |
| **All 5 edge-case surfaces + recovery paths defined** | `[PASS / FAIL]` | Empty, Extreme, Network, Concurrency, and Boundary/Recovery mapped per flow; AI/probabilistic features carry an eval threshold. |
| **Verified By** | `[Solo Dev]` | Date: `YYYY-MM-DD` |
