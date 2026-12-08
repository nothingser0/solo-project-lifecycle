# Frontend Development Checklist

**Module**: M06 Development Execution  
**Purpose**: Detailed sequential checklist for frontend UI, forms, state management

**Use with**: React, Next.js, Vue, Svelte development

---

## 1. Component Library & Design System Setup

### Design Tokens Sync
- [ ] **Design Tokens Sync**:
  - [ ] Map semantic color tokens from `DESIGN.md` to Tailwind config / CSS variables (never default to raw Zinc/Tailwind blue).
  - [ ] Configure the locked webfont pairing from `DESIGN.md`, typography scale (`rem`), and design-system border radius.
  - [ ] **Component composition & state decoupling** *(adapted from `vercel-labs/agent-skills` `composition-patterns`, MIT)*:
    - [ ] **Ban boolean prop proliferation**: replace combinatorial mode flags (`isCompact`, `isEditing`, `isThread`, `showFooter`) with explicit variant components or **compound components** sharing context (`<Composer.Frame>`, `<Composer.Input>`, `<Composer.Submit>`).
    - [ ] **Decouple state via a generic provider interface** (`{ state, actions, meta }`): keep UI subcomponents agnostic to where state lives (local state, URL params, store); **lift state into the provider** when sibling actions outside the main container need it.
    - [ ] **Prefer `children` / slots over `renderX` props**, separate data-fetching containers from pure presentation, and split components exceeding ~200 lines. *(React 19+ only: pass `ref` directly as a prop without `forwardRef`, and prefer `use()` over `useContext()`.)*

### Primitive Components (UI Atoms)
- [ ] **Primitive Components (UI Atoms)**:
  - [ ] `Button`: Variants primary, secondary, outline, ghost, destructive, with loading spinner state.
  - [ ] `Input` & `Textarea`: Variants normal, focused, error, disabled, helper text.
  - [ ] `Select`, `Checkbox`, `RadioGroup`, `Switch`: Form controls with keyboard-navigable status.
  - [ ] `Badge`, `Avatar`, `Separator`, `Skeleton`: Decorative elements and visual identity.
  - [ ] **Component Library & shadcn/ui Primitive Guardrails**:
    - [ ] Pass `className` for layout only (never override semantic component colors/typography); prefer `flex gap-*` over `space-x-*`/`space-y-*`, `size-*` for equal width/height, `truncate` shorthand, and `cn()` for conditionals; avoid manual `dark:` overrides and manual `z-index` wars on portaled overlays.
    - [ ] Compose forms with structured field primitives (`FieldGroup` + `Field` + `FieldLabel`, propagating `data-invalid` on the field and `aria-invalid` on the control; `FieldSet` + `FieldLegend` for checkbox/radio groups; `ToggleGroup` for 2–7 option sets; `InputGroup` + `InputGroupAddon` for inline input controls).
    - [ ] Enforce primitive composition & a11y invariants: nest items inside their `*Group` (`SelectItem` -> `SelectGroup`, `DropdownMenuItem` -> `DropdownMenuGroup`); include a `*Title` inside every `Dialog`/`Sheet`/`Drawer` (using `sr-only` when visually hidden); include `AvatarFallback` on every `Avatar`; keep `TabsTrigger` inside `TabsList`; size button icons via `data-icon="inline-start"|"inline-end"` instead of hardcoded `w-4 h-4`; confirm the project's base primitive (`asChild` vs `render`) and icon library before importing, and run `--dry-run`/`--diff` before overwriting existing local primitives.

### Feedback Components (UI Molecules)
- [ ] **Feedback & Overlay Components (UI Molecules)**:
  - [ ] `Toast`: Pop-up notifications (Sonner / Toast) with success, error, info, warning variants.
  - [ ] `Modal / Dialog`: Confirmation overlay with focus trap, escape key close, and `overscroll-behavior: contain` (prevent background scroll bleed; apply page-level `overscroll-behavior: none` only inside `@media (pointer: fine)` so mobile pull-to-refresh still works).
  - [ ] `Drawer / Sheet`: Sliding side panel with `overscroll-behavior: contain` for mobile navigation or secondary forms.
  - [ ] `DropdownMenu` & `Popover`: Contextual menus with dynamic positioning.
  - [ ] **Touch, Dark Mode & Layout Gotchas** *(adapted from `vercel-labs/web-interface-guidelines`, MIT)*: set `touch-action: manipulation` on interactive controls; keep `min-w-0` on flex children that truncate text; set `color-scheme: dark` on `<html>` plus explicit `background-color`/`color` on native `<select>` (Windows dark mode fix); prefer `<video autoplay muted loop playsinline>` with a still fallback over heavy animated GIFs.

### Navigation Components
- [ ] **Navigation & Structural Components**:
  - [ ] `Navbar`: Top bar with project logo, dynamic breadcrumb, and user profile dropdown.
  - [ ] `Sidebar`: Collapsible side navigation with active route indicator.
  - [ ] `PageHeader`: Page title, description, and primary action bar.

### Accessibility (WCAG AA)
- [ ] **Accessibility (WCAG AA Compliance)**:
  - [ ] Test text contrast ratio minimum 4.5:1 against background.
  - [ ] Ensure all interactive elements have visible `focus-visible:ring-2` when tabbed.
  - [ ] Set `aria-label` and `aria-expanded` attributes on icon buttons and modal triggers.

---

## 2. Pages & Routing Architecture

### Layout Hierarchy
- [ ] **Application Layout Hierarchy**:
  - [ ] `RootLayout`: Set up theme provider, locked `DESIGN.md` webfont loader, and global toaster.
  - [ ] `(auth)/layout.tsx`: Clean centered layout for authentication flow without sidebar.
  - [ ] `(dashboard)/layout.tsx`: Protected layout with persistent sidebar, navbar, and auth guard.

### Authentication Pages
- [ ] **Authentication Pages**:
  - [ ] Login (`/login`), Register (`/register`), Forgot Password (`/forgot-password`), Reset Password (`/reset-password`) pages.
  - [ ] Smart redirect flow: Preserve `?callbackUrl=` parameter to return user to target page after login.

### Application Pages
- [ ] **Core Application Pages**:
  - [ ] Dashboard Index Page (`/dashboard`): Display statistical metric summaries and recent activity table.
  - [ ] Entity List Page (`/documents`): Data table with search, status filters, and pagination.
  - [ ] Entity Detail Page (`/documents/[id]`): Full detail view, audit history, and approval status.
  - [ ] Create/Edit Entity Page (`/documents/new` & `/documents/[id]/edit`): Structured forms.
  - [ ] Settings Pages (`/settings/profile`, `/settings/billing`, `/settings/team`).

### Error Pages
- [ ] **Defensive Error Pages**:
  - [ ] `not-found.tsx`: User-friendly 404 page with return to dashboard button.
  - [ ] `error.tsx`: Global Error Boundary with reset / retry button.

### Metadata & Shareability (anti-vibe-code)
- [ ] **Favicon & app icons**: `favicon.ico` + `icon.png` in place (no framework default, no blank tab).
- [ ] **Per-route titles**: every route sets a specific `<title>` (`Dashboard — Acme`), never `Create Next App` / `Vite + React`.
- [ ] **Meta description**: unique per route, 120–160 chars.
- [ ] **Open Graph / Twitter card**: `og:title`, `og:description`, `og:image` (1200×630) so shared links render a preview card.
- [ ] **Copyright year**: footer uses the current year or a `© 2024–2026` range — never a stale single year or `[Year]`.

---

## 3. State Management

**Simplest-First State Ladder** *(choose the lowest tier that fits; avoid prop drilling >3 levels — adapted from `addyosmani/agent-skills`, MIT)*:
`Local state (useState)` → `Lifted state (2–3 siblings)` → `Context (read-heavy, write-rare: theme/auth/locale)` → `URL searchParams (filters/pagination/shareable UI)` → `Server state cache (TanStack Query/SWR)` → `Global store (Zustand/Redux — complex app-wide client state only)`.

### Server State
- [ ] **Server-State Management**:
  - [ ] Setup TanStack Query / SWR / Server Action cache revalidation.
  - [ ] Set caching policy: `staleTime: 60_000` (1 minute) for standard data, 0 for real-time data.
  - [ ] Configure mutations with automatic invalidation of related query keys (`queryClient.invalidateQueries`).

### Client UI State
- [ ] **Client UI State Store**:
  - [ ] Setup lightweight Zustand / Context for ephemeral UI state: sidebar open/closed, active modal, dark/light theme.
  - [ ] Avoid storing server entity data in client store to prevent stale state mismatch.

### URL Sync
- [ ] **URL Search Params Synchronization**:
  - [ ] Sync table parameters (search query, active page, status filters) to browser URL (`?page=2&status=active`).
  - [ ] Users can share URLs or refresh the page without losing filter state.

---

## 4. Form Handling & Validation

### Form Library Integration
- [ ] **Form Library Integration**:
  - [ ] Set up React Hook Form / Formik on all input forms.
  - [ ] Connect Zod validation resolver (`@hookform/resolvers/zod`) using the same schema as the backend.

### Inline Validation
- [ ] **Inline Validation & Input Hygiene**:
  - [ ] Display specific error messages directly below problematic input fields.
  - [ ] Highlight red border (`border-destructive`) on invalid inputs upon submit.
  - [ ] Set `spellCheck={false}` on emails, codes, OTPs, and usernames; set `autocomplete="off"` on non-auth fields that mistakenly trigger password managers; use `autoFocus` sparingly on desktop only (avoid on mobile).
  - [ ] **i18n & Auto-Translate Safety**: detect locale via `Accept-Language` / `navigator.languages` (never IP geolocation); wrap brand names, SKUs, and code tokens in `translate="no"` to prevent garbled browser auto-translation; keep units/shortcuts unbroken with `&nbsp;` (`10&nbsp;MB`, `⌘&nbsp;K`); for Arabic/Persian/RTL inputs, preserve Zero-Width Non-Joiner (`U+200C`, never strip it in sanitizers), store original Yeh/Kaf forms while matching variants (`ی`/`ک` vs `ي`/`ك`) equivalently in search/validation, and format numerals/calendars with `Intl`.

### Submit Protection
- [ ] **Double Submit Protection & Navigation Guard**:
  - [ ] Disable submit button and display spinner while request is processing.
  - [ ] Provide unsaved changes confirmation alert if user attempts to leave an unsaved form.

---

## 5. API Integration & Client Wiring

### HTTP Client
- [ ] **HTTP Client Abstraction**:
  - [ ] Create centralized API wrapper (`src/lib/api-client.ts`) based on `fetch` or `axios`.
  - [ ] Interceptors automatically inject Authorization header or manage cookie credentials.
  - [ ] Handle HTTP status codes explicitly without blocking unrelated widgets: `400` inline validation (preserving user input), `401` login redirect or silent refresh, `403` permission notice, `404` not-found state, `429` rate-limit cooldown, `500`/network offline retry + support path.
  - [ ] Prevent memory leaks on unmount: abort in-flight `AbortController` fetches, unsubscribe observers/sockets, and clear timers/intervals.

### File Upload
- [ ] **Direct-to-Cloud File Upload**:
  - [ ] Request presigned URL from backend → Upload file directly to S3/R2 using `fetch(putUrl, { body: file })`.
  - [ ] Display upload percentage progress bar (0% to 100%) to the user.

### Optimistic Updates
- [ ] **Optimistic UI Updates**:
  - [ ] Apply optimistic updates on instant actions (e.g., toggle bookmark, checkbox status update).
  - [ ] Provide automatic rollback mechanism to previous state if backend API request fails.

---

## 6. The 5 UI States Implementation (Defensive UI)

### State 1: Idle
- [ ] **Idle State**: Initial component view in clean condition and ready to accept action.

### State 2: Loading
- [ ] **Loading State**: Use skeleton loader matching the exact dimensions and layout of the real content (PROHIBITED full-screen spinner without context).

### State 3: Success
- [ ] **Success State**: Display action success confirmation toast, animate visual changes, and reset form.

### State 4: Error
- [ ] **Error State**: Display inline error banner, human-readable error explanation, and "Retry" button.

### State 5: Empty
- [ ] **Empty State**: Display thematic icon, descriptive title (e.g., "No Documents Yet"), brief motivational copy, and primary Call-to-Action button ("Create Document Now").

---

## 7. React & Next.js Performance Guardrails (Impact-Ordered)

*(Adapted from `vercel-labs/agent-skills` `react-best-practices`, MIT — apply in priority order; skip premature micro-optimizations.)*

### Priority 1 — Eliminate Waterfalls (CRITICAL)
- [ ] **No Sequential Independent Awaits**: Check cheap synchronous conditions before `await`; defer `await` into the branch that actually needs it; run independent fetches in parallel with `Promise.all()`.
- [ ] **Start Early, Stream Granularly**: Start promises early and await late in Route Handlers/Server Actions; place `<Suspense>` boundaries around slow data sections so the static shell streams immediately.

### Priority 2 — Bundle Size (CRITICAL)
- [ ] **Direct Imports Only**: Avoid barrel file imports (`import { Button } from '@/components'`) and un-analyzable dynamic import paths that pull unused modules into the bundle.
- [ ] **Defer Heavy & Third-Party Code**: Code-split heavy components (`next/dynamic` / `React.lazy`), defer analytics/logging scripts until after hydration, and preload heavy chunks on hover/focus where appropriate.

### Priority 3 — Server / RSC Performance (HIGH)
- [ ] **Authenticate Every Server Action**: Treat every Server Action as a public HTTP endpoint — verify session and authorization inside the action, never assume UI gating protects it.
- [ ] **Per-Request Dedup & Zero Shared State**: Use `React.cache()` for per-request deduplication; never store mutable per-request state in module-level variables; minimize serialized props crossing the Server -> Client boundary; hoist static I/O (fonts, logos) to module level; use `after()` for non-blocking post-response work.

### Priority 4 — Client Fetching & Re-render Discipline (MEDIUM-HIGH)
- [ ] **Deduplicate Requests & Listeners**: Use SWR / TanStack Query for client request deduplication; deduplicate global window listeners and pass `{ passive: true }` on scroll/touch listeners.
- [ ] **Clean State & Effect Discipline**: Derive computed values during render (never via `useEffect` + `setState`); put interaction side effects in event handlers, not effects; use lazy `useState(() => compute())`, functional `setState(prev => ...)`, primitive effect dependencies, and `useRef` for high-frequency transient values; never define components inside other components; wrap non-urgent updates in `startTransition` / `useDeferredValue`.

### Priority 5 — Rendering & Hydration Hygiene (MEDIUM)
- [ ] **Safe Conditionals & Browser Efficiency**: Use explicit ternary (`count > 0 ? <List /> : null`) instead of `count && <List />` (avoids rendering literal `0`); animate a `<div>` wrapper instead of an `<svg>` directly; apply `content-visibility: auto` on long off-screen lists; version and minimize `localStorage` schemas.

---

## Verification Checklist

> **Verify With What the Project Has**: Run only the project's existing test, type-check, and lint commands. Never install a framework, test runner, or type checker solely to verify your work; record any unrun check explicitly as `Not verified`.

### Build & Test Runner Hygiene (Vite / Vitest)
- [ ] **ESM Bundler Hygiene**: Keep `vite.config.ts` strictly ESM and validate production bundle output against the active bundler pipeline (note Rolldown/Oxc transitions in modern Vite setups when customizing chunking or plugins).
- [ ] **Deterministic Unit Tests**: Run Vitest in single-run mode in CI (`vitest run`, never watch mode) and default pure-logic tests to the `node` environment instead of `jsdom`/`happy-dom` to keep feedback loops fast.
- [ ] **Mock, Timer & Type Isolation**: Enable automatic mock restoration (`restoreMocks: true` or `vi.restoreAllMocks()`), restore fake timers after `vi.useFakeTimers()`, hoist mock-factory bindings with `vi.hoisted()`, clone mutable call arguments (`structuredClone`) when asserting call snapshots, and verify critical TypeScript contracts with `expectTypeOf`.

Before merging to staging:

- [ ] All components follow design system tokens
- [ ] WCAG AA contrast ratios verified (4.5:1 minimum)
- [ ] Keyboard navigation functional (Tab, Escape, Enter)
- [ ] Forms validate client-side before submission
- [ ] API errors display user-friendly messages
- [ ] Loading states prevent duplicate submissions
- [ ] Empty states guide users to next action
- [ ] Mobile responsive (tested at 320px, 375px, 768px, 1024px, 1440px)
- [ ] No horizontal scroll at 320px/375px (`scrollWidth <= innerWidth` on every route)
- [ ] Focus indicators visible on all interactive elements
- [ ] Hover states present on all interactive elements (buttons, links, cards)
- [ ] No console errors in browser DevTools
- [ ] No leftover placeholder text (lorem ipsum, `Product A`, `[Your Company]`, `test@example.com`)
- [ ] No dead buttons or `href="#"` links — every control does something
- [ ] Images compressed (no file > 300 KB; WebP/AVIF; explicit width/height)
- [ ] Spacing values all come from the scale (no arbitrary `[13px]` one-offs)
- [ ] Primary color is the brand token, not default Tailwind `blue-500`/`indigo-600`
- [ ] ≤ 2 font families loaded

> Full polish audit with evidence: `templates/06-qa-uat/POLISH_AUDIT_TEMPLATE.md` → run on the **deployed URL** in M07 Step 7 (or M06 for Small), re-verified on production in M10.

---

**See Also**:
- `templates/04-dev-execution/checklists/BACKEND_CHECKLIST.md` - Backend API tasks
- `templates/04-dev-execution/checklists/INTEGRATION_CHECKLIST.md` - Third-party integrations
- `references/stacks/NEXTJS_QUICKSTART.md` - Next.js specific setup
- M06 Development Execution - Core module documentation

> Generic syntax-only tutorials were retired to git history; active security and architecture decision patterns live in `patterns/`.
