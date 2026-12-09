# AI Agent Guidelines - Laravel Project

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
1. **NO Destructive Git Operations**: Running `git push --force` or `git push --force-with-lease` is STRICTLY PROHIBITED.
2. **NO Destructive Database Operations in Shared / Deployed Environments**: Running `php artisan migrate:fresh`, `migrate:reset`, or issuing raw `DROP TABLE` / `DROP DATABASE` queries against shared, staging, or production environments is STRICTLY PROHIBITED. On local disposable test databases, execute resets only when explicitly instructed.
3. **Spec Document Integrity**: Documents marked `[FROZEN]` or `[APPROVED]` (`PRD.md`, `FSD.md`, `DESIGN_SPEC.md`, `DESIGN.md`, `SCOPE_STATEMENT.md`) are immutable. If specifications contradict, STOP AND ASK THE USER. Never alter frozen specifications unilaterally.
4. **STRICT PROHIBITION of Agent Git Commits & Pushes**: AI agents and automated harnesses MUST NEVER execute `git commit`, `git push`, or `git tag`. All commit, merge, tag, and push operations are exclusively reserved for the human developer (`docs/AUTHORITY.md` §3 #2).

---

## CRITICAL: Read Project Design Specifications

**BEFORE implementing any UI component, read project design docs in docs/ folder:**

- **docs/specs/DESIGN_SPEC.md**: Per-screen 5-state specifications (SCR-XX)
- **docs/specs/SITEMAP.md**: Route structure with Screen IDs (SCR-XX)
- **DESIGN.md** (`./DESIGN.md` at project root, authored in M04): design tokens (colors, typography, z-index)

**Why**: Generic styles ≠ project design. Must match brand identity.

**For each screen/component:**
1. Find screen ID in docs/specs/SITEMAP.md (e.g., SCR-09 Dashboard)
2. Read corresponding screen section in docs/specs/DESIGN_SPEC.md
3. Check docs/design/screens/scr-09/ (or docs/design/prompts/scr-09/) if available
4. Extract design tokens from DESIGN.md (root)
5. Implement exactly as specified


## CRITICAL: Read Official Documentation First

**BEFORE implementing any feature, check official docs for current syntax:**

- **Laravel Docs**: https://laravel.com/docs (check version-specific pages)
- **PHP Docs**: https://www.php.net/manual/en/
- **Eloquent ORM**: https://laravel.com/docs/eloquent

**Why**: Laravel syntax changes between versions. This project uses:
- Laravel 11.x (check composer.json for exact version)
- Breaking changes exist between major versions (10.x vs 11.x)

### Version-Specific Syntax Enforcement

**MANDATORY: Check docs before using these APIs** (syntax changes frequently):

| API Category | Docs URL | Common Version Conflicts |
|:-------------|:---------|:-------------------------|
| **Routing** | https://laravel.com/docs/routing | Resource routes syntax evolves |
| **Eloquent Relationships** | https://laravel.com/docs/eloquent-relationships | Eager loading changes |
| **Validation** | https://laravel.com/docs/validation | Rule syntax changes per version |
| **Middleware** | https://laravel.com/docs/middleware | Registration method changes |
| **Blade Templates** | https://laravel.com/docs/blade | Component syntax evolves |
| **Migrations** | https://laravel.com/docs/migrations | Column types added/deprecated |

**Red Flags (Outdated Patterns):**

❌ **Deprecated Syntax (Verify Current Docs)**:
```php
// If you encounter errors with familiar patterns:
// 1. Check Laravel 11.x docs for that specific feature
// 2. Read upgrade guide: https://laravel.com/docs/11.x/upgrade
// 3. Verify syntax hasn't changed between versions

// Example: Route model binding still works in 11.x
Route::get('/user/{user}', function (User $user) { }); // ✅ Valid
```

**Enforcement Rules**:
1. **Before using any API**: Search Laravel docs for exact method name
2. **Check version dropdown**: Verify docs match composer.json version
3. **Run `composer show laravel/framework`**: Confirm installed version
4. **If syntax error**: Update code to match docs, not vice versa
5. **Read upgrade guide**: https://laravel.com/docs/11.x/upgrade for breaking changes

## Code Style Rules
1. **PSR-12 Standard**: Follow PHP-FIG coding standards.
2. **Eloquent Only**: No raw SQL queries. Use Eloquent ORM.
3. **File Naming**: PascalCase for classes (`UserController.php`), kebab-case for views (`user-profile.blade.php`).
4. **Validation**: Use Form Requests (`php artisan make:request StoreUserRequest`).
5. **No Magic Numbers**: Use config files (`config/app.php`) or constants.

## Database
- ORM: Eloquent (built-in)
- Migrations: `php artisan migrate`
- Seeding: `php artisan db:seed`

## Testing
- Run: `php artisan test` (PHPUnit)
- Must pass before commit

## Build Commands
- Dev: `php artisan serve`
- Build Assets: `npm run build` (Vite)
- Queue: `php artisan queue:work`

## Commit Format
```
feat: add user profile endpoint
fix: resolve token validation bug
refactor: extract payment service
```

## Anti-AI-Slop Directives (ENFORCED)
1. **BANNED: Redundant Explanatory Comments** — do not narrate obvious code.
   - ❌ `// Increment counter`  |  `// Import Request`
   - ❌ Stub comments: `// TODO: implement this later`  |  `// Add your logic here`
   - ✅ Comment ONLY non-obvious business logic, domain formulas, or deliberate workarounds.
   - ✅ Never leave commented-out dead code — delete it (git remembers).
2. **BANNED: Silent Failures** — no empty catch/except blocks; log, rethrow, or return a typed error.
3. **BANNED: Dead Code & Unused Imports** — remove unused variables, imports, and unreachable branches.
4. **RACE CONDITIONS (MANDATORY for any shared-state mutation)** — protect every read-modify-write on inventory, balances, counters, booking slots, or status transitions:
   - Use a DB transaction + row lock (lockForUpdate()), or a unique constraint / idempotency key.
   - Never "check then act" across two separate queries without a lock or constraint.
   - Webhooks and payment callbacks MUST be idempotent (dedupe on provider event ID).
   - Frontend: disable the submit button while pending + use an idempotency key to prevent double-submit.
5. **BANNED: Hallucinated APIs/Packages** — verify every import exists before using it.

---

## Anti-Patterns (NEVER)
- ❌ No raw SQL queries (use Eloquent)
- ❌ No logic in controllers (use Services/Actions)
- ❌ No hardcoded credentials
- ❌ No dd() or var_dump() in committed code
- ❌ No mass assignment without $fillable
