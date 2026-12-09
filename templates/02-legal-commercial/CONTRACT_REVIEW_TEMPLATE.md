# Counterparty Contract Review Worksheet

> **Drafting aid only — not legal advice or legal approval.** Have a qualified lawyer review legal interpretation, enforceability, unfamiliar jurisdictions, and material/high-severity issues before signing. A `GREEN` status is not a safety certification or permission to sign.

## 1. Review context

- Project / `PROJECT_STATE.md`:
- Document name and type (contract, NDA, amendment, other):
- Counterparty:
- Party this project represents:
- Document version / date received:
- Governing law / venue stated (or `not stated`):
- Review date / reviewer:
- Related SOW, scope version, and negotiation playbook:
- Overall routing status: `NOT REVIEWED` / `GREEN` / `YELLOW` / `RED`

`GREEN` = routine findings for authorized human confirmation. `YELLOW` = owner and/or counsel review needed. `RED` = hold signature and escalate. These labels only route review; none means legally safe or approved. Do not sign until the authorized human has decided and required counsel review is complete.

## 1b. Solo / Vendor Clause Screening Baseline (MSA / SOW / Counterparty Paper)

Read the entire agreement holistically before flagging clauses (clauses interact — e.g., an uncapped indemnity or broad carve-out can silently nullify a liability cap). Check for missing exhibits, blank schedules, and these 8 core risk areas:

| Clause Area | What to Verify (Developer / Vendor Lens) | Instant `RED` Escalation Triggers |
| :--- | :--- | :--- |
| **Limitation of Liability** | Aggregate cap aligned to fees actually paid; mutual exclusion of indirect/consequential/lost-profit damages | Uncapped liability, asymmetric cap, or broad carve-outs (`"any breach of Section X"`) that gut the cap |
| **Indemnification** | Scoped tightly (e.g., third-party IP infringement caused by deliverable); right to control defense; subject to liability cap | Unilateral indemnity for `"any breach"`, indefinite survival, or no right to control defense |
| **IP & Background Toolkits** | Pre-existing/background IP, boilerplates, and reusable libraries stay Developer-owned (licensed as embedded); client ownership transfers only after 100% payment; OSS retains original licenses | Broad work-for-hire assignment capturing pre-existing toolkits, or unrestricted perpetual feedback grants |
| **Data Protection (DPA)** | Clear controller/processor roles, breach-notice window aligned to statutory rules (e.g., UU PDP), sub-processor notice, deletion/return on exit | Personal data processed with no DPA, or impossible audit/security obligations |
| **Term, Renewal & Exit** | Cure period for termination for cause; termination for convenience triggers prorata payment + non-refundable DP | Silent auto-renewal with short notice (`< 60 days`) or termination for convenience with zero payment for completed work |
| **Payment & Suspension** | Clear Net days, late-fee terms, right to pause delivery/staging on overdue invoices or client dependency delays | Pay-when-paid contingencies or unlimited withholding on subjective acceptance |
| **Hidden Restrictions** | Check for non-compete, non-solicit, exclusivity, or broad residuals clauses | Any non-compete, client-industry exclusivity, or broad residuals clause blocking future freelance/SaaS work |
| **Scope & Exhibits** | Every referenced exhibit/schedule/SLA is attached and reconciles with approved `SCOPE_STATEMENT.md` | Referenced SLA/security exhibit missing, unattached, or incorporates changing URL terms unilaterally |

## 1c. Inbound NDA 10-Point Triage Checklist

When the counterparty sends their own NDA, verify all 10 points before routing:

- [ ] **1. Direction fits context**: Mutual NDA for two-way discovery/build (never unilateral against the developer when both share IP/code).
- [ ] **2. Scoped definition**: Confidential Information is reasonably scoped (not `"all information of any kind, whether marked or not"`).
- [ ] **3. Reasonable care & use limit**: Standard of care matches own confidential assets; use limited to the stated project purpose.
- [ ] **4. All 5 standard carve-outs present**: (a) public domain, (b) prior possession, (c) independent development, (d) rightful third-party receipt, and (e) legally compelled disclosure (with prior notice where legally permitted).
- [ ] **5. Permitted disclosures**: Allows sharing with necessary contractors, advisors, and sub-processors bound by similar confidentiality.
- [ ] **6. Reasonable duration**: 1–3 year agreement term and 2–5 year survival (avoid perpetual confidentiality on non-trade-secret info).
- [ ] **7. Return/destruction + backup exception**: Allows retaining copies required by law, tax compliance, or routine automated backups.
- [ ] **8. Balanced remedies**: Injunctive relief is standard; reject pre-set liquidated damages/penalties inside an NDA.
- [ ] **9. Zero hidden riders**: No embedded non-compete, non-solicitation, exclusivity, standstill, IP license/assignment, broad residuals, or invasive audit rights.
- [ ] **10. Consistent jurisdiction**: Reasonable commercial governing law and venue matching the relationship.

> **Inbound NDA `RED` triggers**: wrong direction (unilateral when mutual needed), missing *independent development* or *legal compulsion* carve-out, embedded non-compete/non-solicit/exclusivity/IP assignment, perpetual non-trade-secret lock, or liquidated damages.

## 1d. Open-Source License & Vendor AI Terms Screening (Modern Software Checks)

Apply before locking any client SOW or commercial SaaS stack:

- **OSS License vs Deployment Model**: read actual `LICENSE` files (never trust stale package metadata or assume `unknown` is permissive) and verify pinned versions of relicensed tools (e.g., Redis, MongoDB, Elastic, HashiCorp).
  - **Permissive** (`MIT`, `BSD`, `Apache-2.0`, `ISC`): preserve license text & `NOTICE`/attribution.
  - **Weak / Strong Copyleft** (`LGPL`, `MPL` vs `GPL`, `AGPL`): obligations depend on deployment — `AGPL` triggers over the network even for hosted SaaS; `GPL`/`LGPL`/`MPL` trigger on distributed binaries/client code handoffs. Flag strong copyleft or unknown licenses for attorney review or replace before shipping closed-source client deliverables.
  - **Non-OSI Source-Available** (`SSPL`, `BUSL`, `Elastic License`, `Commons Clause`): **not** open source — inspect commercial and competing-service restrictions explicitly.
- **Vendor AI / LLM API Terms** *(a DPA alone does not cover AI rights — review full service terms/AI addendum, never just the Acceptable Use Policy)*:
  - Verify explicit **no-training-on-inputs** commitment, input confidentiality (no surprise human/quality-review carve-outs), model-change/version-pinning notice, output IP ownership, and AI-output liability caps.
  - **Stacked-Vendor Accountability**: when consuming a model via a reseller/cloud host or SaaS wrapper (e.g., model-on-cloud), check **both** contracts so upstream no-training guarantees flow down and neither vendor silently disclaims responsibility for the other.

## 2. Clause findings

Use one row per material finding. Cite the clause and page; summarize the source faithfully instead of reproducing more text than needed. Anchor Severity qualitatively to contract exposure (`Low`: `<1%` deal value · `Medium`: `1–5%` · `High`: `5–25%` or regulatory scrutiny · `Critical`: `>25%` or personal/existential liability — immediate `RED` hold + outside counsel). Severity and likelihood are triage aids, not a legal conclusion.

| Clause / page | Issue and practical impact | Severity (low / medium / high) | Likelihood (low / medium / high / unknown) | Preferred position | Fallback / minimum acceptable position | Route / owner / status |
|---|---|---|---|---|---|---|
| | | | | | | |

If the approved playbook does not state a position, write `UNKNOWN — ask owner/counsel`. Do not infer legal terms, acceptability, or fallback positions.

## 2b. Negotiation Priority Tiers (Before Sending Redlines)

Group proposed edits so negotiation stays focused instead of fighting every minor clause equally:
- **Tier 1 — Deal-Breakers (Walk-Away)**: [e.g., liability cap, background IP carve-out, hidden non-compete]
- **Tier 2 — Strong Trade-Offs (Negotiate with Fallback)**: [e.g., payment Net days, auto-renewal notice window, mutual indemnity]
- **Tier 3 — Concessions (Yield to Close Faster)**: [e.g., minor wording preferences, non-material notice formatting]

> **Surgical Redline Granularity**: edit at the smallest unit that achieves the playbook position (**word → phrase → subclause**), never wholesale clause rewrites that stall counterparty approval and discard acceptable drafting.

## 3. Decision and follow-up

- Questions for the authorized project owner:
- Questions requiring qualified counsel:
- Proposed edits or counterparty response (draft only):
- Decision / disposition for each finding:
- Decision made by (authorized human):
- Counsel consulted and date, if applicable:
- Signature hold lifted by authorized human on (if applicable):
- Links to final reviewed document and negotiation record:

This worksheet records review and routing only. It does not amend the agreement, provide legal advice, or authorize signature.
