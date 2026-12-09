# AI Agent Guidelines - Serverless Project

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

- **AWS Lambda**: https://docs.aws.amazon.com/lambda/
- **AWS SAM**: https://docs.aws.amazon.com/serverless-application-model/
- **Serverless Framework**: https://www.serverless.com/framework/docs
- **API Gateway**: https://docs.aws.amazon.com/apigateway/
- **DynamoDB**: https://docs.aws.amazon.com/dynamodb/

**Why**: Serverless platforms evolve rapidly. This project uses:
- Check serverless.yml or template.yaml for runtime versions
- Lambda runtimes: Node.js 20.x, Python 3.12, or custom

### Version-Specific Syntax Enforcement

| API Category | Docs URL | Common Version Conflicts |
|:-------------|:---------|:-------------------------|
| **Lambda Handler** | https://docs.aws.amazon.com/lambda/latest/dg/nodejs-handler.html | Handler signature changes |
| **API Gateway Events** | https://docs.aws.amazon.com/lambda/latest/dg/services-apigateway.html | Event structure evolves |
| **IAM Policies** | https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies.html | Policy syntax strictness |
| **CloudFormation** | https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/ | Resource types added |

**Enforcement Rules**:
1. Functions must be stateless (no local storage persistence)
2. Optimize for cold starts (minimize dependencies)
3. Use environment variables for configuration
4. Set appropriate timeout and memory limits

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
1. **Stateless**: No shared state between invocations
2. **Idempotent**: Same input = same output (handle retries)
3. **Async**: Use async/await for I/O operations
4. **Error Handling**: Return proper HTTP status codes
5. **Logging**: Use structured logging (JSON)

## Infrastructure as Code
- **AWS SAM**: `template.yaml` defines resources
- **Serverless Framework**: `serverless.yml` configuration
- **Deploy**: `sam deploy` or `serverless deploy`
- **Local Testing**: `sam local start-api`

## Database
- **DynamoDB**: NoSQL database (pay-per-use)
- **RDS Proxy**: For relational databases (connection pooling)
- **No Long Connections**: Use connection pooling or DynamoDB

## Testing
- **Unit**: Jest or pytest for handler logic
- **Integration**: SAM local invoke or Serverless offline
- **E2E**: Deploy to test stage

## Security
- **IAM**: Least privilege principle (function-specific roles)
- **Secrets**: Use AWS Secrets Manager or Parameter Store
- **API Keys**: API Gateway API keys for public endpoints
- ❌ No secrets in environment variables (use Secrets Manager)

## Build Commands
- **SAM**: `sam build && sam deploy`
- **Serverless**: `serverless deploy`
- **Local**: `sam local start-api` or `serverless offline`
- **Logs**: `sam logs` or `serverless logs -f functionName`

## Performance
- **Cold Starts**: Minimize package size, use provisioned concurrency
- **Memory**: Right-size memory (CPU scales with memory)
- **Timeouts**: Set realistic timeout (max 15 minutes for Lambda)
- **Concurrent Executions**: Monitor throttling

---

## Prototype & Design Token Fidelity (M04 -> M06)

- **Prototype source of truth**: Every screen frozen in M04 lives under `docs/design/screens/<role>/` (mapped in `docs/specs/SITEMAP.md` and `docs/specs/DESIGN_SPEC.md`). Port its layout, hierarchy, spacing, colors, and micro-interactions verbatim — never invent layouts from memory.
- **Design tokens**: Take every color, font size, radius, and spacing value from root `./DESIGN.md` (created in M04). Record `SCR-xx` port traceability in component tests or a screen manifest; never leak `SCR-xx`, `REQ-xx`, or `M06-xx` codes into user-facing UI markup.
