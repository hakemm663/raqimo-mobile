# Raqimo Mobile — Performance Playbook

Living doc. Every branch from now runs this checklist and appends a short entry
to the log at the bottom. Goal: a fast, premium app for the stores.

## 1. First rule: measure in the right build mode

Flutter has three build modes and they perform **very** differently. Most
"the app feels heavy/slow" reports are actually just debug mode.

| Mode | Command | Use for |
|------|---------|---------|
| **debug** | `flutter run` | Writing code. **JIT-compiled, asserts on, no optimization — expect jank. Never judge performance here.** |
| **profile** | `flutter run --profile` | Measuring performance (AOT + DevTools timeline). |
| **release** | `flutter run --release` / `flutter build` | What users actually get. Judge "is it fast?" here. |

Run/build always needs the backend config:
```
--dart-define=SUPABASE_URL=https://ylyxhzzwiyetkujwhflk.supabase.co \
--dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_u6sloKsN5ZRJk8IjjSX_Iw_CLn7DVvu
```

## 2. How to measure (repeatable, per branch)

1. **Frame timings / jank** — `flutter run --profile`, open DevTools → Performance,
   exercise the changed screens, look for frames over 16 ms (60 fps) / 8 ms (120 fps).
   The goal is no sustained red frames while scrolling or animating.
2. **Startup** — profile launch and read `flutter run` timeline, or watch the first
   frame time. Cold start should feel instant behind the native splash.
3. **App size** — `flutter build apk --analyze-size` (Android) /
   `flutter build ios --analyze-size`. Track the trend; investigate big jumps.
4. **Build sanity** — `flutter analyze` clean + `flutter test` green before every PR.

## 3. Standing rules (enforced in review — see CLAUDE.md §B7)

- No `TextEditingController` / `AnimationController` / `FocusNode` created in `build()`.
- `const` constructors everywhere possible; small composed widgets.
- `BlocBuilder` / `BlocSelector` on the **smallest** widget that needs the state.
- No heavy work in `build()`; no network/CPU on the main thread during scroll.
- Dispose every controller / focus node / timer.
- Images sized to their display box; avoid decoding oversized bitmaps.

## 4. Optimizations already applied

- **Bundled fonts (this branch).** Plus Jakarta Sans + Cairo are bundled as
  static weights (`assets/fonts/`, declared in `pubspec.yaml`) and `google_fonts`
  was removed. Previously the fonts were **fetched over the network on first
  launch**, causing a visible font flash + delay and a hard dependency on
  connectivity for correct text. Now text renders on the first frame, offline,
  with zero network round-trip. Added ~316 KB to the bundle (9 weight files);
  removed the `google_fonts` package and its runtime cache.
- **Native splash held until auth resolves** — no blank flash, no Dart splash
  widget rebuild on cold start.
- **Edge-to-edge auth screens** — single Scaffold, no nested SafeArea band.

## 5. Known follow-ups (not yet done)

- Splash artwork is large (`assets/brand/raqimo_splash.png` ~1.7 MB, iOS
  `LaunchImage@3x` ~1.3 MB). Fine for the splash, but compress/resize to trim
  install size when we do an app-size pass.
- Consider `cached_network_image` for any remote images (e.g. business logo,
  once the Business Profile feature lands) to avoid re-decoding.

## 6. Per-branch log

| Date | Branch | Change | Result / notes |
|------|--------|--------|----------------|
| 2026-09-25 | feat/splash-auth | Bundled fonts, removed google_fonts runtime fetch | First-frame text, no network flash; analyze clean, 29 tests green |
