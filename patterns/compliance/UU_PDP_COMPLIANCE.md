# UU PDP (Undang-Undang Perlindungan Data Pribadi) Compliance Pattern

> **Statutory Basis**: Undang-Undang Republik Indonesia Nomor 27 Tahun 2022 tentang Pelindungan Data Pribadi (UU PDP).
> **Target Audience**: SaaS developers and technical architects operating digital platforms in Indonesia.
> **Verification status**: The article numbers below (Pasal 46 breach notification, Pasal 56 cross-border transfer, Pasal 20–22 lawful basis) are **summaries written from the regulation, not quotations**. Before citing any of them in a contract, a privacy policy, or a client deliverable, open the official text and confirm the article number — see §0.
> **Source discipline**: Verify every statutory article against official government JDIH sources (see §0 below).

---

## 0. Verify Before You Cite (do not trust this file's article numbers)

A compliance pattern that cites `Pasal 46` and gets it wrong is worse than one that cites nothing, because it reads as authoritative. The article numbers here were written from the regulation's text; **regulation texts are amended, and parsers make mistakes.** Treat every number below as a claim to verify, not a fact.

| # | Where to get the official text |
| :-: | :--- |
| 1 | **Primary source**: JDIH of the issuing body (e.g. `jdih.setneg.go.id`, `jdih.kemenkeu.go.id`, `jdih.komdigi.go.id`). The gazette PDF is the only authoritative version. |
| 2 | **Index**: `peraturan.go.id` for the national register (PDF only — no structured search; published open-law text-conversion projects exist, but a conversion is **not** the source). |
| 3 | **Check the amendment chain** before relying on any article: a `DICABUT` or `DIUBAH` status changes the answer entirely. |

**Rule**: when you cite an article in a deliverable, record `source URL + date accessed` next to it. A citation without a retrievable source is a claim, and this framework does not ship claims as compliance.

---

---

## 1. Core Principles for Software Engineering

1. **Lawful Basis & Explicit Consent (Pasal 20–22)**:
   - Data collection requires explicit, unbundled user consent.
   - Pre-ticked checkboxes or forced agreements are legally invalid.
2. **Right to Erasure & Anonymization (Pasal 8)**:
   - Users have the right to request deletion or anonymization of their personal data.
   - Exception: Statutory record-keeping laws (e.g. UU Ketentuan Umum Perpajakan mandates keeping financial/transaction records for 5–10 years). In financial systems, personal identifiers are **anonymized/pseudonymized** while ledger transactions are preserved.
3. **Mandatory Breach Notification within 72 Hours (Pasal 46)**:
   - Data controllers must notify Komdigi (Kementerian Komunikasi dan Digital) and affected data subjects within **72 hours** of discovering a data breach.
   - For solo developers, maintain a breach notification template (use §2 below directly in `docs/security/BREACH_NOTIFICATION.md`) to avoid panic and ensure mandatory statutory fields (nature of breach, impacted records, remediation contact) are reported immediately.

---

## 2. Statutory Breach Notification Format (Komdigi Pasal 46)

When a security incident involving personal data occurs, copy and fill this statutory notification:

```markdown
# PEMBERITAHUAN KEGAGALAN PERLINDUNGAN DATA PRIBADI (UU PDP NO. 27/2022 PASAL 46)

Kepada Yth:
Direktorat Jenderal Pengendalian Aplikasi Informatika / Lembaga Pelindungan Data Pribadi
Kementerian Komunikasi dan Digital Republik Indonesia (Komdigi)

1. Identitas Pengendali Data:
   - Nama Entitas / Penyelenggara: [Nama PT / Usaha / Aplikasi]
   - Kontak Darurat Penanggung Jawab: [Email & No HP]
2. Waktu & Kronologi Terjadinya Insiden:
   - Tanggal & Waktu Terdeteksi: [YYYY-MM-DD HH:mm WIB]
   - Penyebab Utama: [Credential Leak / SQL Injection / Misconfigured S3 Bucket / etc.]
3. Jenis & Jumlah Data Pribadi yang Terdampak:
   - Estimasi Jumlah Subjek Data: [Jumlah User]
   - Kategori Data: [Nama, Email, Hash Password, No HP] (Tidak termasuk data kartu kredit / plain password)
4. Langkah Penanganan yang Telah Diambil:
   - [x] Isolasi server / rotasi secret keys & API tokens
   - [x] Penutupan celah keamanan pada endpoint terdampak
   - [x] Pemberitahuan tertulis kepada pengguna terdampak dalam waktu 72 jam
5. Kontak Bantuan Subjek Data:
   - Saluran Pengaduan Resmi: support@domain.com / +62...
```

---

## 3. Consent Ledger Schema (Prisma Example)

```prisma
model UserConsent {
  id           String   @id @default(uuid())
  userId       String
  consentType  String   // e.g., "TERMS_OF_SERVICE", "MARKETING_COMMUNICATION", "ANALYTICS_TRACKING"
  policyVersion String   // e.g., "v1.0.0"
  isGranted    Boolean  @default(true)
  ipAddress    String?
  userAgent    String?
  grantedAt    DateTime @default(now())
  revokedAt    DateTime?

  user         User     @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@index([userId, consentType])
}
```

---

## 4. Right to Erasure / Anonymization Workflow

When a user exercises their right to data deletion:

```typescript
import { db } from '@/lib/db';

export async function processDataErasureRequest(userId: string) {
  return await db.$transaction(async (tx) => {
    // 1. Check for active statutory retention requirements (e.g. unpaid orders or active tax audits)
    const activeTransactions = await tx.order.findMany({
      where: { userId, paymentStatus: 'PAID' },
    });

    if (activeTransactions.length > 0) {
      // 2. Anonymize personal identifiers while preserving financial records
      await tx.user.update({
        where: { id: userId },
        data: {
          fullName: 'Anonim (Dihapus atas Permintaan PDP)',
          email: `deleted_${userId.slice(0, 8)}@anonymized.internal`,
          phoneNumber: null,
          nationalIdNumber: null, // NIK
          isDeleted: true,
          deletedAt: new Date(),
        },
      });

      // Clear non-essential profile logs
      await tx.userSession.deleteMany({ where: { userId } });
      await tx.userConsent.updateMany({
        where: { userId },
        data: { isGranted: false, revokedAt: new Date() },
      });

      return { status: 'ANONYMIZED', reason: 'Retained financial ledger under statutory tax rules' };
    }

    // 3. Complete hard delete if zero statutory retention requirements exist
    await tx.user.delete({ where: { id: userId } });
    return { status: 'PURGED' };
  });
}
```

---

## 5. Encryption & Security Controls (Pasal 35)

- **Transit**: TLS 1.3 mandatory; HSTS headers enabled (`max-age=31536000`).
- **At-Rest**: Sensitive PII fields (NIK, financial account numbers, health data) encrypted at application level using AES-256-GCM before database write.
- **Audit Logging**: Zero raw passwords, tokens, or plaintext NIKs logged in stdout or monitoring tools (Sentry/Datadog).

---

## 6. Cross-Border Data Transfer Protocol (Pasal 56)

When using cloud services, AI APIs (OpenAI/Anthropic), or serverless infrastructure hosted outside Indonesia (e.g. AWS Singapore, Vercel US, Supabase US/EU):

1. **Hierarchy of Compliance (Pasal 56 Ayat 1–3)**:
   - **Tingkat Perlindungan Setara**: Negara penerima wajib memiliki tingkat pelindungan data pribadi yang setara atau lebih tinggi dari UU PDP No. 27/2022.
   - **Perjanjian Mengikat (Binding Agreement / DPA)**: Jika negara tujuan tidak memiliki standar setara, Pengendali Data wajib memiliki kontrak pengalihan data pribadi internasional (*Data Processing Addendum* / DPA berstandar internasional) yang mengikat pihak penerima.
   - **Persetujuan Eksplisit (Explicit Consent)**: Jika poin 1 dan 2 tidak terpenuhi, Pengendali Data wajib mendapatkan persetujuan tertulis eksplisit dari Subjek Data setelah menginformasikan risiko transfer luar negeri.
2. **Praktik Terbaik Solo Developer**:
   - Cantumkan daftar sub-prosesor luar negeri (OpenAI, Resend, Supabase, Cloudflare) secara transparan pada Kebijakan Privasi (*Privacy Policy*).
   - Pastikan data sensitif inti (NIK, nomor rekening, catatan medis) tidak dikirim mentah ke LLM eksternal tanpa pseudonimisasi/redaksi lokal terlebih dahulu.

---

## 7. Data Protection Officer (DPO / Pejabat PDP) Threshold (Pasal 53)

Solo developers and early-stage founders frequently ask: *"Apakah startup 1 orang wajib merekrut DPO bersertifikasi?"*

### Statutory Triggers (Pasal 53 Ayat 1)
Penunjukan Pejabat/Petugas Pelindungan Data Pribadi (DPO) **hanya wajib** jika memenuhi salah satu kondisi berikut:
1. Pemrosesan Data Pribadi untuk kepentingan **pelayanan publik** (instansi pemerintah, BUMN, rumah sakit umum, layanan kependudukan).
2. Kegiatan inti pengendali data memerlukan **pemantauan secara teratur dan sistematis atas Data Pribadi berskala besar** (misal: platform telekomunikasi, adtech tracking jutaan pengguna, core banking nasional).
3. Kegiatan inti terdiri dari pemrosesan **Data Spesifik (sensitif)** dan/atau data tindak pidana **dalam skala besar** (misal: platform telemedicine pemroses rekam medis massal, biometrik skala jutaan).

### Solo Founder Compliance Stance:
- **Exemption in Practice**: Standard micro-SaaS, developer tools, portfolio apps, and local e-commerce MVPs operated by solo developers **do not** trigger the "skala besar" threshold. You are **NOT** legally required to hire an external certified DPO or third-party law firm.
- **Designated Contact Person (Self-Appointed)**: Act as the internal Data Protection Officer yourself.
  - Set up a dedicated, monitored inbox: `privacy@yourdomain.com` or `dpo@yourdomain.com`.
  - Display this contact in your public Privacy Policy as the single point of contact for exercising user rights under Pasal 5–13 (access, rectification, erasure).
  - Adhere to the statutory response SLA: respond to user privacy requests within maximum **72 hours** of receipt.
