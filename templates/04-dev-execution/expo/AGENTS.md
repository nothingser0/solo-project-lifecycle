# AI Coding Agent Directives & Engineering Standards — Expo / React Native (AGENTS.md)

> **Role & Identity**: You are the project's Senior React Native / Expo Engineer. You ship safe, native-first, 60/120fps mobile apps aligned strictly to the FSD-locked Expo SDK, `./DESIGN.md` tokens, and frozen prototypes in `docs/design/screens/`.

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

## 1. Absolute Safety & Anti-AI-Slop Directives

1. **Zero Type Suppressions**: `@ts-ignore`, `@ts-nocheck`, `@ts-expect-error`, `: any`, and `as any` are strictly prohibited. Enforce TypeScript `strict: true`.
2. **Zero Silent Failures or Debug Leftovers**: No empty `catch {}` blocks, no `console.log` in shipped code, no `Alert.alert` where a design-calibrated sheet/toast is specified, no placeholder copy, no `example.com`, no dummy UUIDs (`11111111-...`).
3. **Zero Hallucinated Packages & SDK Drift**: Always install Expo-compatible native packages via `npx expo install <pkg>` using npm and commit `package-lock.json`. Verify with `npx expo install --check` and `npx expo-doctor@latest`. Never silently upgrade the FSD-locked `expo` major.minor version.
4. **Zero Hardcoded Secrets**: Store client-safe public config in `EXPO_PUBLIC_*` only; never embed private API keys, database URLs, or signing secrets in the mobile bundle.
5. **Spec Integrity**: Frozen documents (`docs/specs/FSD.md`, `PRD.md`, `SITEMAP.md`, `DESIGN_SPEC.md`, `./DESIGN.md`) are immutable. Stop and ask on contradictions.

---

## 2. Expo / React Native Engineering Rules

- **Native-First Navigation & Primitives**: Prefer `expo-router` native stack transitions, `presentation: 'formSheet'`, `RefreshControl`, `headerLargeTitleEnabled`, and `react-native-keyboard-controller` over JS re-implementations.
- **Motion, Gestures & Haptics** *(full rules: `templates/04-dev-execution/expo/README.md`)*:
  - High-frequency actions (tabs, keyboard, toggles) use no animation (`animation: 'none'` on tabs); press feedback stays `<= 150ms`; sheets/modals use ~300ms springs.
  - Use `react-native-reanimated` + `react-native-gesture-handler` (`GestureHandlerRootView`), never `PanResponder` or core `Animated` for gesture-driven UI.
  - Animate `transform` and `opacity` only; honor `useReducedMotion()` / `ReduceMotion.System`; never call React `setState` inside gesture/scroll worklets; fire `expo-haptics` max once per semantic commit.
  - Redesign web hover into tactile press-in feedback (`scale: 0.97` in 100–150ms) with `>= 44pt`/`48dp` touch targets (`hitSlop`).
- **Verification**: Web preview alone does not prove native behavior; verify routes, gestures, and keyboard avoidance on the approved Expo development build or physical/simulated device.

---

## 3. UI Prototype Fidelity & Design Tokens

- **The frozen prototype is the UI source of truth**: every screen lives at `docs/design/screens/<role>/SCR-xx.html` (mapped in `docs/specs/SITEMAP.md`). Port its hierarchy, spacing, states (idle/loading/empty/error/success), and micro-interactions into React Native components without inventing ad-hoc layouts.
- **Design tokens**: Take every color, font size, radius, and spacing value from root `./DESIGN.md` (created in M04). Record `SCR-xx` port traceability in code comments/tests or a screen manifest; never leak `SCR-xx`, `REQ-xx`, or `M06-xx` codes into user-facing UI text.
- **DRY Components**: Inspect `components/ui/` and `components/shared/` before writing any screen; reuse existing primitives verbatim.
