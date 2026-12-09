# Idea Brief & Feasibility Scorecard

> Initial idea screening document to validate technical, operational, and commercial feasibility prior to formal specification design.

---

## 1. Project Metadata
- **Idea Name / Project Codename**: <product name, e.g. AutoLegalDoc>
- **Initiator / Solo Dev**: [Your Name]
- **Evaluation Date**: [YYYY-MM-DD]
- **Initial Target Scale**: <Small (MVP) / Medium (SaaS) / Large / Enterprise>
- **Delivery Model**: <Bespoke Freelance / On-Premise / Academic / Proprietary Internal / Open-Source / Commercial SaaS>
- **Monetization Model**: <Fixed Contract Price / One-Time License / Free & Non-Commercial / Recurring Subscription / Waived>
- **Industry Archetype**: <Acronym> - <Full Archetype Name> (from references/taxonomy/SYSTEM_ARCHETYPES_250.md)
- **Catalog Benchmark**: #<1-1000> - <Catalog Entry Name> (from references/taxonomy/PROJECT_CATALOG_1000.md)

---

## 2. Idea Summary (Elevator Pitch)
> **Formula Format**: For **<Target User>** who experience **<Specific Problem>**, **<Product Name>** is a **<Software Category>** solution that delivers **<Core Benefit / Unique Value>**, unlike manual/existing alternatives because **<Differentiating Advantage>**.

- **Elevator Pitch**:
  *<Write a 1–2 sentence summary following the formula above>*

---

## 3. The 3-Filter Triage & Market Validation

### 3.0 Premise Testing & Assumption Register (Riskiest Assumption First)
*Do not accept problem statements in the brief at face value. Scan the idea across Value/desirability, Usability, Viability, Feasibility, Go-to-Market, and Team/operations; add Regulatory when relevant. Reuse M00 assumption IDs and the shared ledger when one exists.*

Rank each premise on **Impact if false** and **Uncertainty** (High / Medium / Low). Test High-High premises first; break ties by decision impact, then by how quickly credible evidence can be obtained. Add only decision-critical premises here and link broader tracking to the shared assumption ledger.

| ID | Risk lens | Core Premise / Assumption | Impact if false | Uncertainty | Evidence / context needed | Cheapest credible probe + timebox | Success / failure threshold | Status / decision |
|:---|:---|:---|:---|:---:|:---|:---|:---|:---|
| PREM-01 | Value | <Users have a costly, recurring problem they actively address> | <Product has no demand> | High | <Past workaround, frequency, cost; sample/context> | <5 interviews; 2 days> | <e.g. ≥3/5 show recurring behavior and quantified cost> | <Open / result / decision> |
| PREM-02 | Viability / GTM | <Buyer can pay and is reachable through a viable channel> | <Cannot acquire or monetize users> | High | <Buyer authority, price commitment, channel access> | <Buyer interviews or channel test; 3 days> | <State a measurable threshold before running> | <Open / result / decision> |
| PREM-03 | Feasibility / Regulatory | <One developer can deliver the core loop within constraints> | <Cannot ship or operate legally> | High | <Technical unknown, approval or rule to verify> | <Spike or primary regulatory source check; 1–2 days> | <State a pass/fail condition before running> | <Open / result / decision> |

An experiment is ready only when it names the assumption ID, falsifiable hypothesis, target/sample and context, probe, timebox, success and failure thresholds, and the decision each result would trigger. Record observed evidence and the decision against the same ID. An inconclusive result remains open; a prototype or test plan alone is not evidence.

> **Gate rule**: If a high-priority premise crosses its stated kill threshold, stop or pivot before architecture. Do not change the threshold after seeing the result. Always separate **"can be built"** from **"should be built"** and name **one primary kill-risk (`R1`)** above supporting risks.
>
> **Demand Strength Ladder (for feature / scope-change proposals)**: `L0` founder anxiety or competitor-copying · `L1` single user ask · `L2` repeated asks with no behavior proof · `L3` verified workflow blocker · `L4` revenue or retention blocker. Immediate build commitment is normally justified only at **L3–L4** (likes, compliments, and TAM headlines are not demand).

---

### 3.1 Problem Statement, HMW Framing & Research Methodology
- **Primary Problem**: <Explain the user's biggest pain point today with concrete numbers>
- **How Might We (HMW) Framing**: <"How might we solve X for user Y so that benefit Z, without friction W?">
- **Current Workarounds / Alternatives**: <How do they solve this problem now? Example: Manual Excel, expensive notary services, Google Drive templates>
- **Measurable Loss / Non-Resolution Impact**: <Quantified time or financial loss per month>
- **Research Methodology Disclosure**:
  - Sample Size ($N$): <e.g., N=52 total (10 interviews, 42 survey forms)>
  - Recruitment Channel: <e.g., Direct shop visits, WhatsApp merchant groups, organic search>
  - Potential Selection Bias: <e.g., Online forms over-index on tech-savvy business owners>
  - Pricing Question Formulation: <Must be pricing commitment question, e.g., "Would you pay Rp X/month?">

### 3.2 Competitor Landscape Benchmark (5–7 Competitors)
*Benchmark across direct, adjacent, and manual workarounds to verify uniqueness.*

| No | Competitor Name | URL / Type | Pricing Tiers | Core Features | Offline Mode? | Target Segment | Weakness / Gaps |
|:--:| :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| 1 | <competitor name> | Direct | <price> | <weakness> | <switch signal> | <segment> | <note> |
| 2 | <competitor name> | Direct | <price> | <weakness> | <switch signal> | <segment> | <note> |
| 3 | <adjacent product> | Adjacent POS/ERP | <price> | <weakness> | <switch signal> | <segment> | <note> |
| 4 | <adjacent product> | Adjacent | <price> | <weakness> | <switch signal> | <segment> | <note> |
| 5 | <Manual Workaround 1>| Excel / Sheets | Free | Custom formulas | Yes | All | Error-prone, no audit |
| 6 | <Manual Workaround 2>| Paper Ledgers | Low | Notes, receipts | Yes | Micro | Discrepancy, lost data |
| 7 | <Manual / Substitute 3>| WhatsApp / Chat | Free | Ad-hoc text/voice notes | Yes | Micro | Lost messages, no structured records |

**Uniqueness Claim Verification**:
- Stated Differentiator: <e.g., Retail: "Inventory-centric bookkeeping without hardware at Rp 99k/mo"; CRM: "WhatsApp-native lead pipeline with automated SLA alerts"; CMS: "Headless Markdown publishing with live SEO diffing">
- Claim Verification Status: <Verified Unique / Reframed (competitor X already provides Y)>

### 3.3 Core User Loop (3-Step Primary Flow)
1. **Step 1 (Input)**: <User Action / Trigger, e.g., Cashier scans barcode / types SKU>
2. **Step 2 (Process)**: <System Mutation, e.g., Retail: validates stock & decrements balance; CRM: recalculates pipeline & notifies team; CMS: renders preview & updates cache>
3. **Step 3 (Output / Value)**: <User Receives Value, e.g., Retail: receipt printed; CRM: deal stage locked & task assigned; CMS: article published live>

### 3.4 Extreme Scope Pruning (The MVP Razor)

| Features in First Release (In-Scope MVP) | Dropped / Deferred Features (Out-of-Scope) |
| :--- | :--- |
| • <Core Feature 1: Primary CRUD & Core Workflow> | • <Deferred: Advanced real-time multi-node sync (Phase 1.5)> |
| • <Core Feature 2: Audited status mutation / state history> | • <Deferred: AI recommendation / automated copilot (Phase 2)> |
| • <Core Feature 3: Essential reporting / basic document export>| • <Deferred: Multi-gateway billing / custom white-label (Phase 2)> |

### 3.5 MVP Razor & Root Cause Validation Gate (MANDATORY)
- **Root Cause Breakdown (80/20 Analysis)**:
  - Primary Root Causes (≈ 80%): <Dominant bottleneck: e.g., Retail: unrecorded shrinkage; CRM: unassigned leads; CMS: manual review delay>
  - Secondary Root Causes (≈ 20%): <Secondary friction: e.g., sync latency, notification formatting, cosmetic UI>
- **Solution-Problem Alignment**: Does MVP Razor solve ≥ 70% of the primary root cause? `<YES / NO>`
  - *Mitigation if NO*: <Reframe MVP Razor to address dominant cause>
- **Target Segment Feasibility**:
  - <segment name> → Fits MVP model: `<YES>`
  - <Segment 2: e.g., Adjacent Persona requiring unbuilt complex feature> → `<NO - DROPPED FROM MVP OR UPGRADE FEATURE>`

### 3.6 Pre-mortem (Before Feasibility Decision)
*Imagine this project failed within 12 months. Name plausible causes before committing to the build; link each cause to an assumption or mitigation.*

| Plausible failure cause | Earliest observable warning | Linked assumption ID | Prevention / mitigation |
|:--|:--|:--|:--|
| <e.g., target users keep using their workaround> | <Behavior that would appear first> | <PREM-xx / ASM-xx> | <Smallest action that reduces exposure> |
| <e.g., acquisition channel cannot reach qualified buyers> | <Signal and time window> | <PREM-xx / ASM-xx> | <Test a fallback channel> |
| <e.g., external approval blocks launch> | <Approval milestone missed> | <PREM-xx / ASM-xx> | <Fallback or early application> |

---

## 4. Solo Developer Feasibility Scorecard (Stricter Reality Scoring)

*Rate each dimension from 1 (Very Poor / Unfeasible) to 5 (Excellent / Highly Feasible)*

> The 4 machine fields below this table mirror it. Fill them with the same numbers — the gate reads only those lines.

| Feasibility Dimension | Score (1–5) | Confidence | Solo Developer Analysis, Reality Checks & Mitigations |
| :--- | :---: | :---: | :--- |
| **1. Technical Feasibility** (`Technical`) | [ ] / 5 | ✅ / 🔶 / ❓ | <CRUD vs Offline-write / async sync. Delta ledger vs LWW. Offline+Real-time capped at 3/5. Build vs Buy applied: non-core commodity utilities requiring >40h must adopt 3rd-party/libraries, not custom built.> |
| **2. Operational Feasibility — Solo Effort** (`Operational`) | [ ] / 5 | ✅ / 🔶 / ❓ | <Epic sum + 20% buffer + scale-adjusted non-dev overhead matches timeline claim within 20%?> |
| **3. Regulatory & Legal Feasibility** (`Regulatory`) | [ ] / 5 | ✅ / 🔶 / ❓ | <UU PDP compliance planned (Privacy Policy, ToS, DPA, Disclaimers). Zero unsubstantiated marketing claims.> |
| **4. Commercial Feasibility — Unit Economics** (`Financial`) | [ ] / 5 | ✅ / 🔶 / ❓ | <Pricing commitment discounted 15-25%? COGS 10-20% ARPU? Break-even modeled? LTV:CAC ≥3:1?> |
| **OVERALL AVERAGE SCORE** | **[ ] / 5** | — | *(Total score divided by 4; `GO` requires average ≥ 3.5, else use `CONDITIONAL_GO`)* |
| **MITIGATION PLAN** (required when the decision is `CONDITIONAL_GO`) | — | — | <State on its own line as `Mitigation: <what you will do about the weakest dimension>`. A `CONDITIONAL_GO` without this line fails the gate.> |

### Machine Validation Summary (M01 Feasibility Scores & Decision)

```text
Feasibility-Score-Technical: <fill 1.0-5.0>
Feasibility-Score-Operational: <fill 1.0-5.0>
Feasibility-Score-Regulatory: <fill 1.0-5.0>
Feasibility-Score-Financial: <fill 1.0-5.0>
Feasibility-Evidence-Technical: <cited data: sample size, x/y observed, measured loss>
Feasibility-Evidence-Operational: <epic hours vs capacity, or scope count>
Feasibility-Evidence-Regulatory: <which regime, whether any external audit applies>
Feasibility-Evidence-Financial: <price commitments x/y, COGS ratio of ARPU>
Feasibility-Decision: <GO | CONDITIONAL_GO | PIVOT | KILL | PROVISIONAL_PENDING_M00>
Mitigation: <what you will do about the weakest dimension; required when the decision is CONDITIONAL_GO, ignored otherwise>
```

> **A score of 4.0 or higher must cite a data point** on the matching `Feasibility-Evidence-*`
> line (sample size, x/y observed, a measured loss). The gate forces an unbacked 4.0 down to 3.0,
> which makes `GO` (average ≥ 3.5) unreachable — Confidence markers are trivial to fake, a cited
> number is not. A score of 3.5 or below needs no citation.

*(Key mapping: `Operational` = Bandwidth Feasibility, `Financial` = Commercial Feasibility. The machine validator rejects M01 if any dimension is missing, non-numeric, out of the 1.0-5.0 range, or < 3.0; if `GO` is declared with an average < 3.5 or `CONDITIONAL_GO` without a `Mitigation:` line (the scorecard's own checkbox form — e.g. a `CONDITIONAL_GO` checkbox row — is also accepted); or if the decision is `KILL`/`PIVOT`. `PROVISIONAL_PENDING_M00` is a valid halt: exit 4, no chain onward.)*

---

## 5. Technical & Bandwidth Cross-Check Details

### 5.1 Bandwidth Epic Breakdown Audit
- Total Must-Have Features: `<n>` features
- Raw Development Epic Sum: `<n>` weeks (CRUD: 1-2 days/feature using modern component scaffolding, Complex: 1-1.5 weeks/feature)
- Buffered Development Weeks (+20%): `<n>` weeks
- Non-Development Overhead (Small: 1w, Medium: 3-4w, Large: 6-7w): `<n>` weeks
- **Total Calculated Weeks**: `<n>` weeks (vs Initial Timeline Claim: `<Y>` weeks)
- Variance: `<Z>%` (Must be ≤ 20% or timeline claim must be adjusted)

### 5.1b Build vs Buy Triage Matrix (Commodity 40-Hour Rule)
*Differentiate custom differentiators from off-the-shelf utilities:*

| Component / Utility | Type (Core Differentiator vs Commodity) | Decision (BUILD / BUY-ADOPT) | Selected Tool / Library / Provider | Rationale (<40h solo effort or vendor cheaper than dev cost) |
|---|---|---|---|---|
| User Authentication & Sessions | Commodity | BUY / ADOPT | <Supabase Auth / Better-Auth / Lucia> | Building custom OAuth + session revocation exceeds 40h |
| Transactional Notifications | Commodity | BUY / ADOPT | <Resend / Twilio / WA Gateway> | Off-the-shelf delivery avoids SMTP IP warmup overhead |
| Core Business Calculation Engine | Core Differentiator | BUILD | <Custom In-House TypeScript Engine> | Primary intellectual property and market moat |

*Vendor & Lock-In Check (for every `BUY / ADOPT` row)*: verify **7 checks** before locking M01/M02 — functional edge-case fit, API/export portability, support responsiveness (check real docs/tickets), security & sub-processors (UU PDP alignment), vendor longevity, true TCO (subscription + integration + switching cost), and a clean **exit path** (standard export format, no blind multi-year auto-renew).

### 5.1c External Platform Approval & Lead-Time Audit
*Identify third-party approvals with ≥7 business days review lag to prevent launch blocking:*

| External Platform / API | Verification Requirement | Estimated Lead-Time | Submission Target Milestone | Operational Fallback if Delayed |
|---|---|---|---|---|
| Payment Gateway (Midtrans/Xendit Live KYC) | Individual / Corporate NPWP + Bank Account | 3–7 business days | M01 / M02 | Manual bank transfer confirmation via WhatsApp |
| WhatsApp Business API (Meta Cloud API) | Meta Business Verification + Legal Entity Docs | 14–21 business days | M01 / M02 | Transactional email notification via Resend |
| Apple Developer Program (iOS App Store) | Apple Developer ID / D-U-N-S Number | 7–14 business days | M01 / M02 | Responsive PWA installed via Safari browser |

### 5.1d Technical Spike & Sandbox POC Verification (If Novel/Unfamiliar Tech)
*When evaluating unfamiliar libraries, novel third-party APIs, or complex sync protocols, document the completed spike so the exploration is never re-litigated (the spike informs; an ADR decides):*
- **Spike Directory**: `spike/<spike-name>` or `poc/<poc-name>` (or `N/A - Standard Boring Stack`)
- **Specific Question Tested**: <e.g. Can Fabric.js handle 500 simultaneous vector shapes without frame drop on mobile?>
- **Time-Box (Allocated vs Actual)**: <e.g. 1 day allocated / 6 hours actual>
- **Approach & Evidence**: <What was tested + concrete code snippet, latency benchmark, or live API payload>
- **Spike Verdict**: <PROCEED / PROCEED WITH CONDITIONS / DO NOT PROCEED> — <Direct answer to the question>
- **Remaining Open Unknowns**: <What the spike did not prove yet>

### 5.2 Legal Compliance Checklist (UU PDP No. 27/2022 & Solo Guardrails)
- [ ] **Privacy Policy (Kebijakan Privasi)** planned (data collection, retention, deletion rights)
- [ ] **Terms of Service (Syarat & Ketentuan)** planned (liability limits, dispute resolution)
- [ ] **Payment Delegated**: Zero storage of raw cardholder / sensitive financial credentials (delegated to licensed gateway: Midtrans / Xendit / Stripe)
- [ ] **Data Processing Agreement (DPA)** planned for third-party cloud processors (Supabase/AWS)
- [ ] **Disclaimers**: Financial estimation / tax disclaimers formulated

### 5.3 Unit Economics Modeling
- Price / Subscription Tier: `Rp <amount> / month`
- Modeled COGS (10%–20% ARPU): `Rp <amount> / month` (server, gateway 2%, SMS/WhatsApp, monitoring)
- Realistic Conversion Rate: Survey Pricing Commitment `<p>%` × <0.15, 0.25> = `<expected>%` (Midpoint: × 0.20)
- Modeled Customer Lifetime: `<12–18>` months (accounting for SMB annual churn)
- Pre-Launch Estimated CAC: `Rp <amount>` (Proxy: channel ad clicks / conversion or outreach cost)
- Fixed Monthly Overhead (Managed DB, VPS/Container, Domain, Telemetry): `Rp <amount> / month`
- Break-Even Subscribers: (Fixed Overhead / (ARPU × Gross Margin %)) = `<Z>` active paying subscribers
- Estimated LTV : CAC Ratio: `<n> : 1` (Target: ≥ 3:1)

---

## 6. Post-Development Kill & Pivot Criteria

*Explicit thresholds reviewed at M06 Week 4 and Week 8:*

- **Kill Criteria (Halt Project)**:
  - Week 4 progress check: Working features <30% of planned milestone scope.
  - Beta testing: ≥ 50% of closed-beta users reject product value.
  - Infrastructure cost: Unit hosting and third-party API COGS exceeds **50% of ARPU** (healthy baseline is 10-20%).
- **Pivot Criteria (Restructure Scope)**:
  - Beta churn >50% in 30 days → Prune scope to single core interaction loop.
  - Timeline slip >30% → Freeze secondary features, ship online-only MVP.
  - Data sync conflict issues → Pivot to online-first PWA with optimistic UI.

---

## 7. Assigned Scale Classification Parameters

- **Selected Scale**: `<Small / Medium / Large / Enterprise>`
- **Selection Rationale**: <Complexity, data privacy exposure, concurrency, multi-tenancy requirements>
- **Target Development Timeline**: <Realistic calendar weeks based on epic audit>

---

## 8. Next Steps for Module 02: Discovery & Scope
1. <Discovery Question 1: E.g., Specific table schema for audit trail logs>
2. <Discovery Question 2: E.g., Fallback behavior when user network connection drops>
3. <Discovery Question 3: E.g., Exact legal wording for financial estimation disclaimer>
