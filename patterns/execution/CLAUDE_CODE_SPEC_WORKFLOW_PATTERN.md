# Claude Code Spec-Driven Development & Context Optimization Pattern

> **Module**: M05 (Architecture & Specs) & M06 (Development Execution)  
> **Source**: Adapted from a published Claude-Code spec-driven workflow (context optimization system).  
> **Scope**: Structured feature development pipelines (`Requirements → Design → Tasks → Implementation`), streamlined bug-fix workflows (`Report → Analyze → Fix → Verify`), and mapping steering documents to this framework's canonical root harness (`CONTEXT.md`, `ARCHITECTURE.md`, `CONVENTIONS.md`, `TODO.md`) while obeying `SKILL.md` progressive on-demand loading (never bulk pre-loading the framework repo).

---

## 1. Spec-Driven Development & Bug-Fix Pipelines

### A. Spec Workflow (New Features)
1. **Requirements**: Define user stories and precise acceptance criteria (`docs/pm/SCOPE_STATEMENT.md` / `docs/specs/PRD.md`).
2. **Design**: Establish high-fidelity prototype & technical architecture (`docs/specs/DESIGN_SPEC.md` / `docs/specs/FSD.md`).
3. **Tasks**: Break down implementation into atomic, 1-to-1 `TODO.md` tasks (M06 Step 5).
4. **Implementation**: Execute **one task per turn** with human verification before `[x]` (`SKILL.md` Core Rule 3(e)).

### B. Bug Fix Workflow (Quick Resolution)
1. **Report**: Document bug symptoms and reproduce steps (`docs/qa/BUG_REPORT.md`).
2. **Analyze**: Investigate root cause and isolate affected symbols within Change Fence boundaries.
3. **Fix**: Implement targeted patch on `fix/*` (commits remain `HUMAN-ONLY`).
4. **Verify**: Confirm resolution with regression tests and paste raw command output.

---

## 2. Steering Documents & Canonical Framework Mapping

In `solo-project-lifecycle`, steering context lives in the root harness deployed at M06 (never invent duplicate `product.md`/`tech.md`/`structure.md` files):
* **`CONTEXT.md`** *(maps to `product.md`)*: Core business goals, target audience, and closed feature scope.
* **`ARCHITECTURE.md` + `docs/specs/FSD.md`** *(maps to `tech.md`)*: Locked tech stack versions, libraries, and architectural decisions.
* **`CONVENTIONS.md` + `AGENTS.md`** *(maps to `structure.md`)*: Repository directory layout, anti-slop rules, and file-naming standards.

---

## 3. Token Optimization & Progressive Context Loading

Per `SKILL.md` Context Budget (hard limits, never bulk pre-load):
* **On-Demand Only**: Load only the active phase module + the one template being filled + at most 1–2 explicitly referenced guides (~10k tokens per phase).
* **Sub-Agent Scoped Handoff**: When delegating a sub-task, pass only the narrow task spec and exact target file paths — never bulk-dump the entire `templates/` or `docs/` tree into context.
