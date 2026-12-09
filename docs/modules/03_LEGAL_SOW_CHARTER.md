# Module 03: [COMMERCIAL GATE] Legal SOW, DP, & Single PIC Agreement

> **Templates to copy**: `templates/01-discovery-commercial/SOW_CONTRACT_CONSOLIDATED_TEMPLATE.md` (Medium/Large) · `templates/02-legal-commercial/SOW_SMB.md` · `CHANGE_REQUEST_TEMPLATE.md`

> ⚠️ **LEGAL DISCLAIMER**: General SDLC guidance, NOT legal advice. AI-drafted contracts are operational drafts **requiring professional legal review before signature**.

**Purpose**: BLOCKING commercial gate for client projects. **Not a single line of code or detailed design before this gate passes.** Binds `SCOPE_STATEMENT.md` into an enforceable agreement, secures the Down Payment (DP), locks a Single PIC, and establishes the CR protocol. For Solo SaaS / internal tools without an external paying client, this gate is **FORMALLY WAIVED** (no fictitious clients or fake DP transfers; record `WAIVED (Self-Initiated)` in `PROJECT_STATE.md`); development proceeds directly to Module 04.

---

## 1. Execution Rules

### Step 1 — Contract Model
- **Authority Enforcement on DP**: AI agents are **STRICTLY FORBIDDEN** from asserting or ticking `[x] DP Cleared` autonomously (per `docs/AUTHORITY.md`). Only the human developer may tick the DP box after directly verifying their bank statement or payment settlement.
- **Small Client Streamlining**: For Small Fast-Track client projects (< Rp 15M / ~$1,000), use `SOW_SMB.md` as a lightweight 1-2 page agreement focusing strictly on scope, 50/50 payment, single WhatsApp/email PIC, and revision boundaries.

### Step 2 — Payment Milestones (never 100% on delivery)
| Milestone | Condition | % | Prerequisite |
|---|---|---|---|
| M1 (DP) | Signing & initiation | **30%** | Agreed SOW & Charter |
| M2 (Staging) | Core P0 flows live on staging | **40%** | Demo before UAT |
| M3 (Final) | UAT pass, pre-handover | **30%** | Sign-off; paid before DNS & BAST |

Percentages must sum to exactly 100%. Standard = **30/40/30**; **50/50** only for Small fast-track client projects.

### Step 3 — Single PIC Rule
Record the operational PIC's name, title, email, phone, approval scope and **one official communication channel**; record the authorised contract signatory separately (one person may hold both). A backup approves only inside the Client's written delegation. Record UAT and change-request authority explicitly. Review SLA: max 3 business days.

### Step 3a — Contract Baseline and Data Handling
Before signature, reconcile every deliverable, exclusion, milestone, acceptance test, dependency and payment trigger against the approved `SCOPE_STATEMENT.md` version, and record that version/date in the SOW — any difference is corrected or approved through a documented CR. If personal data is processed, complete the DPA fields (categories, purpose, duration, subprocessors, processing locations, cross-border access/transfers) and get professional legal review plus signatures **before** processing starts; log `DPA signed` or `DPA N/A — no personal data processed`. Legal deadlines stay subject to counsel review for the applicable jurisdiction.

### Step 3a-bis — Signature block and clause substance (gate-enforced)

The gate refuses two states it used to accept silently:

- **An unsigned contract.** Every `Name:`, `Title:`, `Date:` and `Signature:` line must be filled in
  for both parties. Blank underscore lines mean nobody signed, so M03 fails. The gate cannot tell
  whether a signature is authentic — only whether one was recorded.
- **Name-only clauses.** Each named clause (Limitation of Liability, IP, Revision Limits, Deemed
  Acceptance, Third-Party Accounts) needs **at least 25 words**. `Capped at fees paid.` satisfied the
  old keyword check while limiting nothing.

### Step 3b — Counterparty Paper Review (conditional)
Only when the client or vendor supplies its own contract, NDA or terms. Otherwise record `N/A`. Use `templates/02-legal-commercial/CONTRACT_REVIEW_TEMPLATE.md`: read the whole document holistically before flagging issues, apply its **8-area clause screening baseline** (or **10-point inbound NDA triage checklist**), screen **OSS dependency licenses against the deployment model** (`AGPL`/copyleft/non-OSI) and **Vendor AI terms** (no-training, stacked-vendor flow-down — a DPA alone is insufficient), record document version/date, parties, your represented party, governing law and the project playbook; cite clause/page for each material clause against that playbook, calibrate severity to % contract exposure, group proposed **surgical redlines** (word → phrase → sentence) into **Tier 1 (Deal-Breaker) / Tier 2 (Trade-Off) / Tier 3 (Concession)**, and state the issue in plain language with severity, likelihood, preferred position and fallback. Missing approved position → `UNKNOWN — ask owner/counsel`; never invent a legal position. Route findings `GREEN` (routine, human confirms) / `YELLOW` (owner and/or counsel) / `RED` (hold signature, escalate) — the label routes review, it does not certify the document. A qualified lawyer must review legal interpretation; the agent's review is preparation, not legal advice.

### Step 4 — Legal Protection Clauses
1. **IP & Background IP Carve-Out**: deliverable source code, credentials, and licenses remain the Developer's property until 100% of milestones are paid; pre-existing Developer toolkits, boilerplates, and reusable libraries remain Developer-owned (licensed perpetually to the Client only as embedded in the deliverable), and OSS dependencies stay under their original licenses.
2. **Limitation of Liability**: no indirect damages / lost profit / breach-from-client-negligence liability; capped at total contract value actually paid.
3. **CR Mechanism**: any feature outside `SCOPE_STATEMENT.md` → CR sheet: `Fee = Estimated Hours × Hourly Rate` + release extended by X days.
4. **Deemed Acceptance**: no client feedback for 7 calendar days post-demo = milestone accepted (anti-ghosting; **HUMAN-ONLY** — only the human developer may invoke or assert Deemed Acceptance per `docs/AUTHORITY.md` §3 #10, and never when active unresolved P0/P1 defects remain).
5. **Revision Limits**: cap design revisions and UAT cycles (max 2 UAT rounds per contract).
6. **Third-Party Accounts**: hosting, WhatsApp APIs, gateway accounts registered under the **Client**, never on developer credit cards.
7. **Project Suspension & Kill Fee**: Overdue dependency or payment >10 calendar days suspends development and staging access; resuming requires a 5% administrative restart fee. Client termination without Developer default renders DP strictly non-refundable and completed TODO tasks billable prorata.
8. **Governing Law & Dispute Resolution (Jurisdiction)**: Disputes resolved via good-faith mutual deliberation (musyawarah) within 30 days. If unresolved, legal venue is bound strictly to the **District Court (Pengadilan Negeri) of the Developer's domicile**, shielding the solo engineer from out-of-town litigation costs.

---

## 2. Scale & Document Hierarchy

| Aspect | Spike / PoC & Small (Fast-Track) | Medium (B2B/Agency) | Large & Enterprise (Phased Build) | Enterprise (Non-Delegable / Advisory) |
|---|---|---|---|---|
| Format | Waived / `SOW_SMB.md` | Consolidated SOW | MSA + phased SOW per wave (`SOLO-CAPACITY-RISK-ACCEPTANCE.md` or human-confirmed `Team-Size: 2+`) | Consulting Agreement (`A00`) |
| Legality | None / e-signature | e-Meterai Rp 10k / wet ink | Legal review + e-Meterai | Procurement + Net 30 |
| Payment | None / 50/50 | 30/40/30 | 30/40/30 per pkg / wave | Retainer / Net 30 |
| NDA | None / Clause suffices | **MANDATORY** | Mutual NDA + UU PDP | Mutual NDA + DPA |

**Delivery routing (the gate reads only this field)**: `solo` / `portfolio` / `internal` in `docs/pm/PROJECT_STATE.md` → gate **WAIVED** (record `WAIVED (Self-Initiated)`; complete the Solo SaaS Charter — no SOW, no DP, never a fabricated client). `client` → **always enforced** (never use `BYPASS` on `Delivery: client`). Undeclared → fail-closed.

Hierarchy on conflict: **MSA** (enduring principles) > **SOW** (deliverables, milestones, payments) > **DPA** (UU PDP roles, breach notice) > **NDA**.

**Enterprise routing**: a **legacy-core replacement** or an **explicit formal external audit/certification/sector approval obligation** (OJK/BI/ISO 27001/PCI-DSS/HIPAA/external audit) at any size is **non-delegable** → hard block (`exit 2`), route to `A00` Consulting Agreement (no solo coding). Baseline privacy duties, including UU PDP, still require appropriate delivery safeguards but do not by themselves trigger `A00`. A **capacity-only `Large` (16–25 P0) or `Enterprise (Phased Build)` (>25 P0 in Release Waves ≤15 P0/wave) scope with no non-delegable obligation** may take a phased development SOW, provided `docs/pm/SOLO-CAPACITY-RISK-ACCEPTANCE.md` is human-signed (`exit 5`) or `Team-Size: 2+` is confirmed via `Team-Confirmed-By:` (`exit 0`).

---

## 3. Output Artifacts

Written to **`contracts/`** or **`docs/pm/`** (gate accepts either path per file). Exact template paths: deep-dive §5.

1. **`SOW_CONTRACT.md`** — Charter (Part I, baseline dates) + SOW (scope, fees, milestones, Single PIC, clauses). Its **M03 Gate Confirmation Log** footer carries the DP receipt (STEP 3).
2. **`NDA.md`** — mandatory Medium+ before client data access; optional Small.
3. **`DATA_PROTECTION_ADDENDUM.md`** — when personal data is processed (UU PDP 27/2022).
4. **`change-requests/CR-*.md`** + **`FINANCIAL_TRACKING.md`** — one CR sheet per approved change; burn tracked from day one.
5. **`SOLO_SAAS_CHARTER.md`** — Solo SaaS / internal only, in place of the SOW.
6. **`PROJECT_STATE.md`** — updated `M03` row + the `Delivery` field that routes the gate.
7. **`CONTRACT_REVIEW_<document>.md`** — conditional review worksheet when counterparty paper is reviewed; record findings and their disposition, including counsel escalation where needed.

---

## 4. Gate Exit Criteria

PASSED if and only if:
- [ ] `docs/pm/SOW_CONTRACT.md` (including Part I: Project Charter) approved
- [ ] Contract signed by Client and Developer (or approved internally for solo products)
- [ ] Client Single PIC officially designated
- [ ] Operational approval authority and authorized contract signatory recorded; any backup delegation documented
- [ ] SOW scope and acceptance terms reconciled against the approved scope version
- [ ] DPA signed before personal-data processing, or explicit `N/A` recorded when none is processed
- [ ] If counterparty paper was reviewed, findings and disposition are recorded; review status does not replace the signed agreement or required legal review
- [ ] **Down Payment (Milestone 1) received and confirmed in the Developer's bank account** (or self-budget allocated for internal projects)

---

## 🛑 [GATE] EXIT & MANDATORY STOP PROTOCOL

### STEP 0 — File Existence Check (BLOCKING)
For client delivery, one of `contracts/SOW_CONTRACT.md`, `docs/pm/SOW_CONTRACT.md`, `contracts/SOW_SMB.md`, or `docs/pm/SOW_SMB.md` must exist. If none: **STOP IMMEDIATELY** — no validation, no summary, no DP prompt. Report `CRITICAL ERROR: SOW_CONTRACT.md file was not created. Module 03 FAILED - cannot proceed to Module 04.` and END TURN. (Solo SaaS / internal: skip STEP 0–1; the charter replaces the SOW and the gate is `WAIVED`.)

### STEP 1 — Content Validation & DP Confirmation
1. No Module 04 (design) work before this gate passes — DP confirmed or BYPASS recorded (contractual stop, SKILL.md rule 3).
2. Checklist:
   - [ ] Milestone structure documented (or BYPASS flag for internal).
   - [ ] Part I (Project Charter) present with baseline dates (or WAIVED for Solo SaaS).
   - [ ] Single PIC with official contact info and a Back-up PIC (client projects).
   - [ ] Limitation of Liability present, capped at fees received.
   - [ ] Project Suspension & Kill Fee documented (overdue >10d pause, non-refundable DP).
   - [ ] Governing law and developer-domicile jurisdiction clause locked.
3. Present the summary: go-live date, milestone schedule and DP amount (or internal flag), risk boundaries.

### STEP 2 — Gate Verification (MANDATORY)

```
[PASTE RAW OUTPUT OF: ./scripts/gates/validate-gate.sh M03 (or .\scripts\gates\validate-gate.ps1 M03)]
```

**MANDATORY**: execute `./scripts/gates/validate-gate.sh M03` (or `.ps1`). Exit 1 = incomplete — fix and re-run. **Do not proceed to Module 04 until DP is confirmed** (or bypassed for Solo SaaS).

### STEP 3 — STOP: Down Payment Confirmation Prompt

```
📋 Commercial Gate: Down Payment Confirmation

The SOW and PROJECT_CHARTER documents are complete.

❓ Has the Down Payment of [Rp X] been received in your bank account?

Reply: "DP RECEIVED" / "SUDAH TRANSFER" / "PAID" to proceed to Module 04 (UI/UX Design)
      (Explicit payment receipt confirmation required; casual "ok" is not accepted as payment proof)
Reply: BELUM / NO / NOT YET if still awaiting transfer

(Self-initiated product / Solo SaaS — NEVER for `Delivery: client`: reply BYPASS to record commercial gate as WAIVED)
```

**Payment matching**: CONFIRMED = "dp received", "sudah transfer", "paid", "lunas dp" · WAITING = "belum", "no", "waiting" · BYPASS = "bypass", "skip", "solo saas" (only valid when `Delivery:` is `solo`/`portfolio`/`internal`; `Delivery: client` can NEVER use `BYPASS`). Casual filler ("ok", "lanjut") never counts as DP confirmation.

After confirmation, log it in the `SOW_CONTRACT.md` footer:
```markdown
## Gate Confirmation Log
- **DP Confirmed**: [YYYY-MM-DD HH:MM WIB]
- **Confirmed By**: [User Name]
- **Next Module**: 04 (UI/UX Design & Prototyping)
```
Then wait for explicit user approval before Module 04.
