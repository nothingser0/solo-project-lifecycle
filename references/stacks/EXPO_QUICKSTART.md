# Expo (React Native) Quickstart

> **Purpose**: Production-ready Expo Router mobile architecture and verification rules for **M05–M06**.
> **Package Versions**: Always query live versions via `./scripts/verify/check-package-versions.sh expo` before locking `FSD.md`.

---

## 1. Recommended Stack Shape

- **Framework**: `expo` (Managed Workflow) + `expo-router` (file-based routing)
- **UI & Styling**: `nativewind` or `react-native-paper` / custom tokens mapped from `DESIGN.md`
- **Data & Auth**: `@tanstack/react-query` + `expo-secure-store` (never `AsyncStorage` for JWT/tokens)
- **Offline / Local Cache**: `expo-sqlite` or `mmkv` (for offline-first queue)

## 2. Folder Layout

```text
app/
├── _layout.tsx          # Root providers, fonts, auth guard
├── (auth)/              # login.tsx, register.tsx
├── (tabs)/              # Primary bottom-tab screens
components/              # Reusable UI primitives (44x44px min tap target)
lib/
├── api.ts               # Typed fetch client + token refresh
└── storage.ts           # SecureStore wrapper
```

## 3. Guardrails & Verify Probes

- **Secrets**: Never bundle API secrets in `EXPO_PUBLIC_*` variables; only public base URLs and anon keys belong in client env.
- **Typecheck & Doctor**: `npx expo-doctor && npx tsc --noEmit`
- **Real-device check**: Verify keyboard avoidance, safe-area insets, and offline banner on a physical device or emulator before M07 sign-off.
