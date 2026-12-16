# Worked Example 07: Field Inspection Mobile App (Expo MVP)

> **Scale**: Medium (Client · 7 P0 features + Offline-first sync + Photo upload to R2)  
> **Stack**: Expo Router (React Native) + TypeScript + `expo-sqlite` + Supabase/Postgres API  
> **Key Guardrails Applied**: `references/stacks/EXPO_QUICKSTART.md`, `patterns/offline/OFFLINE_FIRST_SYNC.md`, `AGENTS.md §1.9` (Zero Base64 in DB)

---

## 1. Intake & Scale Classification

- **Delivery**: `client` (`M03` SOW + 40% DP gate enforced before M04/M06)
- **Intake-P0-Features**: 7 (field login, assigned checklist list, offline form capture, photo upload queue, sync status indicator, supervisor approval, PDF summary)
- **Intake-Sensitive-Data**: `yes` (site photos & inspector sign-off)
- **Evaluated Scale**: `medium` (`VIABLE`, exit `0`)

---

## 2. Mobile & Offline Anti-Slop Decisions

1. **Zero `AsyncStorage` for Auth Tokens**:
   - JWT/refresh tokens stored strictly in `expo-secure-store`; public API base URL only in `EXPO_PUBLIC_API_URL`.
2. **Offline Mutation Queue (`expo-sqlite`)**:
   - Field inspections save locally first with a deterministic `client_mutation_id` (UUID) so retries on flaky 3G networks are 100% idempotent.
3. **Zero Base64 in Database**:
   - Photos are compressed locally and uploaded via presigned R2 URLs when online; only the resulting object key/URL is persisted in PostgreSQL.
4. **M07 Real-Device Verification**:
   - `VERIFY_LOCAL.md` recorded physical Android/iOS airplane-mode toggle tests, safe-area inset checks, and `>= 44x44px` tap targets.
