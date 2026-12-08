# Expo / React Native M06 Guide

Use this path when the FSD locks Expo as the React Native framework. The M06
version gate currently supports Expo projects using npm and a committed
`package-lock.json`.

## Scaffold and pin

1. Read the exact Expo package pin and target SDK from `docs/specs/FSD.md`.
2. Create the project with the Expo template compatible with that locked SDK;
   do not use an unpinned SDK template that silently moves the project forward.
3. Install the FSD-locked `expo` package using npm and commit
   `package-lock.json`.
4. Keep the FSD entry machine-readable in `Framework Versions (Pinned)`:
   `- Expo: X.Y.Z` (the exact `expo` package version).
5. Run the M06 version gate. It compares the FSD and lockfile major.minor,
   then runs `npx expo install --check` and `npx expo-doctor@latest`.

## Development and verification

- Define lint, typecheck, unit test, and build scripts from the project's actual
  tooling; do not assume every Expo project has the same scripts.
- Verify app routes and native behavior with the project's Expo development
  build or a physical/simulated device. A web build alone does not verify native
  behavior.
- Keep platform-specific configuration and native modules aligned with the
  FSD. Re-run Expo compatibility checks after dependency changes.
- For CI, adapt the commented Expo section in
  `templates/04-dev-execution/PROJECT_CI_TEMPLATE.yml` and use `npm ci`.

## Motion, Gestures & Haptics Guardrails (Expo / React Native)

*(Adapted from `emilkowalski/skills` `animate-expo`, MIT — applies whenever an Expo screen adds animation, gestures, sheets, or haptics.)*

- **Frequency & Purpose Gate**: High-frequency actions (100+/day: tab switches, keyboard open/close, settings toggles) get **no animation** (`animation: 'none'` on tabs — peers never slide); tens/day (press feedback, row select) stay `<= 150ms`; occasional (sheets, modals) use a ~300ms spring; delight lives only in rare/first-time moments. Every animation must serve one clear purpose (*feedback*, *spatial consistency*, *state indication*, *preventing jarring change*, *explanation*, or rare *delight*).
- **Cheapest Native-First Tool Ladder**: Prefer native primitives (`expo-router` native stack transitions, `presentation: 'formSheet'`, `NativeTabs`, `RefreshControl`, `headerLargeTitleEnabled`, `react-native-keyboard-controller`) over JS re-implementations. For custom UI motion: Reanimated CSS transitions/animations for discrete state/loops -> Layout animations (`entering`/`exiting`, never `entering` on virtualized list rows) -> `useSharedValue` + `Gesture` + `useAnimatedStyle` **only** for continuous finger-driven or scroll-derived motion. Install motion packages with `npx expo install` to match the locked SDK.
- **Keep Motion Off the JS Thread (Reanimated 4 + Worklets)**:
  - Use `react-native-reanimated` + `react-native-gesture-handler` wrapped in `GestureHandlerRootView` (never `PanResponder` or core `Animated` for gesture-driven UI).
  - Never call React `setState` inside gesture or scroll handlers; drive styles from shared values via `useAnimatedStyle`.
  - Use `scheduleOnRN` (from `react-native-worklets`, replacing deprecated `runOnJS`) only in `onEnd` or threshold `useAnimatedReaction`, never per frame.
  - Use React-Compiler-safe `.get()` / `.set()` on shared values inside worklets/handlers/effects — never read or write shared values during render; mark worklet helpers with `'worklet'`.
- **Properties, Springs & Press (No Hover on Mobile)**:
  - Animate `transform` and `opacity` only (never `width`/`height`/`margin`/`flex`, Android `elevation`, or `BlurView` intensity — crossfade static layers instead). Never start from `scale(0)` (use `scale(0.9-0.97)` + `opacity: 0`).
  - Use springs (`{ duration, dampingRatio, velocity }`, adding `overshootClamping: true` at hard edges) for finger drag/fling/release, velocity-or-distance dismissal, and rubber-band resistance at boundaries. Use `Easing.bezier(0.23, 1, 0.32, 1)` (never `Easing.in` on UI).
  - Redesign web hover into press-in feedback (`scale: 0.97` in 100–150ms, commit on press-out), `44pt`/`48dp` targets via `hitSlop`, and `pressRetentionOffset`.
- **Haptics, Reduced Motion & Release Verification**:
  - Fire `expo-haptics` (`selectionAsync`, `impactAsync`, `notificationAsync`) on the **exact causal frame**, max once per semantic commit, never per frame, and never as the sole feedback.
  - Ship `useReducedMotion()` / `ReduceMotion.System` alongside the animation (drop translation/scale/overshoot, keep opacity/color state cues, use `animation: 'fade'` on screen transitions), and never animate to hardcoded heights (`allowFontScaling` changes text height — measure with `onLayout` or use transforms).
  - Verify `CADisableMinimumFrameDurationOnPhone: true` in iOS `infoPlist` for 120Hz (8ms frame budget), and **judge feel only on a release build on the slowest supported physical device** — Expo Go and simulators are not performance evidence.

## Optional EAS Build

EAS cloud builds are opt-in. Before enabling them, the project must select the
platform and build profile, configure `eas.json`, and provide the required
project and signing credentials. Treat cloud builds as a separate workflow
because they may consume paid build capacity. See the [EAS CI build guide](https://docs.expo.dev/build/building-on-ci/)
and [pre-packaged EAS workflows](https://docs.expo.dev/eas/workflows/pre-packaged-jobs/).

## Official checks

- [`expo install --check`](https://docs.expo.dev/more/expo-cli/)
- [Expo project creation](https://docs.expo.dev/get-started/create-a-project/)
- [EAS CI builds](https://docs.expo.dev/build/building-on-ci/)
