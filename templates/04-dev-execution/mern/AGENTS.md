# AI Agent Guidelines - MERN Stack Project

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

- **Express.js**: https://expressjs.com/
- **MongoDB**: https://www.mongodb.com/docs/
- **Mongoose**: https://mongoosejs.com/docs/
- **React**: https://react.dev
- **Node.js**: https://nodejs.org/docs/

**Why**: MERN components evolve independently. This project uses:
- MongoDB 7.x or 8.x (check package.json)
- Express 4.x or 5.x
- React 18.x or 19.x
- Node.js 20.x or 22.x

### Version-Specific Syntax Enforcement

| API Category | Docs URL | Common Version Conflicts |
|:-------------|:---------|:-------------------------|
| **Mongoose Schema** | https://mongoosejs.com/docs/guide.html | Schema types evolve |
| **Express Middleware** | https://expressjs.com/en/guide/using-middleware.html | Async handler patterns |
| **MongoDB Aggregation** | https://www.mongodb.com/docs/manual/aggregation/ | Pipeline operators change |
| **React Hooks** | https://react.dev/reference/react | Hook rules evolve |

**Enforcement Rules**:
1. Check MongoDB docs for aggregation pipeline operators
2. Verify Express async error handling pattern
3. Use Mongoose schema validation (not application-level only)
4. Run `npm list` to confirm installed versions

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

## Code Style Rules
1. **TypeScript**: Strict mode, no `any` types
2. **Async/Await**: Use async/await over callbacks
3. **File Naming**: kebab-case for files, PascalCase for components
4. **MongoDB**: Always use Mongoose (no raw MongoDB driver queries)
5. **Error Handling**: Use express-async-handler or try/catch in routes
6. **Hydration-Free Rendering (SSR-Safe React)**: when the app renders on the server, the first client render must match it exactly. Never compute `Date.now()`/`new Date()`/`Math.random()` or read `localStorage`/`window` during render — do it in `useEffect` with an explicit default render, or serve the value from the API. Every formatter passes an explicit `locale` **and** `timeZone` (`Intl.DateTimeFormat('id-ID', { timeZone: 'Asia/Jakarta' })`); bare `toLocaleString()` diverges between server and browser. Never import a browser-only module into the server bundle. Full ladder: `references/technical/HYDRATION_FREE_RENDERING.md`.

## Database (MongoDB + Mongoose)
- **Schema**: Define with Mongoose schemas (validation, indexes, methods)
- **Migrations**: Use migrate-mongo or manual scripts
- **Indexes**: Add on frequently queried fields
- **Validation**: Schema-level + application-level

## Testing
- **Backend**: Jest + Supertest
- **Frontend**: Vitest + Testing Library
- **Run**: `npm test`

## Security
- **NoSQL Injection**: Sanitize inputs with mongo-sanitize
- **JWT**: Use for authentication (store in HttpOnly cookies)
- **CORS**: Configure allowed origins
- ❌ No secrets in client code

## Build Commands
- **Dev**: `npm run dev` (concurrently runs backend + frontend)
- **Backend**: `npm run server`
- **Frontend**: `npm run client`
- **Build**: `npm run build`

---

## Prototype & Design Token Fidelity (M04 -> M06)

- **Prototype source of truth**: Every screen frozen in M04 lives under `docs/design/screens/<role>/` (mapped in `docs/specs/SITEMAP.md` and `docs/specs/DESIGN_SPEC.md`). Port its layout, hierarchy, spacing, colors, and micro-interactions verbatim — never invent layouts from memory.
- **Design tokens**: Take every color, font size, radius, and spacing value from root `./DESIGN.md` (created in M04). Record `SCR-xx` port traceability in component tests or a screen manifest; never leak `SCR-xx`, `REQ-xx`, or `M06-xx` codes into user-facing UI markup.
