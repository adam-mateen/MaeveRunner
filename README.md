# MaeveRunner

A free, offline-first kids' mini-game app (ages 6–8) built with **Flutter** for Android phones and tablets, with iOS and Web support ready out of the box.

## Games Included
1. **Tic-Tac-Toe** — Play against an Easy Bot, Smart Bot, or 2-Player pass-and-play.
2. **Memory Match** — Flip & match pairs across Easy (`3x4`), Medium (`4x4`), and Hard (`4x5`) grids.
3. **Maze Runner** — Solvable mazes in Small (`7x7`), Medium (`11x11`), and Large (`15x15`) sizes with swipe, D-pad, keyboard controls, and an optional Hint path.
4. **Spelling Test** — Picture-to-word multiple choice with custom illustrations (`CAT`, `DOG`, `SUN`, `CAR`, `HAT`, `FISH`, `FROG`, `CAKE`) and 3-letter / All-word modes.

## Development & Verification
```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome     # Quick preview in browser
flutter build apk --release
flutter build appbundle --release
```

## Google Play Families Notes
- 100% offline-first with no ads, no analytics, and no `INTERNET` or `AD_ID` permissions.
