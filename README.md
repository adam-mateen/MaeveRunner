# MaeveRunner

A free, offline-first kids' mini-game app (ages 6–8) built with **Flutter** for Android phones and tablets, with iOS, Web, and Windows targets ready out of the box.

## Games Included
1. **Tic-Tac-Toe** — Play against an Easy Bot, Smart Bot, or 2-Player pass-and-play.
2. **Memory Match** — Flip & match pairs across Easy (`3x4`), Medium (`4x4`), and Hard (`4x5`) grids.
3. **Maze Runner** — Solvable mazes in Small (`7x7`), Medium (`11x11`), and Large (`15x15`) sizes with direct finger-drag tracking, 5 selectable runner characters, keyboard arrow support, and an optional Hint path.
4. **Spelling Test** — Picture-to-word multiple choice with **110** illustrations (`3-Letter Words` and `All Words` modes, 20 questions per round).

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

## Attributions
- Spelling Test illustrations are from [OpenMoji](https://openmoji.org/) (CC BY-SA 4.0).
