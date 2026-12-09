# AI Agent Guidelines - Nuxt Project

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

## CRITICAL: Read Official Documentation First

**BEFORE implementing any feature, check official docs for current syntax:**

- **Nuxt**: https://nuxt.com/docs
- **Vue 3**: https://vuejs.org/guide/introduction.html
- **Nitro (server engine)**: https://nitro.build/guide
- **Pinia**: https://pinia.vuejs.org/

**Why**: Nuxt 3/4/5 changed directory layout (`app/` `srcDir`), auto-imports, `useFetch`/`useAsyncData` semantics, Nitro presets (Nitro v3 / h3 v2 in Nuxt 5), and module APIs. Verify against the installed version, not memory.

---

## 1. Absolute Agent Safety Directives (NON-NEGOTIABLE)

1. **NO Destructive Git Operations**: `git push --force` and branch rewrites are **STRICTLY PROHIBITED**.
2. **NO Destructive Database Operations**: never run `DROP TABLE`, `TRUNCATE`, or destructive Prisma/ORM migration resets against staging/production.
3. **Spec Document Integrity**: documents marked `[FROZEN]` / `[APPROVED]` (`PRD.md`, `FSD.md`, `DESIGN_SPEC.md`, `DESIGN.md`, `SCOPE_STATEMENT.md`) are the immutable source of truth. Never edit them to make code fit — raise a Change Request.
4. **Human Commits Only**: AI agents must never run `git commit` or `git push`.
5. **Mandatory Specs Pre-Read**: read `AGENTS.md`, `CONTEXT.md`, `DESIGN.md`, `TODO.md`, and the FSD/`PROJECT_LITE.md` before writing code.

---

## 2. Nuxt & TypeScript Standards

1. **Type Safety**: TypeScript strict mode. Typed props with `defineProps<Props>()`, typed emits with `defineEmits<…>()`. No `any`, no `@ts-ignore`, no `as unknown as`.
2. **Composition API Only**: `<script setup lang="ts">`. Options API is not used in new code.
3. **Auto-imports Are Not a Guess**: rely on Nuxt auto-imports only for documented composables/components. Import everything else explicitly — never invent a composable name.
4. **Data Fetching (No Double-Fetch)**: Never call bare `await $fetch()` in `<script setup>` for initial page data (it fetches twice: server + client). Use `useFetch` / `useAsyncData` for initial component data — with **explicit getter/computed keys** (`() => \`post-${route.params.id}\``) whenever route, locale, or filter inputs can change without remounting — `$fetch` only for user interactions (clicks/forms), `lazy: true` / `useLazyFetch` for non-critical below-the-fold data so navigation is not blocked, and `Promise.all` inside one `useAsyncData` for parallel requests. Always handle `status === 'pending'`, `error`, and empty results — a bare `data.value.map()` hides all three.
5. **Directory Layout & Server Routes**: In Nuxt 4+, app code lives under `app/` (`~`/`@` aliases `app/`; `~~`/`@@` aliases project root), while `server/`, `shared/`, `public/`, `modules/`, and `layers/` stay at root. Privileged logic lives in `server/api/**` or `server/utils/**` *(on Nuxt 5 / Nitro v3, import server helpers explicitly from `nuxt/server` and use Web-standard `Request`/`Response`)*. Never import server-only modules into client components; guard shared code with `import.meta.server` / `import.meta.client`.
6. **SSR Composable & State Safety** *(adapted from `antfu/skills` `nuxt`, MIT)*: Never invoke Nuxt composables (`useRuntimeConfig`, `useRoute`, `useState`) at module top-level or *after* an `await` in `<script setup>` (context is lost after `await` -> `"Nuxt instance unavailable"`) — capture all composables synchronously *before* the first `await`. Use Pinia or `useState` for SSR-safe per-request state; never keep user/auth state in a module-level `ref` (leaks across requests on the server).
7. **Hybrid Rendering & Layout Discipline**: Prefer per-route `routeRules` (`prerender`, `isr`, `swr`, `ssr: false`) over forcing the entire app into SPA mode. Keep one `layouts/default.vue`; never duplicate head/meta blocks per page — use `useHead`/`useSeoMeta` (and set `format-detection: telephone=no, date=no, email=no, address=no` in `app.head.meta` to prevent iOS Safari auto-link hydration mismatches).
8. **Hydration-Free Rendering**: the same component runs on server and client — its markup must not depend on where it runs. Never read `localStorage`/`window`/`matchMedia` in the component body or a `computed` (use `onMounted`, or a server-readable cookie). Never render `Date.now()`, `new Date()`, `Math.random()`, or bare `toLocaleString()`/`toLocaleDateString()`; format with an explicit locale **and** `timeZone` (`Intl.DateTimeFormat('id-ID', { timeZone: 'Asia/Jakarta' })`) or pass the server value down as a prop. `useAsyncData`/`useFetch` need a stable `key` so both sides cache the same payload. Use `<ClientOnly>` for a genuinely client-only block — not to hide a mismatch. Full ladder: `references/technical/HYDRATION_FREE_RENDERING.md`.

---

## 3. Styling & Design Tokens

1. **Tokens from `DESIGN.md`**: colors, spacing, radii, and typography come from the frozen design tokens (via `tailwind.config.*` or CSS variables). Never introduce an off-palette hex or arbitrary spacing value.
2. **No Inline-Style Bypass**: follow the configured styling layer; do not patch around it with `:style="{ … }"`.
3. **Accessibility (WCAG 2.2 AA)**: semantic landmarks, visible focus rings, labels on every input, `alt` on every image, contrast ≥4.5:1 for body text. Keyboard-operable — no click-only handlers.
4. **Asset Weight**: `@nuxt/image` with explicit dimensions; SVG logo from `assets/logo/`. No 2MB stock heroes.

---

## 4. Security & Data Handling

1. **No Secrets in the Repo**: server secrets in `.env` (git-ignored); commit only `.env.example`. `runtimeConfig` — only `public.*` keys reach the client. Never put a secret under `runtimeConfig.public`.
2. **Server-Only Code**: use `server/utils` + `import.meta.server` guards. Never expose an ORM client or service-role key to the browser.
3. **Input Validation**: validate every server route payload with Zod (or the project's schema layer) at the boundary. Reject before touching storage.
4. **No `v-html` on user content**: it bypasses escaping. Prefer `{{ }}` interpolation; sanitize before any raw HTML.
5. **CSRF on Mutations**: non-GET endpoints validate origin/CSRF tokens.
6. **UU PDP 27/2022**: personal data (NIK, phone, address) goes only to approved storage, with retention rules from the FSD.

---

## 5. Specification Alignment

1. **Screen IDs**: every page traces to a `SCR-xx` in `DESIGN_SPEC.md`. No unmapped pages, no orphan components.
2. **5 UI States**: every data-driven view handles Default, Loading, Empty, Error, Success.
3. **Scope Discipline**: build only what the approved scope lists. New ideas go to the backlog — not into this sprint.
4. **Traceability**: each change maps to a `TODO.md` task ID; reference it in the task's evidence.

---

## 6. Anti-Slop Directives (BANNED PATTERNS)

1. **No decorative comments**: never restate the code, never leave `// TODO` stubs, never commit commented-out code.
2. **No silent failures**: empty `catch {}` blocks are banned. Surface a specific error to the user or rethrow with context.
3. **No placeholder content**: no lorem ipsum, no "Coming soon" pages, no dead buttons, no fake success toasts on failed requests.
4. **No hallucinated APIs/composables**: verify every Nuxt composable, module, and Nitro preset exists in the installed version before using it.
5. **No duplicated logic**: extract shared behaviour; a copy-pasted component with a different name is a defect.

---

## 7. Verification Before Handover

- `nuxi typecheck` — zero type errors.
- `nuxi build` — exit 0.
- The task's own `Verify` command — paste raw output as evidence.
- Report: task ID · files touched · raw output · blockers. Then 🛑 **END TURN**.

**Escalate, never guess silently**: if the spec is ambiguous, a business rule would break, or you cannot justify a file/route, stop and ask.

---

## Prototype & Design Token Fidelity (M04 -> M06)

- **Prototype source of truth**: Every screen frozen in M04 lives under `docs/design/screens/<role>/` (mapped in `docs/specs/SITEMAP.md` and `docs/specs/DESIGN_SPEC.md`). Port its layout, hierarchy, spacing, colors, and micro-interactions verbatim — never invent layouts from memory.
- **Design tokens**: Take every color, font size, radius, and spacing value from root `./DESIGN.md` (created in M04). Record `SCR-xx` port traceability in component tests or a screen manifest; never leak `SCR-xx`, `REQ-xx`, or `M06-xx` codes into user-facing UI markup.
