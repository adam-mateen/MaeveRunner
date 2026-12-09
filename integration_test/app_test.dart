import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:maeve_runner/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('End-to-end smoke flow across all 4 games', (
    WidgetTester tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    // 1. Tic-Tac-Toe
    await tester.tap(find.byKey(const Key('game_card_tic_tac_toe')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ttt_cell_0')));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.tap(find.byKey(const Key('back_home_button')));
    await tester.pumpAndSettle();

    // 2. Memory Match
    await tester.tap(find.byKey(const Key('game_card_memory_match')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('memory_card_0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('back_home_button')));
    await tester.pumpAndSettle();

    // 3. Maze Runner
    await tester.tap(find.byKey(const Key('game_card_maze')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('maze_hint_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('back_home_button')));
    await tester.pumpAndSettle();

    // 4. Spelling Test
    await tester.tap(find.byKey(const Key('game_card_spelling')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('spelling_feedback_text')), findsOneWidget);
    await tester.tap(find.byKey(const Key('back_home_button')));
    await tester.pumpAndSettle();
  });
}
