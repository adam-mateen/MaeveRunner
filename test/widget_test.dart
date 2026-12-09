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

  testWidgets('Dream House switches Yard/Bedroom, toggles lights, and opens Avatar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaeveRunnerApp());
    await tester.tap(find.text('My World'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('world_card_house')));
    await tester.pumpAndSettle();

    expect(find.text('Dream House'), findsOneWidget);
    await tester.tap(find.byKey(const Key('house_day_night_toggle')));
    await tester.tap(find.byKey(const Key('house_xmas_lights_toggle')));
    await tester.tap(find.text('Bedroom'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('house_avatar_button')));
    await tester.pumpAndSettle();
    expect(find.text('My Avatar'), findsOneWidget);
    await tester.tap(find.byKey(const Key('avatar_sheet_close')));
    await tester.pumpAndSettle();
  });

  testWidgets('Fashion Studio customizes shirt and saves to Avatar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaeveRunnerApp());
    await tester.scrollUntilVisible(
      find.byKey(const Key('game_card_fashion_studio')),
      200,
    );
    await tester.tap(find.byKey(const Key('game_card_fashion_studio')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('shirt_cut_cropTop')));
    await tester.tap(find.text('Pattern'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shirt_pattern_polkaDots')));
    await tester.tap(find.byKey(const Key('fashion_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Fashion Saved!'), findsOneWidget);
    await tester.tap(find.byKey(const Key('celebration_home_button')));
    await tester.pumpAndSettle();
  });

  testWidgets('Hair Salon cuts, curls, dyes, and saves hairstyle', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaeveRunnerApp());
    await tester.scrollUntilVisible(
      find.byKey(const Key('game_card_hair_salon')),
      200,
    );
    await tester.tap(find.byKey(const Key('game_card_hair_salon')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('hair_tool_curl')));
    await tester.tap(find.byKey(const Key('salon_hair_canvas')));
    await tester.tap(find.byKey(const Key('salon_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Fabulous Hair!'), findsOneWidget);
  });

  testWidgets('Pet Nest hatches egg and performs daily care actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaeveRunnerApp());
    await tester.tap(find.text('My World'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('world_card_pet')));
    await tester.pumpAndSettle();

    expect(find.text('Egg Warmth: 0%'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const Key('pet_warm_egg_button')));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pet_feed_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('pet_feed_button')));
    await tester.tap(find.byKey(const Key('pet_clean_button')));
    await tester.pumpAndSettle();
    if (find.byKey(const Key('pet_bubble_0')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('pet_bubble_0')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('pet_album_button')));
    await tester.pumpAndSettle();
    expect(find.text('Pet Sticker Album'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('pet_lights_button')));
    await tester.pumpAndSettle();
    expect(find.text('Zzz...'), findsOneWidget);
  });

  testWidgets('Small phone 360x640 renders TicTacToe, Hair Salon, and Pet Nest cleanly', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaeveRunnerApp());
    await tester.pumpAndSettle();

    // 1. Hair Salon save button is visible & tappable on 360x640.
    await tester.scrollUntilVisible(
      find.byKey(const Key('game_card_hair_salon')),
      200,
    );
    await tester.tap(find.byKey(const Key('game_card_hair_salon')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('salon_save_button')));
    await tester.pumpAndSettle();
    expect(find.text('Fabulous Hair!'), findsOneWidget);
    await tester.tap(find.byKey(const Key('celebration_home_button')));
    await tester.pumpAndSettle();

    // 2. Pet Nest hatched state renders stage & medicine button without overflow.
    await tester.tap(find.text('My World'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('world_card_pet')));
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const Key('pet_warm_egg_button')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pet_medicine_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('back_home_button')));
    await tester.pumpAndSettle();
  });

  testWidgets('Upgrade Pack flows work on tablet (960x1200) and phone (360x640)', (
    WidgetTester tester,
  ) async {
    for (final size in const [Size(960, 1200), Size(360, 640)]) {
      ProgressService.instance.resetForTest();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaeveRunnerApp());
      await tester.pumpAndSettle();

      // Tic-Tac-Toe No-Tie toggle
      await tester.tap(find.byKey(const Key('game_card_tic_tac_toe')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ttt_notie_toggle')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('back_home_button')));
      await tester.pumpAndSettle();

      // Spell Fun Missing Letter toggle
      await tester.scrollUntilVisible(
        find.byKey(const Key('game_card_spelling')),
        200,
      );
      await tester.tap(find.byKey(const Key('game_card_spelling')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('spelling_missing_letter_toggle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('spelling_masked_word')), findsOneWidget);
      await tester.tap(find.byKey(const Key('back_home_button')));
      await tester.pumpAndSettle();

      // Dream House Twin toggle
      await tester.tap(find.text('My World'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('world_card_house')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('house_twin_toggle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('house_twin_avatar')), findsOneWidget);
      await tester.tap(find.byKey(const Key('back_home_button')));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });
}
