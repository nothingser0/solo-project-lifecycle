# Intake Gate (Small Scale Entry)

> **Purpose**: 9 mandatory questions BEFORE any project begins. For the Small path this replaces M00/M01/M02; at every scale it feeds the automated scale classifier.
> **Location**: answers recorded as fields in `docs/pm/PROJECT_STATE.md`.
> **Rule**: Agent MUST STOP and wait until all 9 are answered. Every module's gate rejects a missing / empty / `UNKNOWN` field.
>
> ⚠️ **`docs/pm/PROJECT_STATE.md` is mandatory at EVERY scale** — it holds the Intake answers, so it is also the file the scale classifier reads.
> `PROJECT_LITE.md` does NOT replace it; a Small project needs both.

---

## The 6 Mandatory Core Questions

1. **Project Type** — `solo | portfolio | client | internal`
2. **Success Metric** — the single measurable number that defines "done" (e.g., "10 users can create a task")
3. **Must-Have Features & Explicit Non-Features** — the 1–5 P0 features (focused core loop) AND at least 1 thing NOT built
4. **Time Capacity** — hours per week × weeks available (drives scope pruning)
5. **Login or Personal/Sensitive Data** — `no | auth-only | yes`:
   - `no`: no login or personal data.
   - `auth-only`: standard login/session (email/password or OAuth via BaaS/framework auth) **without** financial mutations, medical records, ID/KTP, or confidential PII → **stays Small-compatible** (typical for portfolio/MVP apps).
   - `yes`: financial mutations, medical/health records, ID/KTP, or high-risk PII → **elevates to Medium** (requires privacy/security safeguards in M05/M06; baseline privacy alone does not trigger Enterprise).
6. **Legacy Core Replacement** — `yes | no`: does the work replace or integrate a system whose data/behaviour a licensed vendor or the client's own team currently owns (core banking, ERP, hospital HIS)? `yes` → **non-delegable: advisory only (A00–A04), never solo coding**, at any size. A capacity risk-acceptance file cannot open this block.

---

## The 3 Escalation Questions (High-Water Mark inputs)

These three decide the tier when the answer is not "none". They are **not optional placeholders**: an absent field is not the same as "none", and while it is absent the classifier cannot see the risk, so a payment webhook or a multi-tenant hierarchy silently stays "Small".

7. **External Integrations** — which third-party business services/webhooks the MVP calls (`none`, or a comma-separated list: Midtrans, Xendit, WhatsApp, SendGrid, …). Built-in BaaS/framework auth (`Supabase Auth`, `NextAuth`, `Clerk`) counts as `none` here when paired with `auth-only`. **1–5 external integrations raise the tier to Medium; 6+ raise it to Large.**
8. **Branch / Tenant Hierarchy** — `no | yes` (multi-branch, multi-tenant, or franchise hierarchy). `yes` → Large.
9. **Privacy and Formal Assurance** — state baseline privacy separately from a formal obligation, using one of these unambiguous forms: `none`; `baseline privacy (UU PDP); formal assurance: none`; or `baseline privacy (UU PDP); formal assurance: required — [specific external audit/certification/sector approval]`. Baseline privacy duties require safeguards but do not alone change scale or block solo coding. Only `formal assurance: required` with a specific non-delegable obligation routes to Enterprise advisory (A00–A04). Phrases such as “no audit required” must never trigger Enterprise.

*(Optional — Solo Dev Capacity & SLA Calibrators)*:
- **Team Size** — `Team-Size: 1` (default, solo) or `2+` (multi-developer team). When `Team-Size >= 2` and no non-delegable obligation exists, `Large` and `Enterprise (>25 P0)` clear the capacity gate directly **only when paired with a human confirmation** (`Team-Confirmed-By: <real human name>` or `Team-Roster: <names>`). An AI agent may never self-declare `Team-Size >= 2` to bypass solo capacity limits.
- **`Intake-SLA` / `Intake-Architecture`** — optional fields (`best-effort` / `monolith` by default). Declaring `99.9%` / `HA` or `microservices` / `multi-region` escalates to **Large**; `99.99%+` / `24/7` escalates to **Enterprise**.

Answer `none` / `no` explicitly when there is nothing to declare. Leaving the line out fails the Intake Gate.

---

## Small Triage — 10 minutes, before any design work

The Small path waives M00 and M01, so an MVP can otherwise begin without anyone asking whether it
should be built. These four questions are the cheap half of M01 Step 1 (its 3-Filter Triage) plus
the one thing M00's competitive step gives you; they are **advisory, not fields** — the Intake Gate
still requires exactly the 9 answers above.

1. **Who hurts, and how much does it cost them per week?** Name the person and the measurable loss.
2. **Can a spreadsheet or a WhatsApp group solve 80% of it?** If yes, **do not build it** — write the
   answer here and stop. This one question saves more weeks than any architecture decision.
3. **Name the ONE capability that makes someone switch.** Everything else is out of scope; add it to
   `Intake-Non-Features` rather than "later".
4. **What does this category expect as standard, and what is the upgrade?** Open **three real
   products in the same category** (install the trial, or read their feature list) and split what you
   see into two columns: the features **every one of them has** (table stakes — a POS without a
   receipt print is not a POS) and the features that are **optional or differentiating**. The first
   column is a P0 candidate; the second is P1/P2. Guessing this from memory is how a product ships
   complete-looking and unusable.

Record under §0 of the brief:

```
- Triage-Problem: [who + measurable loss per week]
- Triage-Spreadsheet-Test: [pass | FAIL — spreadsheet solves 80%, do not build]
- Triage-One-Capability: [the single differentiator]
- Triage-Domain-Baseline: [3-5 table-stakes features seen in 3 real products, with their names]
- Triage-Domain-Upgrade: [the optional/differentiating features, candidates for P1-P2]
```

If Triage-Spreadsheet-Test is `FAIL`, do not proceed to M04. Report it and stop.

---

## Recorded Fields (paste into PROJECT_STATE.md §1)

```
- Delivery: [solo | portfolio | client | internal]
- Team-Size: [1 | 2+]   # optional; default 1 (solo)
- Team-Confirmed-By: [real human name — required when Team-Size >= 2 on Large/Enterprise]
- Intake-Success-Metric: [measured outcome]
- Intake-P0-Features: [N] (list)
- Intake-Non-Features: [explicit exclusions]
- Intake-Time-Capacity: [X hrs/week x Y weeks = Z hrs]
- Intake-Sensitive-Data: [no | auth-only | yes]
- Intake-Integrations: [none | comma-separated list]
- Intake-Branch-Hierarchy: [no | yes]
- Intake-Compliance: [none | baseline privacy (UU PDP); formal assurance: none | baseline privacy (UU PDP); formal assurance: required — (specific external audit/certification/sector approval)]
- Intake-Legacy-Core: [yes | no]
- Intake-Status: [ANSWERED | UNKNOWN]
```

---

## Scope Pruning Rule

If `P0_Features × estimated_hours_per_feature > Time_Capacity`, the agent MUST:
1. Propose concrete feature cuts (rank by P0 impact).
2. WAIT for user approval.
3. NEVER proceed with an "escalation trigger" instead of cutting.
