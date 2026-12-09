# Data Migration Reconciliation Report

> Official document verifying legacy data transfer results, row count reconciliation, rejected rows list, and client data validity sign-off.

---

## 1. Migration Execution Metadata
- **System Name**: [Application Name]
- **Target Database**: PostgreSQL Staging (`staging.domainklien.com`)
- **Migration Executor**: [Your Name]
- **Execution Completion Date**: [YYYY-MM-DD]
- **Processed Source Files**: `[Source_File_Name_1.xlsx]`, `[Source_File_Name_2.csv]`

---

## 2. Quantitative Data Reconciliation Table

*(M08 gate enforces that `Source rows`, `Loaded rows`, and `Matched` agree per table once cleaned data is loaded; rows quarantined prior to load are listed separately in `rejected-rows.csv`.)*

| Table | Source rows | Loaded rows | Matched | Quarantined (`rejected-rows.csv`) | Reconciliation Status |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **`[table_1]`** | `[N]` | `[N]` | `[N]` | `[0]` | `[RECONCILED]` |
| **`[table_2]`** | `[N]` | `[N]` | `[N]` | `[0]` | `[RECONCILED]` |
| **TOTAL** | **`[N]`** | **`[N]`** | **`[N]`** | **`[0]`** | **`[RECONCILED]`** |

**Reconciliation Attestation**: `[PENDING — replace with RECONCILIATION PASSED (Zero Discrepancy) once all tables match]`

### 2b. Aggregate, Date-Range & Referential Integrity Checks

*(Row counts alone can still hide decimal/currency parsing errors, swapped `DD/MM` vs `MM/DD` dates, or silent enum coercion. Record at least one aggregate check per financial/transactional table plus orphan FK verification.)*

| Check | Target Table / Column | Source Value | Target Value | Variance | Status |
| :--- | :--- | :---: | :---: | :---: | :---: |
| **Financial / Qty SUM** | `[e.g. invoices.total_amount]` | `[source sum]` | `[target sum]` | `[0]` | `[MATCH / N/A]` |
| **Date Range (MIN / MAX)** | `[e.g. orders.created_at]` | `[min..max]` | `[min..max]` | `[0]` | `[MATCH / N/A]` |
| **Status / Enum Distribution** | `[e.g. orders.status counts]` | `[counts]` | `[counts]` | `[0]` | `[MATCH / N/A]` |
| **Orphan Foreign Keys** | `[all child FK columns]` | `0` | `[0]` | `0` | `[PASS]` |

---

## 3. Quarantined Rows Breakdown & Remediation

Any source rows that did not pass schema validation prior to load have been separated into **`rejected-rows.csv`** for client remediation.

### Validation Exception Categories:
1. **[Exception Category 1, e.g. Malformed Email Format ([N] Rows)]**: [Describe reason and remediation guidance.]
2. **[Exception Category 2, e.g. Missing Foreign Key Reference ([N] Rows)]**: [Describe reason and remediation guidance.]

> **Follow-up Action**: The `rejected-rows.csv` file has been handed over to the Client operational team. Corrected data can be re-imported or entered via application forms after sign-off.

---

## 4. Data Integrity Spot-Check

The Developer and Client PIC conducted random spot-checks on 10 data entries in the Staging interface:
- [ ] Full name, identification number, and document status match original data (PII masked on staging per UU PDP).
- [ ] Transaction dates and nominal values converted precisely without numeric distortion.
- [ ] Sample account login permissions function according to roles defined in the PRD.

---

## 5. Data Validity Sign-Off Sheet

By signing this document, the Client states that they have reviewed the data reconciliation results above and agree that:
1. Successfully imported data is accurate and valid for use in **User Acceptance Testing (UAT)** sessions.
2. Quarantined rows in `rejected-rows.csv` remain the Client's responsibility to correct or complete independently.

| Role | Name | Title | Date | Signature |
| :--- | :--- | :--- | :--- | :--- |
| Client Single PIC | [Client PIC Full Name] | [Client PIC Title] | [YYYY-MM-DD] | [Signed via email / meeting] |
| Solo Developer | [Your Name] | Independent Lead Engineer | [YYYY-MM-DD] | [Signed] |

---

## 6. Recurring Controls (only if the pipeline keeps running)

This report reconciles **once**. A live billing, stock, or reporting pipeline needs the numbers to keep matching after the sign-off — and that is where the failures happen, because nobody is watching.

| Field | Value |
| :--- | :--- |
| **Control objective** | <the one measure that must stay true, e.g. "daily invoice total = payment gateway settlement total"> |
| **Acceptable variance** | <absolute or % — stated **before** the first run> |
| **Exception owner** | <named person, and where an exception is routed> |
| **Cadence** | <daily / weekly / monthly, and at what time> |
| **Evidence per period** | <the query or report that reproduces the check, and where it is stored> |

**The variance must be chosen before the first run.** A threshold set after a miss is not a control — it is a rationalisation with a number attached.

**Three shortcuts to reject**, quoted as they are usually said:

| Rationalisation | Why it fails |
| :--- | :--- |
| *"The logic is simple enough to trust"* | Simple logic with one wrong join silently doubles a total; simplicity is not evidence |
| *"A small variance is probably fine"* | "Small" was not defined before the run, so it cannot be distinguished from a real drift |
| *"The total matched once, so we're done"* | One match proves the pipeline worked once; it says nothing about tomorrow's data |

**Per-period evidence must be reproducible.** A screenshot proves a number was seen; a saved query with a run date proves the number can be re-checked. Store the query, not the picture.
