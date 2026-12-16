# Worked Example 06: AI Document Copilot SaaS (Solo SaaS)

> **Scale**: Medium (Solo SaaS · 8 P0 features + Stripe/Midtrans billing + LLM API integration)  
> **Stack**: FastAPI (Python 3.12) + PostgreSQL + Redis (Upstash) + Next.js Frontend  
> **Key Guardrails Applied**: `patterns/architecture/LLM_INTEGRATION_GUARDRAILS.md`, `patterns/resilience/OBSERVABILITY_ERROR_TRACKING.md`, `AGENTS.md §3.20` (Anti-SSRF & Outbound Timeouts)

---

## 1. Intake & Scale Classification

- **Delivery**: `solo` (Self-initiated SaaS; `M03` SOW/DP waived via Solo SaaS Charter)
- **Intake-P0-Features**: 8 (auth, workspace upload, chunked indexing, streaming Q&A, citation links, daily token quota, billing checkout, usage ledger)
- **Intake-Integrations**: OpenAI/Anthropic API, Midtrans, Resend (3 integrations → Medium)
- **Evaluated Scale**: `medium` (`VIABLE`, exit `0`)

---

## 2. Architecture & Anti-Slop Decisions

1. **Cost & Quota Guardrail (Before Upstream Call)**:
   - Every `/api/chat` request checks `workspace_quotas` in Redis + Postgres (`FOR UPDATE`) *before* calling the LLM, capping `max_tokens: 1200` and `timeout: 25s`.
2. **Prompt Injection & PII Redaction**:
   - Uploaded documents are passed as structured user context, never concatenated into system instructions; KTP/NIK and account numbers are redacted before external API calls.
3. **Streaming UI States**:
   - Frontend implements all 4 explicit states (`Idle`, `Streaming` with Cancel button, `Completed` with source citations, `Rate-Limited / Error` with retry).
4. **M04 Scope Calibration**:
   - Solo SaaS path prototyped 3 Key/Signature screens (`Login`, `Document Chat Workbench`, `Billing`) in `docs/design/screens/`, then built Settings & Usage History directly in M06 from the locked Component Showcase.

---

## 3. Verification & Outcome Summary

- **M05**: Live registry versions pinned via `check-package-versions.sh fastapi` and `nextjs`.
- **M06**: Atomic 1-task-per-turn execution; `ruff.ai-slop.toml` + `semgrep-ai-slop.yml` caught 2 missing timeouts and 1 unused import before merge.
- **M13**: Post-launch A/B test on onboarding prompt templates evaluated via `scripts/runtime/analyze_ab_test.py` (SRM `p > 0.05` verified before shipping).
