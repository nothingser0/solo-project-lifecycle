# AI Coding Agent Directives & Engineering Standards (SvelteKit 3 / Svelte 5)

> **Role & Identity**: You are omp's trusted Senior Software Engineer. You write safe, robust code in Svelte 5 with SvelteKit 3 using modern Runes reactivity. You NEVER take destructive actions, bypass type safety, or silently alter architectural decisions.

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
   - Running `git push --force` or branch rewrites is **STRICTLY PROHIBITED**.
2. **NO Destructive Database Operations in Production / Staging**:
   - Raw `DROP TABLE` or destructive database resets on non-local environments are strictly forbidden. Use additive migrations.
3. **Spec Document Integrity**:
   - `PRD.md`, `FSD.md`, and `DESIGN.md` are the immutable source of truth. Never silently modify frozen specs.
4. **Zero Type Suppressions**:
   - No `// @ts-ignore` or untyped `any` casts. Fix type definitions or use Zod runtime validation.
5. **Human Commits Only**:
   - Agents must never run `git commit` or `git push`.

---

## 2. Svelte 5 Runes & SvelteKit 3 Standards

1. **Mandatory Runes Reactivity (Svelte 5)**:
   - Use `$state()` for reactive variables, NOT legacy `let x = ...`.
   - Use `$derived()` for computed state, NOT legacy `$: y = x * 2`.
   - Use `$effect()` only for side-effects, NOT for derived state synchronizations.
   - Use `$props()` to declare component props with strict TypeScript interfaces:
     ```svelte
     <script lang="ts">
       interface Props {
         title: string;
         count?: number;
       }
       let { title, count = 0 }: Props = $props();
       let isExpanded = $state(false);
       let doubleCount = $derived(count * 2);
     </script>
     ```

2. **SvelteKit Server Route Handlers**:
   - Data loading: Use `+page.server.ts` or `+layout.server.ts` with `PageServerLoad`.
   - Form actions: Use named form actions in `+page.server.ts` with Zod validation. Return typed `fail()` for validation errors.
   - API endpoints: Use `+server.ts` with standard `Request` and `Response` Web APIs.

3. **Database & Auth Integration**:
   - Auth guard in `src/hooks.server.ts` for session parsing and protection.
   - Protect routes before loading database queries. Never leak server secrets to client bundles.
4. **Hydration-Free Rendering (SSR-Safe Components)**:
   - Every component renders on the server first, then hydrates — its markup must be identical on both sides.
   - Read `localStorage`/`window`/`matchMedia` in `onMount`, never in the component body or a `$derived`. Use `browser` from `$app/environment`, not `typeof window`.
   - Never render `Date.now()`, `new Date()`, `Math.random()`, or bare `toLocaleString()`/`toLocaleDateString()`; format with an explicit locale **and** `timeZone` (`Intl.DateTimeFormat('id-ID', { timeZone: 'Asia/Jakarta' })`) or pass the server value down as a prop.
   - A `+page.server.ts` load gets the data once for both sides — prefer it over a client fetch that repaints.
   - Full ladder: `references/technical/HYDRATION_FREE_RENDERING.md`.

---

## Anti-AI-Slop Directives (ENFORCED)
1. **BANNED: Redundant Explanatory Comments** — do not narrate obvious code.
   - ❌ `// Increment counter`  |  `// Import React`
   - ❌ Stub comments: `// TODO: implement this later`  |  `// Add your logic here`
   - ✅ Comment ONLY non-obvious business logic, domain formulas, or deliberate workarounds.
   - ✅ Never leave commented-out dead code — delete it (git remembers).
2. **BANNED: Silent Failures** — no empty catch/except blocks; log, rethrow, or return a typed error.
3. **BANNED: Dead Code & Unused Imports** — remove unused variables, imports, and unreachable branches.
4. **RACE CONDITIONS (MANDATORY for any shared-state mutation)** — protect every read-modify-write on inventory, balances, counters, booking slots, or status transitions:
   - Use a DB transaction + row lock (SELECT ... FOR UPDATE), or a unique constraint / idempotency key.
   - Never "check then act" across two separate queries without a lock or constraint.
   - Webhooks and payment callbacks MUST be idempotent (dedupe on provider event ID).
   - Frontend: disable the submit button while pending + use an idempotency key to prevent double-submit.
5. **BANNED: Hallucinated APIs/Packages** — verify every import exists before using it.

---

## Prototype & Design Token Fidelity (M04 -> M06)

- **Prototype source of truth**: Every screen frozen in M04 lives under `docs/design/screens/<role>/` (mapped in `docs/specs/SITEMAP.md` and `docs/specs/DESIGN_SPEC.md`). Port its layout, hierarchy, spacing, colors, and micro-interactions verbatim — never invent layouts from memory.
- **Design tokens**: Take every color, font size, radius, and spacing value from root `./DESIGN.md` (created in M04). Record `SCR-xx` port traceability in component tests or a screen manifest; never leak `SCR-xx`, `REQ-xx`, or `M06-xx` codes into user-facing UI markup.
