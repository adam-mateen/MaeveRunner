# AGENTS.md — MaeveRunner

Guidelines for AI coding agents working in this repository.

## Project Overview
- **App:** MaeveRunner — a free, offline-first Flutter mini-game app for 6–8 year olds.
- **Targets:** Primary Android (phones & tablets, Google Play Store), with `ios/`, `web/`, and `windows/` scaffolded.
- **SDK:** Flutter (`stable`, Dart 3.14+).

## Architecture & Conventions
- **Feature-first layout** under `lib/`:
  - `lib/app/theme.dart` — Shared Material 3 kid-friendly theme (`MaeveTheme`).
  - `lib/shared/widgets/` — Reusable UI (`GameScaffold`, `showCelebrationDialog`).
  - `lib/features/<game>/` — Each game splits pure Dart logic (`*_logic.dart`) from Flutter UI (`*_screen.dart`) so game rules and bots/generators are unit-testable without UI.
- **Imports:** Use `package:material_ui/material_ui.dart` (not deprecated `package:flutter/material.dart`).
- **Responsive UI:** Every screen must lay out cleanly on both phone and tablet viewports without `RenderFlex` overflows.

## Google Play Families Policy Rules (Ages 6–8)
- Keep the app **100% offline-first**: do **not** add `INTERNET`, `AD_ID`, ad SDKs, analytics, or un-gated external web links.
- Audit any new `pubspec.yaml` package for transitive Android permissions in `android/app/src/main/AndroidManifest.xml`.

## Verification Checklist
Before committing or pushing to `main`:
1. `flutter analyze` — must report **0 issues**.
2. `flutter test` — all unit and widget tests (`test/game_logic_test.dart`, `test/widget_test.dart`) must pass.
3. For Android/manifest/Gradle changes, verify `flutter build apk --debug` (or `--release`).
4. GitHub Actions ([.github/workflows/ci.yml](.github/workflows/ci.yml)) runs `flutter analyze`, `flutter test`, and `flutter build apk --release` on every push/PR to `main`.
