# MaeveRunner

A free, offline-first kids' mini-game app (ages 6–8) built with **Flutter** for Android phones and tablets, with iOS, Web, and Windows targets ready out of the box.

## Games Included
1. **Tic-Tac-Toe** — Play against an Easy Bot, Smart Bot, or 2-Player pass-and-play.
2. **Memory Match** — Flip & match pairs across `3x4` (6 pairs), `4x4` (8 pairs), `4x6` (12 pairs), and `5x6` (15 pairs) grids.
3. **Maze Runner** — Solvable mazes in Small (`7x7`), Medium (`11x11`), and Large (`15x15`) sizes with direct finger-drag tracking, 5 selectable runner characters, keyboard arrow support, and an optional Hint path.
4. **Spell Fun** — Picture-to-word multiple choice with **110** illustrations (`3-Letter Words` and `All Words` modes, 20 questions per round).

## Development & Verification
```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome     # Quick preview in browser
flutter build apk --release
flutter build appbundle --release
```

## Privacy Policy & Google Play Notes
- **Privacy Policy:** https://adam-mateen.github.io/privacy.html
- 100% offline-first with no ads, no analytics, and no `INTERNET` or `AD_ID` permissions.

## Attributions
- Spell Fun illustrations are from [OpenMoji](https://openmoji.org/) (CC BY-SA 4.0).
- Background music tracks (CC0 1.0 Public Domain):
  - *Town Theme RPG* by `cynicmusic` ([OpenGameArt](https://opengameart.org/content/town-theme-rpg))
  - *It Takes A Hero* by `Zane Little` ([OpenGameArt](https://opengameart.org/content/it-takes-a-hero))
  - *4 Chiptunes (Adventure)* #3 & #4 by `Juhani Junkala` ([OpenGameArt](https://opengameart.org/content/4-chiptunes-adventure))
- 8-bit sound effects (`tap`, `flip`, `match`, `step`, `wrong`, `win`) are original synthesized `.wav` assets.
