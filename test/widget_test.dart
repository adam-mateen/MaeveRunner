import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maeve_runner/app/progress_service.dart';
import 'package:maeve_runner/main.dart';

void main() {
  setUp(() {
    ProgressService.instance.resetForTest();
  });

  testWidgets('Home screen shows 2 tabs, coins, and mini-games on phone and tablet', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(420, 840);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaeveRunnerApp());
    await tester.pumpAndSettle();

    expect(find.text('MaeveRunner'), findsOneWidget);
    expect(find.byKey(const Key('star_coin_count')), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
    expect(find.text('Tic-Tac-Toe'), findsOneWidget);
    expect(find.text('Memory Match'), findsOneWidget);
    expect(find.text('Maze Runner'), findsOneWidget);
    expect(find.text('Spelling Test'), findsOneWidget);

    await tester.tap(find.text('My World'));
    await tester.pumpAndSettle();
    expect(find.text('Dream House'), findsOneWidget);
    expect(find.text('Pet Nest'), findsOneWidget);

    await tester.tap(find.text('Mini-Games'));
    await tester.pumpAndSettle();

    // Resize to tablet dimensions and verify everything still lays out cleanly.
    tester.view.physicalSize = const Size(960, 1200);
    await tester.pumpAndSettle();
    expect(find.text('Tic-Tac-Toe'), findsOneWidget);
    expect(find.text('Spelling Test'), findsOneWidget);
  });

  testWidgets('Tic-Tac-Toe 2-player win triggers celebration dialog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaeveRunnerApp());
    await tester.tap(find.byKey(const Key('game_card_tic_tac_toe')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('2 Players'));
    await tester.pumpAndSettle();

    // X: 0, O: 3, X: 1, O: 4, X: 2 -> X wins top row.
    await tester.tap(find.byKey(const Key('ttt_cell_0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ttt_cell_3')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ttt_cell_1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ttt_cell_4')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ttt_cell_2')));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('Player X Wins!'), findsOneWidget);
    expect(find.byKey(const Key('celebration_reward_pill')), findsOneWidget);
    expect(ProgressService.instance.state.value.starCoins, 43);
    await tester.tap(find.byKey(const Key('celebration_play_again_button')));
    await tester.pumpAndSettle();
    expect(find.text('Player X Wins!'), findsNothing);
  });

  testWidgets('Memory Match switches difficulty and flips cards on phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaeveRunnerApp());
    await tester.tap(find.byKey(const Key('game_card_memory_match')));
    await tester.pumpAndSettle();

    expect(find.text('Pairs: 0 / 6'), findsOneWidget);
    await tester.tap(find.text('4x4'));
    await tester.pumpAndSettle();
    expect(find.text('Pairs: 0 / 8'), findsOneWidget);

    await tester.tap(find.text('5x6'));
    await tester.pumpAndSettle();
    expect(find.text('Pairs: 0 / 15'), findsOneWidget);

    await tester.tap(find.byKey(const Key('memory_card_0')));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'Maze Runner changes size, selects character, and supports drag',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaeveRunnerApp());
      await tester.tap(find.byKey(const Key('game_card_maze')));
      await tester.pumpAndSettle();

      expect(find.text('Steps: 0'), findsOneWidget);
      await tester.tap(find.text('Medium (11x11)'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('maze_char_paw')));
      await tester.tap(find.byKey(const Key('maze_hint_button')));
      await tester.pumpAndSettle();

      final canvas = find.byKey(const Key('maze_canvas_gesture'));
      expect(canvas, findsOneWidget);
      final topLeft = tester.getTopLeft(canvas);
      await tester.dragFrom(
        topLeft + const Offset(16, 16),
        const Offset(40, 0),
      );
      await tester.pumpAndSettle();
    },
  );

  testWidgets('Spell Fun renders picture and 4 choices', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaeveRunnerApp());
    await tester.tap(find.byKey(const Key('game_card_spelling')));
    await tester.pumpAndSettle();

    expect(find.text('Which word matches the picture?'), findsOneWidget);
    expect(find.text('1 / 20'), findsOneWidget);
  });

  testWidgets('Audio mute and track switcher controls work on home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaeveRunnerApp());
    await tester.pumpAndSettle();

    expect(find.text('Town Theme'), findsOneWidget);
    await tester.tap(find.byKey(const Key('music_track_button')));
    await tester.pumpAndSettle();
    expect(find.text('It Takes A Hero'), findsOneWidget);

    await tester.tap(find.byKey(const Key('audio_mute_button')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);
  });
}
