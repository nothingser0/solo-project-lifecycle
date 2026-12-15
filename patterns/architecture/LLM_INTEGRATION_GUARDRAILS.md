# LLM & AI Integration Guardrails

> **Purpose**: Production safety, cost control, and reliability patterns for applications that embed LLM/AI APIs.
> **Scope**: Load during **M05–M06** whenever the system calls an external or local LLM provider.

---

## 1. Cost & Rate-Limit Controls (Mandatory)

1. **Per-User / Per-Tenant Quota**: Enforce daily token and request budgets in Redis/DB *before* dispatching the upstream LLM call.
2. **Hard `max_tokens` Cap**: Every completion request must specify an explicit `max_tokens` and `timeout` (`<= 30s` sync, or background job for long synthesis).
3. **Idempotency & Caching**: Hash `(model, system_prompt_version, normalized_input)` for deterministic classification/extraction tasks to avoid paying twice on retries.

## 2. Security & Prompt Injection Defense

- **Never concatenate untrusted user input into system instructions**: keep system prompts and user payloads in separate message roles.
- **Structured Output Validation**: Parse JSON responses with `zod` / `pydantic` and reject/retry on schema mismatch — never `eval` or trust raw model output.
- **Zero Tool Privilege Escalation**: If the LLM triggers app actions (tool calling), enforce the **logged-in user's RBAC** on the backend handler, never trusting IDs supplied by the model without ownership checks.
- **PII Redaction**: Strip KTP/NIK, bank account numbers, and raw credentials before sending prompts to third-party LLM APIs (UU PDP alignment).

## 3. Streaming UI & Failure Modes

- Always render 4 states: `Idle` → `Streaming / Thinking` (with a **Cancel** button) → `Completed` → `Error / Rate-Limited` (with clear retry CTA, never a silent blank bubble).
- Configure a secondary fallback model or graceful non-AI fallback when upstream returns `429` or `5xx`.
