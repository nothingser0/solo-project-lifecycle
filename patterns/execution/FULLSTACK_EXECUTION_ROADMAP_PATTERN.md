# Full-Stack Execution Roadmap & Milestone Breakdown Pattern

> **Module**: M06 (Development Execution) & M07 (Quality Assurance)  
> **Source**: Adapted from a published MERN-stack roadmap curriculum.  
> **Scope**: Structured milestone breakdown for full-stack feature implementation. Follows the canonical M06 build sequence (**DB Schema & Migrations → Backend API & Auth → UI Primitives & Frozen Prototype Screens → Integration**) so frontend screens bind directly to verified backend contracts.

---

## 1. Phased Full-Stack Implementation Milestones

When executing a solo full-stack project (such as Next.js/MERN SaaS) in M06, follow the framework's **DB → API → Prototype** order (`docs/modules/06_DEVELOPMENT_EXECUTION.md` Step 6):

### Phase 1: Foundation, Database Schemas & Dependency Hygiene
* **Module & Dependency Hygiene**: `package.json` declares intent, `package-lock.json` pins the resolved tree — **the human developer** commits both, never only the first (`docs/AUTHORITY.md` §3 #2: AI agents never run `git commit`). `import`/`export` (ESM) versus `require` (CommonJS) in the same project is a runtime error, not a style choice.
* **Database Models**: Define rigorous schemas (Prisma/Drizzle/Supabase DDL tables or Mongoose models) with proper foreign keys, indexes, and reversible migrations verified against a real database instance.
* **JS/TS Foundations to Settle First**: strict equality (`===`), strict TypeScript (`strict: true`, zero `any`), closures and lexical scoping (`useEffect` dependency lists), and array methods (`map`/`filter`/`reduce`/`sort`).

### Phase 2: Backend API, Authentication & Security Pipeline
* **Server Setup**: Initialize Next.js/Express/FastAPI handlers with strict Zod validation, CORS middleware, and typed environment variable validation.
* **Middleware ordering is the contract**: request parsers before anything that reads `req.body`; auth verification before any handler that touches user data; the error handler last, or it never sees the error.
* **Auth & RBAC**: Connect secure authentication (`HttpOnly` cookies / Supabase Auth / Better Auth), route guards, and server-side 403 role enforcement.
* **Modular Services**: Decouple thin route handlers from service-layer business logic and structured logging (zero `console.log`).

### Phase 3: UI Primitives & Frozen Prototype Porting
* **Design System Primitives First**: Build reusable Level 1 primitives (`Button`, `Input`, `Badge`, `Modal`, `Toast`) and Level 2 composites from `COMPONENT_REQUIREMENTS.md` and `DESIGN.md`.
* **1-to-1 Prototype Screen Porting**: Port each screen from `docs/design/screens/<role>/` with controlled forms, inline validation, and all 5 UI states (`idle`, `loading`, `empty`, `error`, `success`).

### Phase 4: Client State Management & End-to-End Wiring
* **Local component state first**: `useState` / server round-trips cover most screens; introduce global state (Zustand / Context) only when state is genuinely shared across distant trees.
* **Async Side Effects & Ergonomics**: Handle `async/await` flows with `disabled={isSubmitting}` pending states, skeleton loaders, and design-system toasts (never `window.alert`/`confirm`).
