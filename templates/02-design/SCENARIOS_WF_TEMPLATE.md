# WIREFLOW TEST SCENARIOS & USER FLOW SPECIFICATION (RUNBOOK)
## [WF-XX]: [Wireflow / Screen Feature Name] ([SCR-XX])

> **Module**: M04 · UI/UX & Prototyping (Handoff to M05 Architecture / M06 Implementation)  
> **Output Path**: `docs/specs/wireflows/[WF-XX]_SCENARIOS.md`  
> **Design Reference**: `docs/design/screens/[role]/[screen-file].html`  
> **Related Features**: **[F-XX]** ([P0/P1 Feature Name]), **[F-YY]** ([Related Feature])  
> **User Stories / Kanban**: `[ID-001]` ([Story/Epic Title])  
> **Access Role**: [Public / Member / Staff / Admin / Multi-Role]  

---

## 1. Screen Executive Summary & Visual Architecture

Screen **[WF-XX] (`[SCR-XX]`)** serves as [description of functional purpose and role in the system flow].

Architectural and layout principles:
1. **[Principle 1, e.g., Single Entry Point / Clean Data Density]**: [Explanation]
2. **[Principle 2, e.g., RBAC Boundary & Data Masking]**: [Action restriction explanation]
3. **[Principle 3, e.g., Feedback & Graceful Fallback]**: [Interaction explanation]

```text
┌──────────────────────────────────────────────────────────────────────────────────┐
│                           [WF-XX] SCREEN ARCHITECTURE WORKBENCH                  │
├────────────────────────────────────────┬─────────────────────────────────────────┤
│ 1. LEFT / PRIMARY PANEL                │ 2. RIGHT / DETAIL PANEL                 │
│    • Component A (Nav / Filters)       │    • Component B (Data Grid / Form)       │
│    • Action Bar                        │    • 5-State Indicators (Empty/Error)   │
└────────────────────────────────────────┴─────────────────────────────────────────┘
```

---

## 2. Baseline Data Matrix (Fixture Testing)

> **Anti-Slop Law (Mandatory Multi-State & Domain Data)**:
> "Sunny-Day Only" scenarios and generic placeholder personas ("John Doe", "Lorem ipsum", "Product A", "example.com") are STRICTLY PROHIBITED. Every wireflow document MUST cover:
> 1. **Happy Path**: Nominal success flow with realistic domain-specific data.
> 2. **Sad Path (Validation & Input Error)**: Submitting empty/invalid fields triggers inline error messages (≥13px) and auto-focuses the first invalid field.
> 3. **Domain Exception & Network Resilience**: Slow network (skeleton loading), empty state with clear CTA, and timeout/mutation conflicts.
> 4. **RBAC Boundary & Masking**: Staff/operator permissions are explicitly restricted; executive financial figures are masked.

*Initial seed/fixture reference accounts used for interactive prototype testing and M06/M07 verification:*

| Account ID | Role | Display Name | Test Email | Test Password | Data Scope | Post-Action Route | Permissions & Access Boundaries |
|---|---|---|---|---|---|---|---|
| **USR-01** | **[Primary Role, e.g. Admin/Owner]** | <Workspace Owner> | `owner@internal.test` | `password123` | [Full Access / All Branches] | `/admin/dashboard` | **Full Access**: Manage all records, financial mutations, and audit logs. |
| **USR-02** | **[Staff Role, e.g. Operator]** | <Operations Staff> | `staff@internal.test` | `password123` | [Field Operations] | `/ops/workspace` | **Restricted Ops**: Create daily transactions; blocked from net-profit reports. |
| **USR-03** | **[Customer/Member Role]** | <Active Member> | `member@internal.test` | `password123` | [Own Records Only] | `/user/dashboard` | **Isolated Data**: Read/write own records only. |
| **USR-04** | **[Disabled Account]** | <Suspended User> | `disabled@internal.test` | `password123` | [Revoked] | Rejected (`403 Forbidden`) | **Frozen Access**: System blocks login/mutations with warning toast. |
| **USR-05** | **[Expired / Alumni Account]** | <Archived User> | `alumni@internal.test` | `password123` | [Read-Only Archive] | Read-Only Mode | **Archive Mode**: Download history only; new mutations forbidden. |

---

## 3. Detailed End-to-End Scenarios

---

### SCENARIO 01 (SK-01): [Primary Happy Path, e.g. Admin Success Flow]
- **Goal**: Verify the primary workflow completes cleanly under nominal conditions (*Happy Path*).
- **Pre-condition**: [Session state and initial screen data].
- **Steps**:
  1. [Step 1: User clicks or enters valid domain data].
  2. [Step 2: User triggers the primary submit action].
- **Expected Result**:
  - Form validation passes with zero error messages.
  - Loading indicator displays and the submit button is temporarily disabled.
  - Success toast appears: *"[Concrete success message]"* (Type: `success`).
  - Browser transitions to `[Target Route]`.

---

### SCENARIO 02 (SK-02): [Role-Scoped Happy Path, e.g. Staff Restricted Access]
- **Goal**: Verify RBAC boundaries and sensitive data masking work accurately.
- **Pre-condition**: [User signed in as operations staff].
- **Steps**:
  1. [Open screen / perform action as staff].
- **Expected Result**:
  - Staff-specific workspace elements render.
  - Sensitive data (e.g., profit margin, total revenue, API keys) is hidden or masked.
  - Restricted navigation items are inaccessible or return `403`.

---

### SCENARIO 03 (SK-03): [Sad Path 1: Empty / Invalid Field Validation]
- **Goal**: Verify client-side validation runs before network dispatch (*Anti-Disabled Pristine*).
- **Pre-condition**: Form is empty or contains malformed input.
- **Steps**:
  1. Leave required fields blank -> Click submit.
  2. Enter invalid format (e.g., email without `@` or negative amount).
- **Expected Result**:
  - Form submission is prevented immediately.
  - Inline error message appears under the affected field (≥13px, contrast ≥4.5:1).
  - Focus moves automatically (`autofocus`) to the first invalid input.

---

### SCENARIO 04 (SK-04): [Sad Path 2: Invalid Credentials / Authorization Rejection]
- **Goal**: Test UI feedback when credentials fail or the server rejects the action.
- **Pre-condition**: User enters mismatched credentials or lacks permission.
- **Steps**:
  1. Submit invalid data -> Observe UI response.
- **Expected Result**:
  - Submit button shows brief loading state, then re-enables.
  - Error Toast / Banner displays: *"[Clear, polite error message]"*.
  - Sensitive input fields reset cleanly without a full page reload.

---

### SCENARIO 05 (SK-05): [Domain Edge Case 1: Disabled / Expired Account]
- **Goal**: Verify handling of suspended or expired accounts.
- **Pre-condition**: User with `disabled` or `alumni` status attempts an action.
- **Steps**:
  1. Submit using USR-04 (Disabled).
- **Expected Result**:
  - Backend rejects with `HTTP 403 Forbidden`.
  - Warning modal/toast displays: *"Your account is currently disabled. Please contact your administrator."*
  - User is not granted access to the active dashboard.

---

### SCENARIO 06 (SK-06): [Domain Edge Case 2: Multi-Entity / Multi-Tenant Switching]
- **Goal**: Ensure users with multiple branches/workspaces see strictly isolated data.
- **Pre-condition**: User belongs to 2+ entities.
- **Steps**:
  1. Open workspace switcher -> Select Entity B.
- **Expected Result**:
  - All table/dashboard metrics update to Entity B with zero cross-tenant data leak.

---

### SCENARIO 07 (SK-07): [Network Resilience & Recovery: Timeout / 500 Error]
- **Goal**: Verify UI resilience when offline or when the server returns HTTP 500.
- **Pre-condition**: Simulate offline network or server timeout.
- **Steps**:
  1. Trigger reload or submit while disconnected.
- **Expected Result**:
  - Error banner/toast displays: *"Connection lost. Please check your network."*
  - Explicit **"Retry"** action button is shown.
  - Error toast **DOES NOT auto-dismiss** (*non-dismissing error rule*) until dismissed by the user or network recovers.
