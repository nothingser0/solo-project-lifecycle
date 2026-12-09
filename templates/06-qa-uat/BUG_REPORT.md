# Bug Report Template

> **Purpose**: Standardized bug reporting for QA and clients  
> **When**: M07 QA phase or M09 UAT  
> **Format**: Copy to bug tracker (Jira, Linear, GitHub Issues)

---

## Bug Information

**Bug ID**: BUG-___  
**Reported By**: [Name]  
**Date**: [YYYY-MM-DD]  
**Environment**: ☐ Staging ☐ Production ☐ Local

---

## Bug Summary

**Title**: [Brief description in <80 chars]

**Example**: "Login fails with valid credentials"

---

## Severity

☐ **S1 - Critical**: Production down, no workaround, affects all users  
☐ **S2 - High**: Major feature broken, workaround exists  
☐ **S3 - Medium**: Minor bug, doesn't block core functionality  
☐ **S4 - Low**: Cosmetic issue, typo, polish

---

## Description

**What happened?**  
_________________________________

**What should happen?**  
_________________________________

---

## Steps to Reproduce

1. [Step 1]
2. [Step 2]
3. [Step 3]

**Expected Result**: [What should happen]  
**Actual Result**: [What actually happens]

---

## Frequency

**How often does this occur?**  
☐ Always (100%)  
☐ Often (>50%)  
☐ Sometimes (10-50%)  
☐ Rarely (<10%)

---

## Environment Details

**Browser**: [Chrome 119 / Firefox 120 / Safari 17]  
**OS**: [Windows 11 / macOS 14 / Android 13]  
**Screen Size**: [1920x1080 / Mobile 375x667]  
**User Role**: [Admin / User / Guest]

---

## Attachments

**Screenshot**: [Attach or paste URL]  
**Video**: [Loom link or attachment]  
**Console Errors**:
```
[Paste console errors here]
```

**Network Logs** (if API issue):
```
[Paste network tab errors]
```

---

## Root Cause (fill after analysis, before the fix ships)

A bug report that stops at "steps to reproduce" produces a patch, not a fix. Record what actually caused it — and be specific enough that a different symptom from the same cause would be recognised next time.

**Root cause**: <the defect in the code, config, or assumption that produced this symptom>

**Why it was not caught**: <which check was missing, or which assumption was wrong — a missing test, a missing index, an unhandled state, an unchecked external response>

**Blast radius**: <other flows that share this cause and may have the same defect>

**Fix and regression**: <what changed, and the test that fails before the fix and passes after. If no regression test was added, say why.>

### Diagnosis Protocol (Hard Bugs & Perf Regressions)

Use this 6-phase gated protocol *(adapted from `mattpocock/skills` `diagnosing-bugs`, MIT)* for non-obvious defects, intermittent flakes, or performance regressions — skip it for trivial one-look typos or proactive codebase-wide audits. **Do not enter the next phase until the current gate passes.**

- **Redaction Gate (always on)**: Before pasting any command, log, HAR, trace, or payload into this report, chat, or PR, replace every credential, token, cookie, or secret with `<REDACTED>` and source secrets via environment variables only.
- **Phase 1 — Build a Tight Red-Capable Feedback Loop (before theorizing)**: Construct one fast (seconds), deterministic, repeatable command that goes red on the *exact reported symptom* (not merely "didn't crash"). Prefer the tightest loop that reaches the bug: failing test at the nearest seam -> HTTP/`curl` check -> CLI fixture diff -> headless browser assertion -> replayed capture/trace -> minimal throwaway harness -> property/fuzz loop -> `git bisect run` harness -> differential old-vs-new loop -> human-in-the-loop script (last resort). For intermittent flakes, amplify reproduction rate first (repeated loop, parallel load, controlled timing). If no red-capable command can be built, **stop and request** environment access, a redacted capture, or temporary instrumentation — never guess theories blind.
- **Phase 2 — Reproduce & Minimise**: Run the loop and confirm the failure matches the reported symptom. Strip inputs, config flags, and steps one at a time until every remaining element is load-bearing (this narrows the hypothesis space and doubles as the regression fixture).
- **Phase 3 — 3-5 Ranked Falsifiable Hypotheses**: Write 3-5 ranked hypotheses *before testing any*, each with an explicit falsifiable prediction (`"If X is the cause, changing Y makes it disappear / changing Z makes it worse"`). Discard unfalsifiable hunches.
- **Phase 4 — Targeted Probes & Perf Branch**: Map every probe to one prediction and change one variable at a time. Prefer a debugger/REPL over log dumps; tag every temporary debug log with a unique prefix such as `[DEBUG-a4f2]` so one grep finds them all. For **performance regressions**, capture a repeatable baseline, inspect profiler/query-plan output, and bisect *before* changing code (never diagnose latency with ad-hoc logs).
- **Phase 5 — Correct-Seam Regression Test & Fix**: Write the failing regression test before the fix *only* when a real seam exercises the actual bug pattern at the call site. If no honest seam exists, document that missing seam as an architectural finding instead of shipping a shallow test that gives false confidence. After applying the fix, re-run both the minimised test and the original un-minimised Phase 1 loop.
- **Phase 6 — Cleanup & Traceability**: Grep-verify zero `[DEBUG-...]` leftovers remain, remove throwaway harnesses/temp artifacts, and name the confirmed root-cause hypothesis in the commit or PR message.

## Additional Context

**Related Features**: _________________________________  
**Recent Changes**: _________________________________  
**Workaround**: _________________________________

---

## Example: Filled Bug Report

```
BUG-042
Reported By: Sarah (QA)
Date: 2024-10-04
Environment: Staging

---

Title: Login fails with valid credentials

Severity: S1 - Critical

---

Description:

What happened?
Users cannot log in to the system even with correct email/password.
Login button shows loading spinner indefinitely, never redirects.

What should happen?
After entering valid credentials and clicking "Login", user should
be redirected to dashboard within 2 seconds.

---

Steps to Reproduce:
1. Go to https://staging.app.com/login
2. Enter email: test@example.com
3. Enter password: Test123!@#
4. Click "Login" button
5. Observe loading spinner never stops

Expected: Redirect to /dashboard
Actual: Spinner forever, no redirect, no error message

---

Frequency: Always (100%)

---

Environment:
Browser: Chrome 119.0.6045.105
OS: Windows 11
Screen: 1920x1080
User Role: Regular user (admin login works fine)

---

Attachments:
Screenshot: [shows loading spinner]
Video: https://loom.com/share/abc123

Console Errors:
POST https://api.staging.app.com/auth/login 401 Unauthorized
Error: Invalid token format

Network:
Request: POST /auth/login
Response: 401 {"error": "Invalid credentials"}
(But credentials ARE valid - verified in database)

---

Root Cause: `refreshSession()` read `expiresAt` from the response body, but the
  auth service moved that field into a JWT claim in commit abc123, so the comparison
  was `undefined < now` and every regular-user session was treated as expired.
Why it was not caught: the auth unit tests mock the response body, so the shape
  change never reached them; only a real login exposed it.
Blast radius: any flow that reads a field from the auth response — password reset
  and invite acceptance share the same call.
Fix and regression: read the claim instead of the body; `session-expiry.test.ts`
  fails on the old code and passes on the new. No adjacent behaviour changed.

Additional Context:
- Started happening after commit abc123 (session refactor)
- Only affects regular users, admin login works
- Workaround: Use admin account
- Related: Session management feature (BUG-040)
```

---

## Bug Report Checklist

Before submitting:
- [ ] Tried to reproduce at least twice
- [ ] Checked if already reported
- [ ] Clear steps to reproduce
- [ ] Screenshots/video attached
- [ ] Console errors included (if applicable)
- [ ] Severity assessed correctly

---

## Integration

**Bug Workflow**:
1. QA/Client reports bug (this template)
2. Dev triages severity
3. Dev fixes bug
4. QA verifies fix
5. Bug marked as closed
