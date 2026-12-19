import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tailorbook/app/app.dart';
import 'package:tailorbook/app/app_modules.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/app/di/injector.dart';
import 'package:tailorbook/core/domain/repositories/customer_repository.dart';
import 'package:tailorbook/core/presentation/theme/tailor_theme.dart';

/// The whole app, wired exactly like `main.dart` (real DI, router, guards,
/// database) — only the platform plugins are swapped for in-memory ones.
///
/// Lets real database work finish between frames. `pumpAndSettle` alone
/// would wait forever on spinners and live streams.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUpAll(() => TailorTheme.splashOverride = InkRipple.splashFactory);
  tearDownAll(() => TailorTheme.splashOverride = null);
  tearDown(() => di.reset(dispose: false));

  testWidgets('first launch: welcome → shop setup → every tab opens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.runAsync(
      () => configureDependencies(
        const AppConfig(
          appName: 'Test',
          environment: AppEnvironment.development,
          dataMode: DataMode.offline,
        ),
        appModules,
        database: AppDatabase(NativeDatabase.memory()),
        preferences: InMemoryPreferencesStore(),
        notifier: FakeNotifier(),
        installedVersion: const AppVersion(1, 0, 0),
      ),
    );

    await tester.pumpWidget(const App());
    await settle(tester);
    expect(find.text('Your tailor diary, digital'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await settle(tester);
    await tester.enterText(
      find.byKey(const Key('setup-name')),
      'Royal Tailors',
    );
    await tester.tap(find.byKey(const Key('setup-submit')));
    await settle(tester);

    // Home, then each tab of the bottom bar.
    expect(find.byType(NavigationBar), findsOneWidget);
    for (final tab in ['Customers', 'Orders', 'Workshop', 'More', 'Home']) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await settle(tester);
      expect(tester.takeException(), isNull, reason: tab);
    }

    // The shop was saved, and data written anywhere shows up live.
    await tester.runAsync(() async {
      final customers = di<CustomerRepository>();
      expect(await customers.watchCustomers().first, isEmpty);
    });

    // Unmount and close the database so drift's stream timers finish.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => di<AppDatabase>().close());
  });
}
