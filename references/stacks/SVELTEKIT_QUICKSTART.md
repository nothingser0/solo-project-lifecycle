# SvelteKit Quickstart (Full-Stack TypeScript)

> **Purpose**: Lean full-stack SvelteKit architecture, form actions, and verification rules for **M05–M06**.
> **Package Versions**: Always query live versions via `./scripts/verify/check-package-versions.sh sveltekit` before locking `FSD.md`.

---

## 1. Recommended Stack Shape

- **Framework**: `@sveltejs/kit` + `svelte` 5 + TypeScript (`strict: true`)
- **Database**: `drizzle-orm` + `postgres` (or `better-sqlite3` for Small MVP)
- **Validation**: `zod` (shared client/server schemas)
- **Testing & Linting**: `svelte-check` + `vitest` + `playwright`

## 2. Folder Layout

```text
src/
├── hooks.server.ts      # Session resolution & RBAC guard
├── lib/
│   ├── server/db.ts     # Server-only DB client (never imported in client)
│   └── components/      # Reusable UI components
└── routes/
    ├── (app)/           # Authenticated routes (+page.server.ts)
    └── api/health/      # +server.ts returning DB-checked 200 OK
```

## 3. Guardrails & Verify Probes

- **Server-only isolation**: Keep secrets and DB clients under `src/lib/server/` (SvelteKit blocks client imports automatically).
- **Zero-Slop**: Use custom accessible dropdowns instead of unstyled `<select>`, and `svelte-check` must exit `0`.
- **Verify command**: `npx svelte-check --tsconfig ./tsconfig.json && npm run build`
