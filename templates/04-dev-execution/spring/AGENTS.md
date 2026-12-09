# AI Agent Guidelines - Spring Boot Project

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

- **Spring Boot**: https://docs.spring.io/spring-boot/docs/current/reference/html/
- **Spring Framework**: https://docs.spring.io/spring-framework/reference/
- **Java Docs**: https://docs.oracle.com/en/java/javase/21/

**Why**: Spring Boot versions have breaking changes. This project uses:
- Spring Boot 3.x (check pom.xml or build.gradle)
- Java 17+ or 21+ (check pom.xml `<java.version>`)

### Version-Specific Syntax Enforcement

| API Category | Docs URL | Common Version Conflicts |
|:-------------|:---------|:-------------------------|
| **Spring Data JPA** | https://docs.spring.io/spring-data/jpa/reference/ | Repository methods evolve |
| **Spring Security** | https://docs.spring.io/spring-security/reference/ | Config changes per version |
| **REST Controllers** | https://docs.spring.io/spring-framework/reference/web/webmvc/mvc-controller.html | Annotation patterns |
| **Bean Validation** | https://docs.spring.io/spring-framework/reference/core/validation/beanvalidation.html | Constraint annotations |

**Enforcement Rules**:
1. Check Java version: `java -version`
2. Verify Spring Boot version in pom.xml/build.gradle
3. Use constructor injection (not field injection)
4. Follow Java naming conventions (camelCase methods, PascalCase classes)

## Anti-AI-Slop Directives (ENFORCED)
1. **BANNED: Redundant Explanatory Comments** — do not narrate obvious code.
   - ❌ `// Increment counter`  |  `// Import the model`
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
1. **PascalCase**: Classes, interfaces, enums
2. **camelCase**: Methods, variables, parameters
3. **SCREAMING_SNAKE_CASE**: Constants
4. **Annotations**: Use Spring annotations (@Service, @Repository, @Component)
5. **Streams**: Use Java Streams API for collections

## Database (Spring Data JPA)
- **Entities**: JPA annotations (@Entity, @Table, @Column)
- **Repositories**: Extend JpaRepository<Entity, ID>
- **Migrations**: Use Flyway or Liquibase
- **Queries**: Use JPQL or native queries with @Query

## Testing
- **Framework**: JUnit 5 + Mockito
- **Run**: `mvn test` or `gradle test`
- **Integration**: Use @SpringBootTest

## Security
- **Authentication**: Spring Security + JWT
- **Authorization**: Method-level with @PreAuthorize
- **SQL Injection**: JPA prevents (use parameterized queries)
- ❌ No secrets in application.properties (use environment variables)

## Build Commands
- **Dev**: `mvn spring-boot:run` or `gradle bootRun`
- **Build**: `mvn clean package` or `gradle build`
- **Test**: `mvn test` or `gradle test`

---

## Prototype & Design Token Fidelity (M04 -> M06)

- **Prototype source of truth**: Every screen frozen in M04 lives under `docs/design/screens/<role>/` (mapped in `docs/specs/SITEMAP.md` and `docs/specs/DESIGN_SPEC.md`). Port its layout, hierarchy, spacing, colors, and micro-interactions verbatim — never invent layouts from memory.
- **Design tokens**: Take every color, font size, radius, and spacing value from root `./DESIGN.md` (created in M04). Record `SCR-xx` port traceability in component tests or a screen manifest; never leak `SCR-xx`, `REQ-xx`, or `M06-xx` codes into user-facing UI markup.
