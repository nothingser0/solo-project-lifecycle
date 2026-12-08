# BAST Email Template (Small Scale)

> **Purpose**: Email format for handover sign-off (replaces formal BAST document for small projects)  
> **When**: M11 Release & Handover  
> **Legal Value**: Client's reply "APPROVED" serves as acceptance proof

---

## Email Template

**Subject**: `[PROJECT NAME] - Final Handover & Acceptance`

---

**To**: [Client PIC Name] <client-email@example.com>  
**From**: [Your Name] <developer-email@example.com>  
**Date**: [Today's Date]

---

Dear [Client Name],

We are pleased to inform you that **[Project Name]** development is complete and ready for final handover. Please review the deliverables below and confirm acceptance by replying to this email.

---

## 1. Deliverables Checklist

Please verify that the following have been delivered:

### Application Access
- [ ] **Production URL**: https://yourdomain.com
- [ ] **Admin Panel URL**: https://yourdomain.com/admin
- [ ] **Admin Credentials**: [provided separately via secure channel]

### Source Code & Documentation
- [ ] **Source Code Repository**: [GitHub link] (access granted)
- [ ] **README.md**: Setup and deployment instructions
- [ ] **API Documentation** (if applicable): [link or file]

### Credentials & Access
- [ ] **Database Access**: [host, credentials provided separately]
- [ ] **Hosting Account**: [Vercel/AWS/DigitalOcean dashboard access]
- [ ] **Domain Management**: [registrar access or transferred]
- [ ] **Email Service**: [SMTP credentials or service dashboard]
- [ ] **Payment Gateway**: [Midtrans/Xendit test & production keys]

### Documentation
- [ ] **User Manual**: [link or PDF attached]
- [ ] **Admin Guide**: [link or PDF attached]
- [ ] **Warranty Policy**: Attached (30 days bug fix coverage)

### Support Materials
- [ ] **Training Session**: Completed on [Date]
- [ ] **Support Contact**: developer-email@example.com
- [ ] **Warranty Period**: 30 days from today

---

## 2. UAT Completion

User Acceptance Testing was completed on **[UAT End Date]** with the following results:

- **Test Cases**: 15/15 passed
- **Critical Bugs**: 0 remaining (all fixed)
- **UAT Sign-Off**: Received on [Date]

---

## 3. Known Limitations (if any)

The following are **out of scope** and not included:

- [Feature A] - can be added as Change Request
- [Feature B] - not in original scope
- [Browser C] - compatibility not included

---

## 4. Warranty Terms

**Coverage Period**: 30 days (until [End Date])  
**What's Covered**: Bug fixes for delivered functionality  
**What's NOT Covered**: New features, user errors, third-party issues

Full warranty policy is attached: `WARRANTY_POLICY.pdf`

---

## 5. Post-Warranty Support Options

After the 30-day warranty period:

- **Pay-per-incident**: Rp 500K - Rp 2M per fix
- **Monthly Retainer**: Rp 3M - Rp 5M per month (4-8 hours support)
- **No Support**: Source code transferred, client maintains internally

---

## 6. Final Settlement Confirmation ("No Pay, No Root")

> **M11 Golden Rule**: Repo ownership transfer, server root credentials, and BAST execution occur **ONLY AFTER 100% final settlement has cleared** in the Developer's bank account.

**Final Settlement Amount**: Rp [Amount] (50% final balance — 100% settled)  
**Payment Status**: [CONFIRMED RECEIVED on YYYY-MM-DD / Bank Reference: REF-XXX]  
**Account Details**: [Bank name, account number]

---

## 7. Acceptance Confirmation

**Once final settlement has cleared and all credentials/repos above have been transferred, please reply to this email with the following statement to confirm acceptance:**

```
I, [Client Name], on behalf of [Company Name], confirm that I have:
- Completed final settlement (100%)
- Reviewed all deliverables listed above
- Completed UAT successfully
- Received all transferred repository ownership, credentials, and documentation
- Understood the warranty terms

I hereby APPROVE the final handover of [Project Name].

Signed: [Client Name]
Date: [YYYY-MM-DD]
```

**Important**: Your reply to this email serves as legal acceptance of the project. Please save this email thread for your records.

---

## 8. Next Steps

1. **Settlement Cleared**: 100% final payment verified in bank account prior to root handover
2. **Transfer Complete**: Repository ownership + root credentials delivered via encrypted channel (rotate passwords within 7 days)
3. **Warranty Starts**: 30 calendar days from BAST acceptance date (`[Start Date]` to `[End Date]`)
4. **Support**: Email us for any covered bugs during the warranty window (M12)

---

## 9. Thank You

Thank you for choosing us for this project. We are available during the warranty period for any bug fixes or issues.

If you have any questions before confirming acceptance, please let us know.

Best regards,

**[Your Name]**  
[Your Title]  
[Your Company]  
[Your Phone]  
[Your Email]

---

## Attachments

1. `WARRANTY_POLICY.pdf`
2. `USER_MANUAL.pdf` (if applicable)
3. `ADMIN_GUIDE.pdf` (if applicable)

---

---

## For Developer: How to Use This Template

### Step 1: Verify 100% Final Settlement ("No Pay, No Root")
- [ ] Issue final settlement invoice (50% balance) right after M10 Go-Live
- [ ] Confirm 100% final payment has cleared in your bank statement **BEFORE** transferring repo ownership or root credentials
- [ ] Test all URLs and double-check all encrypted credentials (Bitwarden Send / 1Password)
- [ ] Generate PDFs for attachments (`WARRANTY_POLICY.pdf`, `USER_MANUAL.pdf`)

### Step 2: Transfer Access & Send BAST Email
- [ ] Transfer Git repo ownership and root credentials via encrypted channel
- [ ] Fill in all `[placeholders]` including bank settlement confirmation date
- [ ] Attach warranty policy PDF
- [ ] Send from professional email (not Gmail personal)
- [ ] CC yourself for records

### Step 3: Wait for Client Reply
- [ ] Client should reply with "APPROVED" statement within 2-3 days
- [ ] If no reply after 3 days, follow up via WhatsApp/phone
- [ ] If client requests changes, assess if bug (warranty) or CR (quote)

### Step 4: After Approval Received
- [ ] **Save client's approval reply email as PDF** (legal proof!)
- [ ] Start warranty countdown (30 days from approval date)
- [ ] Set calendar reminder 14 days before warranty end date for retainer transition

---

## Sample Client Approval Reply

```
From: client@example.com
To: developer@example.com
Subject: Re: [PROJECT NAME] - Final Handover & Acceptance

I, John Doe, on behalf of ABC Company, confirm that I have:
- Reviewed all deliverables listed above
- Completed UAT successfully
- Received all credentials and documentation
- Understood the warranty terms

I hereby APPROVE the final handover of TataBuku.

Signed: John Doe
Date: October 4, 2024
```

**Save this as PDF**: `BAST_TataBuku_Approved_2024-10-04.pdf`

---

## Legal Notes

**Why Email Format?**
- Small scale projects (1-5 P0 features, non-client solo/internal delivery) don't need a formal BAST document
- Email approval is legally valid (electronic signature law)
- Faster turnaround (no printing, scanning, mailing)
- Easy to archive and reference

**When to Use Formal BAST?**
- Client commercial delivery, or enterprise/statutory audit requirements
- Government/corporate client requires it
- Legal team mandates formal document
- Multiple sign-off levels needed

For formal BAST, use `templates/07-release-handover/BAST_TEMPLATE.md`

---

## Red Flags (Don't Handover If...)

**STOP! Don't send this email if:**
- [ ] UAT not completed (unresolved S1/S2 bugs)
- [ ] Client hasn't paid DP or milestones (handover = leverage lost)
- [ ] Credentials not tested (double-check EVERYTHING)
- [ ] Source code not pushed to repository
- [ ] No backup of production database

**Rule**: Handover only when everything is 100% ready and paid up to current milestone.

---

## Troubleshooting

**Client says**: "I'll pay after I test it on my own"
**Response**: "UAT already completed and approved on [Date]. Warranty starts after acceptance, which is today. Payment terms are 7 days post-acceptance per agreement."

**Client says**: "Can you add feature X before I approve?"
**Response**: "Feature X was not in original scope. I can quote it as a Change Request, or we proceed with handover and add it later. What do you prefer?"

**Client ignores email for 1 week**
**Action**:
1. WhatsApp: "Hi, just following up on handover email sent [date]. Let me know if you need clarification."
2. If still no reply after 2 weeks: Schedule call to walk through deliverables
3. If client is ghosting: Send formal reminder (registered mail if needed)

---

## Integration with Workflow

**M11 Handover Steps**:
1. Issue final settlement invoice after M10 Go-Live and confirm 100% payment in bank ("No Pay, No Root")
2. Transfer repository ownership and root credentials via encrypted channel + deliver docs
3. Send this BAST email and wait for client approval reply (2-3 days)
4. Save approval reply as PDF
5. Start 30-day warranty countdown → Move to M12 (Warranty & SLA)

---

## Signature Block

**Prepared by**: [Your Name] — [Role]
**Date**: [YYYY-MM-DD]

Regards,
[Your Name]
[Solo Developer / Studio Name]
[Email] | [Phone]
