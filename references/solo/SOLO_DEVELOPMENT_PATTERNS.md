# Solo Development Patterns

This document is a collection of practical, production-grade design patterns for solo developers to ensure code is clean, resilient against bugs, and cryptographically secure without excessive dependencies.

---

## 1. "Parse, Don't Validate" Pattern with Zod

As a solo developer, never validate data using manual `if (!req.body.name)` checks. Use **Zod** schemas at the API handler layer:

```typescript
import { z } from "zod";

// 1. Define contract schema (according to FSD)
export const CreateDocumentSchema = z.object({
  title: z.string().min(3).max(255),
  template_type: z.enum(["pkwt", "nda", "freelance_contract", "invoice"]),
  form_data: z.record(z.unknown()),
});

export type CreateDocumentInput = z.infer<typeof CreateDocumentSchema>;

// 2. Use in API Route Handler
export async function handleCreateDocument(req: Request) {
  const json = await req.json().catch(() => null);
  
  // Parse at the Trust Boundary
  const result = CreateDocumentSchema.safeParse(json);
  
  if (!result.success) {
    return Response.json({
      status: "error",
      code: "VALIDATION_ERROR",
      errors: result.error.flatten().fieldErrors,
    }, { status: 400 });
  }

  // Data below is 100% validated and type-safe
  const validData: CreateDocumentInput = result.data;
  // Proceed to business logic...
}
```

---

## 2. Stream File Encryption Pattern (AES-256-GCM Streaming)

Never load entire raw PDF files into server RAM before encrypting (this can cause Out of Memory errors on large files). Use stream encryption:

### TypeScript/Node.js:
```typescript
import { createCipheriv, randomBytes } from "node:crypto";
import { Readable } from "node:stream";

export function encryptBuffer(buffer: Buffer, masterKeyHex: string) {
  const key = Buffer.from(masterKeyHex, "hex"); // 32 bytes (256-bit)
  const iv = randomBytes(12); // Standard 96-bit IV for GCM
  
  const cipher = createCipheriv("aes-256-gcm", key, iv);
  const encrypted = Buffer.concat([cipher.update(buffer), cipher.final()]);
  const authTag = cipher.getAuthTag(); // 16 bytes auth tag

  // Combine IV + AuthTag + EncryptedData for storage in S3/R2
  return Buffer.concat([iv, authTag, encrypted]);
}
```

### PHP/Laravel:
```php
use Illuminate\Support\Facades\Crypt;

function encryptFile(string $filePath, string $masterKey): string {
    $iv = random_bytes(12); // 96-bit IV for GCM
    $data = file_get_contents($filePath);
    
    $encrypted = openssl_encrypt(
        $data,
        'aes-256-gcm',
        hex2bin($masterKey),
        OPENSSL_RAW_DATA,
        $iv,
        $tag
    );
    
    // Combine IV + AuthTag + EncryptedData
    return $iv . $tag . $encrypted;
}
```

### Python/FastAPI:
```python
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
import os

def encrypt_file(data: bytes, master_key_hex: str) -> bytes:
    key = bytes.fromhex(master_key_hex)  # 32 bytes (256-bit)
    iv = os.urandom(12)  # Standard 96-bit IV for GCM
    
    aesgcm = AESGCM(key)
    encrypted = aesgcm.encrypt(iv, data, None)
    
    # Encrypted data includes auth tag at the end
    return iv + encrypted
```

---

## 3. Atomic Transaction & Row Locking Pattern (Pessimistic Lock)

To prevent two signers from modifying a document simultaneously (race conditions):

```typescript
import { db } from "@/lib/db";

export async function signDocumentAtomically(documentId: string, signerData: any) {
  return await db.$transaction(async (tx) => {
    // 1. Exclusively lock the document row
    const [doc] = await tx.$queryRaw<any[]>`
      SELECT id, status FROM documents WHERE id = ${documentId}::uuid FOR UPDATE
    `;

    if (!doc) throw new Error("DOCUMENT_NOT_FOUND");
    if (doc.status === "signed") throw new Error("ALREADY_SIGNED");

    // 2. Save signature
    await tx.documentSignature.create({
      data: { documentId, ...signerData },
    });

    // 3. Update document status to SIGNED
    const updated = await tx.document.update({
      where: { id: documentId },
      data: { status: "signed" },
    });

    return updated;
  });
}
```

---

## 4. Ephemeral Access URL Pattern (Presigned URL)

Never store public URLs to document vault files:

```typescript
import { S3Client, GetObjectCommand } from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";

const s3 = new S3Client({ /* R2 / S3 configuration */ });

export async function generateSecureDownloadLink(fileKey: string): Promise<string> {
  const command = new GetObjectCommand({
    Bucket: process.env.STORAGE_BUCKET_NAME,
    Key: fileKey,
  });

  // Automatically expires in 900 seconds (15 minutes)
  return await getSignedUrl(s3, command, { expiresIn: 900 });
}
```

---

## 5. Self-Asserting Smoke Test Harness Pattern

Solo developers do not need heavy testing frameworks just to verify basic app health. Build a standalone script using Node.js's built-in `assert` module:

```typescript
// scripts/smoke-test.ts
import assert from "node:assert/strict";

async function runSmokeTest() {
  console.log("Running Local Smoke Test...");

  // 1. Test API Healthcheck
  const resHealth = await fetch("http://localhost:3000/api/health");
  assert.equal(resHealth.status, 200, "API Healthcheck must return 200 OK");

  // 2. Test Empty Payload Rejection
  const resBad = await fetch("http://localhost:3000/api/v1/documents", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({}),
  });
  assert.equal(resBad.status, 400, "Empty payload must be rejected with 400 Bad Request");

  console.log("All self-assertions PASSED (100% PASS)!");
}

runSmokeTest().catch((err) => {
  console.error("Self-test failed:", err);
  process.exit(1);
});
```

---

## 6. Merging Custom AGENTS.md with Next.js 15 Default

Next.js 15 auto-generates a minimal `AGENTS.md` file (a 9-line framework notice). **MANDATORY to overwrite** with the complete `AGENTS_TEMPLATE.md`, while optionally keeping the Next.js warning at the bottom.

**Correct Merge Structure:**

```markdown
# Agent Instructions

[... Paste entire AGENTS_TEMPLATE.md content here ...]
[... (Rules for 6 engineering pillars, Zod boundaries, no `any` types, etc.) ...]

---

## Framework-Specific Notices

### Next.js 15 Default Notice

This project was bootstrapped with `create-next-app`.
The Next.js team recommends:
- Use Server Components by default
- Client Components require explicit `"use client"` directive
- Avoid modifying core framework files without understanding implications

Refer to [Next.js Documentation](https://nextjs.org/docs) for details.
```

**PROHIBITED:**
- ❌ Skipping overwriting AGENTS.md because it "already exists"
- ❌ Merely appending the template to the 9-line Next.js file (incomplete)
- ❌ Dropping the Next.js notice entirely (keep it at the bottom instead)

**MANDATORY:**
- ✅ Fully overwrite with AGENTS_TEMPLATE.md
- ✅ Optional: append the "Framework-Specific Notices" block at the very bottom

---

## 7. Anti-Fake-Success Pattern (Strict Live E2E Integrity)

Never use empty catch blocks or hardcoded fallback dummy data in frontend mutation handlers.

```typescript
// ❌ STRICTLY FORBIDDEN: Silent error swallowing & fake success popups
try {
  await fetch('/api/v1/checkout', {
    body: JSON.stringify({ location_id: '11111111-...', items: [...] })
  });
} catch {}
setSuccess(true); // Hallucinated success! Database actually failed.

// ✅ MANDATORY: Real error propagation with dynamic state IDs
try {
  const res = await fetch('/api/v1/checkout', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(realPayload),
  });
  const data = await res.json();
  if (!res.ok || !data.success) {
    throw new Error(data.message || 'Transaksi gagal diproses di server.');
  }
  setSuccess(true);
  toast.success('Transaksi berhasil dicatat ke pembukuan.');
} catch (err: any) {
  setSuccess(false);
  toast.error(err.message || 'Koneksi ke server terputus.');
}
```

---

## 8. Systematic Root-Cause Debugging & Defense-in-Depth

Never patch symptoms blindly or bundle speculative edits under time pressure. Every bug fix follows a strict four-phase investigation loop:

1. **Investigate & Trace Backward (No Fixes Yet)**:
   - Read the complete error message, exit code, and stack trace before touching code.
   - Reproduce consistently and inspect recent `git diff` / config changes.
   - In multi-layer flows (UI → API → service → DB/queue), log inputs/outputs at each component boundary once to isolate the exact failing layer.
   - When an invalid value surfaces deep in the stack, trace backward through callers until you locate the **original trigger**, and fix it at the source rather than papering over the symptom site.
2. **Compare Against Working Patterns**:
   - Locate a similar working flow in the repository and list every concrete difference (inputs, types, middleware order, environment variables, transaction scope).
3. **Single Falsifiable Hypothesis**:
   - State one specific cause ("X fails because Y") and test the smallest single-variable change. If it fails, revert and form a new hypothesis — never stack unverified tweaks on top of each other.
4. **Reproduce Red → Fix Source → Harden with Defense-in-Depth**:
   - Lock the bug in a minimal failing test first, apply the root-cause fix, and then add multi-layer validation so alternate code paths or mocks cannot bypass a single guard:
     - **Layer 1 (Entry boundary)**: Schema/type parse rejects malformed external input immediately.
     - **Layer 2 (Domain logic)**: Invariant checks validate required state transitions inside the service layer.
     - **Layer 3 (Environment guard)**: Block hazardous operations in restricted contexts (e.g., refusing destructive writes outside temp directories in test mode).
     - **Layer 4 (Forensic logging)**: Emit structured context at high-risk boundaries before side effects execute.

> **3-Fix Architectural Stop-Rule**: If two attempted fixes fail and a third fix still does not resolve the defect — or each patch causes a new breakage elsewhere — **stop immediately**. Do not attempt a fourth patchwork edit; re-examine state ownership, concurrency boundaries, or the underlying data flow first.

---

## 9. Disciplined Red-Green-Refactor (TDD) & Fresh Verification Evidence

For non-trivial business logic, state transitions, parsers, security checks, and bug fixes:

1. **RED — Write One Failing Test First**: Write a focused test asserting the required behavior from the spec or reported bug (never from inspecting current implementation output).
2. **Verify RED**: Run the test and confirm it fails for the **expected reason** (missing behavior or reproduced defect — not a typo, missing import, or broken mock). If a brand-new test passes immediately, it is not proving the fix.
3. **GREEN — Minimal Implementation**: Write only the minimal clean code required to make the test pass (no speculative options or unrelated refactors).
4. **Verify GREEN (Full Suite)**: Run the target test **and** the project's full verification suite. A single passing test file does not prove the rest of the repository stayed green.
5. **REFACTOR**: Clean up duplication and naming only while all tests remain green.

### Condition-Based Waiting (No Blind Sleeps)
Avoid arbitrary `setTimeout` / `sleep` delays in async tests; they pass on fast local machines and flake under CI load. Poll for the concrete state, DOM update, file, or emitted event with a short interval (e.g., 10–25ms) and a bounded timeout that throws a descriptive error. Only use fixed delays when explicitly testing time-based behavior (such as debounce/throttle windows), with an inline comment explaining the exact timing math.

### Fresh Verification Evidence Rule
Never claim work is "fixed", "passing", or "complete" based on memory, partial checks, linter-only runs, or earlier test output before your final edit:
1. Identify the exact command that proves the claim (typecheck, build, targeted test, and full suite).
2. Run it fresh after the last edit.
3. Read the complete output and exit code.
4. Report exact observed results — including any pre-existing or unrelated failures by name.
