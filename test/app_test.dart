import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:merge2048/main.dart';
import 'package:merge2048/services/score_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app shows saved best score, handles swipes and restarts', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'best_score': 1234});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(Merge2048App(storage: ScoreStorage(prefs)));
    await tester.pumpAndSettle();

    expect(find.text('Merge2048'), findsOneWidget);
    expect(find.text('1234'), findsOneWidget);

    // Swiping in all directions must not throw (haptics fail silently here).
    for (final offset in const [
      Offset(-200, 0),
      Offset(200, 0),
      Offset(0, -200),
      Offset(0, 200),
    ]) {
      await tester.drag(find.byType(Scaffold), offset);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('New game'));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget); // score reset
  });
}
