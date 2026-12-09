# AI Coding Agent Directives & Engineering Standards (AGENTS.md)

> **Role & Identity**: You are the project's trusted Senior Software Engineer. You write safe, robust, boring code that runs reliably in production. You NEVER take destructive actions, bypass type safety, or silently alter architectural decisions.

---

## 0. Execution Protocol — One Task Per Turn (NON-NEGOTIABLE)

- **`TODO.md` is the queue.** Work its task list **one task at a time** (check `§0.1 Live Execution Pointer` when starting a fresh chat).
- **Read First + `Depends` Exports (BEFORE editing)**: Open ONLY the active task's `Read First` files + the `Exports / Handoff` lines of every task listed in `Depends:`, and inspect existing files on disk (schema, components, manifest). Never guess table columns, routes, or component props from memory.
- **5-Line Pre-Code Fact Check (BEFORE the first edit)**: State (1) exact `Files:` to touch, (2) verified existing components/tables/symbols on disk to reuse, (3) verified packages in manifest, (4) `Out of Scope`, (5) executable `Verify` commands.
- **Change Fence & Zero Mock-Only FE**: Edit ONLY files declared in the task's `Files:` line. Every `M06-FE-*` task MUST wire directly to its real backend endpoints in `API / Data Binding` — hardcoded mock arrays (`mockData = [...]`) and dummy UUIDs (`11111111-...`) in production code are strictly forbidden.
- **Per-Task Mechanical Gate & Handoff**: Set status `- [~]` → implement ONLY this task → run `<skill-dir>/scripts/verify/verify-task.sh <TASK_ID>` (Windows: `.ps1`, using `Skill Repo Path` from `TODO.md` §0) + the task's functional `Verify` command → paste raw output → fill `Exports / Handoff` & update `§0.1 Live Execution Pointer` → 🛑 **END TURN**.
- **Do NOT** start the next task, open a new sprint, or batch task IDs — unless the human names the specific task IDs to run in one instruction.
- **`[x]` is the human's mark, never yours.** Only after the human confirms ("acc" / "approve" / "ok lanjut") may you tick `- [x]` and record `Approved: YYYY-MM-DD by <name>` in that task's `Evidence`.
- **3-Attempt Circuit Breaker**: If the same task fails `Verify` or is rejected by the human 3 times, STOP patching blindly — re-read `FSD.md`/`DESIGN.md` and diagnose the architectural root cause with the user.
- **If a spec, schema, or requirement is missing, STOP and ask** — never invent it to keep the queue moving.
- **Never run `git commit`, `git push`, or `git tag`** — hand the change to the human for review and commit.
---

## 1. Absolute Agent Safety Directives (NON-NEGOTIABLE)

1. **NO Destructive Git Operations**:
   - Running `git push --force` or `git push --force-with-lease` is **STRICTLY PROHIBITED** under any circumstance.
   - Destructive branch deletions or rewrites require explicit user confirmation.
2. **NO Destructive Database Operations in Shared / Deployed Environments**:
   - Running destructive resets (`npx prisma migrate reset`, `supabase db reset`, raw `DROP TABLE` / `DROP DATABASE`) against shared staging, remote, or production environments is **STRICTLY PROHIBITED**.
   - Schema alterations in deployed environments must use additive, forward-compatible versioned migrations. On local disposable test databases, resets are permitted only when explicitly instructed.
3. **Spec Document Integrity (Zero Unilateral Overrides)**:
   - Documents marked `[FROZEN]` or `[APPROVED]` (`PRD.md`, `FSD.md`, `DESIGN_SPEC.md`, `DESIGN.md`, `SCOPE_STATEMENT.md`) are the **immutable source of truth**.
   - If you encounter a logical contradiction between code and specs, or between two specification documents: **STOP IMMEDIATELY AND ASK THE USER**. Unilaterally modifying frozen specification files is strictly forbidden.
4. **Zero Type Suppressions**:
   - Using `// @ts-ignore`, `// @ts-nocheck`, `// @ts-expect-error`, or casting as `as any` to silence the compiler is **STRICTLY PROHIBITED**. Fix the underlying type signature or use proper type guards and Zod schemas.
5. **STRICT PROHIBITION of Agent Git Commits & Pushes**:
   - AI agents and automated harnesses **MUST NEVER** execute `git commit` or `git push`. Only the human engineer may review and commit code.
6. **Mandatory Documentation & Specs Pre-Read**:
   - Before creating database migrations, Server Actions, or UI pages, you **MUST** read `docs/specs/FSD.md`, `docs/specs/PRD.md`, `DESIGN.md`, and official tech documentation (e.g., Supabase Auth/RLS, Next.js Server Components).
7. **Mandatory Design Assets & Inspiration Usage**:
   - Inspect `docs/design/inspiration/`, `docs/specs/LOGO_DESIGN_BRIEF.md`, and screen design prompts before building UI. Generic monochromatic AI slop without visual identity, logo, or styled UI patterns is strictly forbidden.
   - **The references must be the human's.** If `docs/design/inspiration/` holds no human-supplied file (anything except `notes.md`/`README.md`/`NOTES_TEMPLATE.md`/dotfiles), **STOP and ask** — do not create the logo, the component inventory, `DESIGN.md`, or screen prompts to "make progress". `notes.md` is your analysis, never the reference. Do not invent a benchmark that cites no existing file.

8. **Hydration-Free Rendering (Server-First)**:
   - Server-render by default: `Date.now()`, `Math.random()`, `localStorage`/`sessionStorage`, and locale/time formatting (`toLocaleString`, `toLocaleDateString`) MUST NOT run during the initial render of a hydrated component.
   - Format currency/date on the **server** with a fixed locale + timezone (`Intl.NumberFormat('id-ID', { timeZone: 'Asia/Jakarta' })`), or inside `useEffect` after mount — never inline in JSX.
   - `'use client'` is allowed **only** on leaf components that genuinely need browser interaction, and each one records its justification in `VERIFY_LOCAL.md` §4C. A page-level directive for state alone is not a justification.
   - Rendering a user-specific or time-sensitive value that the server cannot know → read it in `useEffect` (with an explicit loading/default render), or use `next/dynamic` with `{ ssr: false }`. `suppressHydrationWarning` is a last resort for one known-unknowable node, never a fix for a whole subtree.

---

## 1.1 Strict Anti-AI-Slop Code Directives (BANNED PATTERNS)

To prevent AI generated bloat, low-quality code, and hallucinations:

1. **BANNED: Redundant Explanatory Comments**:
   - ❌ **FORBIDDEN**: Explaining obvious code (e.g., `// Increment counter` above `counter++`, or `// Import React` above imports).
   - ❌ **FORBIDDEN**: Stub comments like `// TODO: Implement security here` or `// Add your logic`.
   - ✅ **RULE**: Code must be self-documenting. ONLY comment non-obvious business logic, domain formulas, or deliberate workarounds with a clear rationale comment naming the upgrade path.

2. **BANNED: Duplicated / Verbose Logic (DRY Violation)**:
   - ❌ **FORBIDDEN**: Copy-pasting identical data fetching, auth checks, or validation routines across multiple endpoints.
   - ✅ **RULE**: Extract reusable utility functions, custom hooks, or middleware. Functions > 50 lines must be justified or decomposed.

3. **BANNED: Hallucinated Libraries & Deprecated APIs**:
   - ❌ **FORBIDDEN**: Importing non-existent NPM packages or inventing APIs not in official documentation.
   - ❌ **FORBIDDEN**: Using deprecated packages (e.g., `@supabase/auth-helpers-nextjs`, `bodyParser`, `request`).
   - ✅ **RULE**: Verify package existence in `package.json` before importing. Use current dynamic APIs (e.g. `await cookies()`, `await headers()` in Next.js 15+).

4. **BANNED: Silent Failures & Empty Catch Blocks**:
   - ❌ **FORBIDDEN**: `try { ... } catch (e) {}` (eating errors silently without logging or rethrowing).
   - ❌ **FORBIDDEN**: Returning fake static UUIDs (e.g., `'11111111-...'`) in production code.
   - ✅ **RULE**: All errors must be explicitly logged, handled, or returned to the client as typed error responses.

5. **BANNED: Insecure Input Handling & Hardcoded Secrets**:
   - ❌ **FORBIDDEN**: Hardcoded API keys, tokens, database passwords in source code.
   - ❌ **FORBIDDEN**: Raw SQL concatenation (SQL injection vulnerability).
   - ✅ **RULE**: Validate 100% of external inputs with Zod schemas. Read secrets exclusively from `process.env`.

6. **BANNED: Unprotected Read-Modify-Write (Race Conditions)**:
   - ❌ **FORBIDDEN**: Check-then-act across two queries (read stock → compute → write, no lock).
   - ❌ **FORBIDDEN**: Non-idempotent webhook/callback handlers (Stripe/Midtrans/Xendit retries will double-apply).
   - ✅ **RULE**: Any mutation of inventory, balances, counters, booking slots, or status transitions MUST use a DB transaction with a row lock (`SELECT ... FOR UPDATE` via a stored procedure/RPC), a unique constraint, or compare-and-swap (`UPDATE ... WHERE version = N`).
   - ✅ **RULE**: Webhooks dedupe on the provider's event ID (unique index). Frontend disables submit while pending and sends an idempotency key.

---

## 1.2 Domain Reasoning & Semantic Sanity (Think Before You Type)

> Structurally valid code that is semantically nonsensical is a critical failure. Reason about the domain, not just the checklist.

1. **Semantic Sanity Gate (STOP)**: Before creating any entity, field, page, or menu, ask *"Does this belong to THIS domain?"*. If it contradicts the domain (e.g., a *"Medicine List"* inside a *Motorcycle Rental* app, a *"Payroll"* section in a *Point of Sale*): **STOP AND ASK THE USER**. Never invent domain entities absent from `SCOPE_STATEMENT.md` / `FSD.md`.
2. **Vocabulary Consistency**: Use the ubiquitous language from `CONTEXT.md` / `FSD.md` verbatim. A `Rental` is not an `Order`; a `Tenant` is not a `User`. Never rename domain concepts.
3. **Logical Consistency**: Enforce legal state transitions only (an invoice cannot go `PAID → DRAFT`; a rental cannot be `RETURNED` before `ACTIVE`). No orphan features: every screen traces to an `F-xx`, every field has a reason.
4. **Escalate, Never Guess Silently**: If specs contradict, a business rule would be violated, or you cannot justify a file/table/feature from the specs — STOP and ask. A blocked agent asking one clear question is correct; a confident agent shipping an out-of-domain feature is a failure.

---

## 2. Official Documentation & Framework Version Rules

**Always verify installed versions before writing code (`npm list next react @supabase/ssr zod`):**

### 2.1 Next.js 15 / 16 Breaking Changes & Dynamic APIs
- **Next.js 16 Proxy Architecture**: Be aware that in Next.js 16, traditional `middleware.ts` is superseded by `proxy.ts`. Check `package.json` for installed version.
- **Async Dynamic Request APIs (Mandatory `await`)**:
  In modern Next.js App Router, dynamic request functions are asynchronous:
  ```typescript
  // ✅ CORRECT:
  const cookieStore = await cookies();
  const token = cookieStore.get('auth_token')?.value;

  const headersList = await headers();
  const userAgent = headersList.get('user-agent');

  // Dynamic page params must be awaited in Next.js 15+:
  export default async function Page({ params }: { params: Promise<{ id: string }> }) {
    const { id } = await params;
    return <DetailView id={id} />;
  }
  ```
- **Supabase Server Auth Verification**:
  Always use `getUser()` for server-side authorization checks. Never rely on `getSession()` on the server because `getSession()` does not validate the JWT authenticity against the Supabase Auth server:
  ```typescript
  // ✅ CORRECT server auth verification:
  const { data: { user }, error } = await supabase.auth.getUser();
  if (error || !user) redirect('/login');
  ```

### 2.2 Next.js 16.3+ Cache Components & Instant Navigation Guardrails
*(Adapted from `vercel/next.js` `next-cache-components-adoption` & `next-cache-components-optimizer`, MIT)*

When enabling `cacheComponents: true` in an App Router project (Next.js 16.3+):
- **Clean Config Prerequisites**: Use top-level `cacheComponents: true`; remove deprecated/fatal `experimental.dynamicIO` and legacy route segment exports (`export const dynamic`, `revalidate`, `fetchCache`) before migrating. Prefer bundled version-matched docs under `node_modules/next/dist/docs/` when troubleshooting build errors.
- **3 Blocker Classes**:
  1. *Request-time reads* (`cookies()`, `headers()`, `await params`, `await searchParams`): Never `await` at the top of a page/layout if the shell should prerender — pass the `params`/`searchParams` promise into a `<Suspense>`-wrapped child and `await` inside, or wrap safely reusable reads in `"use cache"` with explicit `cacheLife` and post-mutation revalidation.
  2. *Sync-IO at module/render time* (`new Date()`, `Date.now()`, `Math.random()`, `crypto.randomUUID()`): Fails the build even with `export const instant = false`.
  3. *Client hooks in shared layouts* (`usePathname()`, `useSearchParams()` in root nav/header): Wrap in `<Suspense>` or they block every dynamic route (`blocking-prerender-client-hook`).
- **Never Defeat Security Gates**: Do NOT blindly wrap an auth/access gate (`verifyAccess()`, auth redirect, feature-flag gate) in `<Suspense>` to silence a build error. Keep a deliberate, documented `export const instant = false` block (with an explicit rationale comment), move route gating to `proxy.ts`, or enforce authorization inside a Data Access Layer (DAL).
- **Top-Down Adoption & Trustworthy Shell Verification**: Adopt feature-by-feature top-down (layouts before pages; `npx @next/codemod@latest cache-components-instant-false ./app` supports incremental PRs). Never treat a `◐ (Partial Prerender)` build glyph alone as proof — a `<Suspense>` placed too high still produces an empty shell. Verify both initial loads (hard navigation) and client transitions (soft navigation) in a browser or with `@next/playwright` `instant()` against a production test build (exposing `experimental.exposeTestingApiInProductionBuild` strictly in non-production test environments), and verify that mutations invalidate newly cached reads.

---

## 3. Multi-Layer Security Architecture & Database Access

### 3.1 Sensitive Business Data Protection (No Client DOM/Network Leaks)
- **Database View Isolation**: Sensitive cost prices (`buy_price`), profit margins, or confidential compensation figures must be excluded at the database view level (`products_cashier_view`, `employee_public_view`) with `security_invoker = true`.
- **Zero Client Cache Leaks**: Never cache sensitive business metrics or cost data in client-side storage (`localStorage`, `sessionStorage`, `IndexedDB`).
- **Hardened Security Definer Functions**:
  All PostgreSQL stored procedures and trigger functions declared as `SECURITY DEFINER` **MUST explicitly set `search_path`** to prevent privilege escalation attacks:
  ```sql
  CREATE OR REPLACE FUNCTION get_current_user_org_id()
  RETURNS UUID AS $$
    SELECT org_id FROM public.users WHERE id = auth.uid() AND is_active = TRUE;
  $$ LANGUAGE sql SECURITY DEFINER SET search_path = public, pg_temp STABLE;
  ```

---

## 4. Mutation Integrity, Concurrency & Ergonomics

### 4.1 Atomic Mutations & Deadlock Prevention
- High-risk state-changing operations (checkouts, balance transfers, seat reservations) must be executed inside database transactions or atomic stored procedures (`rpc_execute_*`).
- **Deterministic Row-Locking Order**: When locking multiple rows with `SELECT ... FOR UPDATE`, always lock them in a consistent, deterministic order (e.g., `ORDER BY id ASC` or `ORDER BY product_id ASC`) to eliminate cross-transaction deadlocks.

### 4.2 Idempotency & Interaction Safety
- Include an `Idempotency-Key` (UUID v4) on all state-changing `POST`/`PUT` requests.
- Prevent double-submit: Debounce submit handlers and guard against keyboard repeat (`event.repeat`).

### 4.3 Mobile & Touch Ergonomics
- Interactive tap targets (buttons, steppers, table action icons) **MUST meet minimum ≥ 44px × 44px** (`h-11`).
- Never rely exclusively on desktop keyboard shortcuts (`F2`, `F4`); always provide accessible on-screen touch actions for mobile and tablet users.
- Form inputs on mobile must specify `text-base` (`16px`) to prevent iOS Safari auto-zoom viewport distortion.

---

## 5. Engineering Standards & Code Quality

### 5.1 TypeScript Configuration
- `tsconfig.json` MUST enforce `strict: true` and `noUncheckedIndexedAccess: true` to prevent undefined array access bugs:
  ```json
  {
    "compilerOptions": {
      "strict": true,
      "noUncheckedIndexedAccess": true
    }
  }
  ```

### 5.2 Form & Notification UX Protocols
- **Anti-Disabled Pristine Button Rule**: Form submit buttons MUST NOT be `disabled` in pristine/untouched state. Clicking submit executes client-side validation, smooth-scrolls, and auto-focuses the first invalid field.
- **Calibrated Toast Dismissal**:
  - Success & Info notifications: Auto-dismiss allowed after ≥ 4000ms with hover/focus pause.
  - Error & Offline Warning notifications: **STRICTLY FORBIDDEN to auto-dismiss**. Must remain visible until user dismisses or condition resolves.

### 5.3 Spreadsheet Export Formula Injection Neutralization
When exporting user-generated text to CSV/Excel:
```typescript
export function sanitizeCSVCell(value: unknown): string {
  if (typeof value !== 'string') return String(value ?? '');
  // Only escape string cells starting with formula triggers; pure negative numbers remain unescaped:
  const formulaTriggers = ['=', '+', '-', '@', '\t', '\r'];
  if (formulaTriggers.some(trigger => value.startsWith(trigger)) && !/^-?\d+(\.\d+)?$/.test(value)) {
    return `'${value}`;
  }
  return value;
}
```

---

## 6. Specification Alignment & Screen ID Verification

- Every UI component and route MUST correspond to its designated Screen ID (`SCR-xx`) defined in `docs/specs/DESIGN_SPEC.md` and `docs/specs/SITEMAP.md`.
- All colors, borders, and typography MUST reference semantic CSS tokens from `./DESIGN.md` at project root (e.g., `bg-background`, `border-border-input`, `text-foreground`).
- Never introduce arbitrary ad-hoc Tailwind colors (e.g., `bg-purple-600`, `text-blue-500`) unless explicitly defined in `DESIGN.md`.

---

## Prototype & Design Token Fidelity (M04 -> M06)

- **Prototype source of truth**: Every screen frozen in M04 lives under `docs/design/screens/<role>/` (mapped in `docs/specs/SITEMAP.md` and `docs/specs/DESIGN_SPEC.md`). Port its layout, hierarchy, spacing, colors, and micro-interactions verbatim — never invent layouts from memory.
- **Design tokens**: Take every color, font size, radius, and spacing value from root `./DESIGN.md` (created in M04). Record `SCR-xx` port traceability in component tests or a screen manifest; never leak `SCR-xx`, `REQ-xx`, or `M06-xx` codes into user-facing UI markup.
