import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tailorbook/main.dart' as app;

/// Runs the real app — real plugins, real SQLite file — on a device or
/// emulator:
///
/// ```sh
/// flutter test integration_test --dart-define-from-file=env/dev.json
/// ```
///
/// Use a fresh install (or emulator) so the welcome screens show.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('first launch → shop setup → home', (tester) async {
    await app.main();
    await settle(tester);

    if (find.text('Skip').evaluate().isNotEmpty) {
      await tester.tap(find.text('Skip'));
      await settle(tester);
      await tester.enterText(find.byKey(const Key('setup-name')), 'Test Shop');
      await tester.tap(find.byKey(const Key('setup-submit')));
      await settle(tester);
    }

    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
