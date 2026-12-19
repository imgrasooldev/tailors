import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/app/router/app_router.dart';
import 'package:tailorbook/core/data/repositories/local_business_repository.dart';
import 'package:tailorbook/core/domain/repositories/business_repository.dart';
import 'package:tailorbook/features/onboarding/onboarding_module.dart';
import 'package:tailorbook/l10n/l10n.dart';

/// A two-tab app (the navigation bar needs two), to see where the guard
/// sends people.
class _TabModule extends FeatureModule {
  const new(this.path);

  final String path;

  @override
  String get name => path;

  @override
  void register(GetIt di, AppConfig config) {}

  @override
  ShellDestination get destination => ShellDestination(
    path: path,
    icon: Icons.circle_outlined,
    selectedIcon: Icons.circle,
    label: (_) => path,
  );

  @override
  List<RouteBase> shellRoutes(GetIt di) => [
    GoRoute(path: path, builder: (_, _) => Text('$path page')),
  ];
}

void main() {
  late GetIt di;
  late InMemoryPreferencesStore prefs;
  late AppDatabase db;
  late LocalBusinessRepository business;
  const modules = <FeatureModule>[
    OnboardingModule(),
    _TabModule('/home'),
    _TabModule('/other'),
  ];
  const config = AppConfig(
    appName: 'Test',
    environment: AppEnvironment.development,
    dataMode: DataMode.offline,
  );

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
    business = LocalBusinessRepository(db, FixedClock(DateTime.utc(2026, 12)));
    di = GetIt.asNewInstance();
    prefs = InMemoryPreferencesStore();
    di
      ..registerSingleton<PreferencesStore>(prefs)
      ..registerSingleton<Analytics>(const NoopAnalytics())
      ..registerSingleton<BusinessRepository>(business);
    for (final module in modules) {
      module.register(di, config);
    }
  });

  tearDown(() => db.close());

  Future<void> pumpRouter(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    for (final module in modules) {
      await module.initialize(di);
    }
    await tester.pumpWidget(
      MaterialApp.router(
        // The sparkle shader is not available to the test renderer.
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: buildRouter(di, modules),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('first launch: welcome, then shop setup, then home', (
    tester,
  ) async {
    await pumpRouter(tester);
    expect(find.text('Your tailor diary, digital'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Tell us about your shop'), findsOneWidget);

    // Not done until the shop has a name.
    await tester.tap(find.byKey(const Key('setup-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Please enter the shop name'), findsOneWidget);
    expect(await prefs.getBool('onboarding.completed'), isNot(isTrue));

    await tester.enterText(
      find.byKey(const Key('setup-name')),
      'Royal Tailors',
    );
    await tester.tap(find.byKey(const Key('setup-submit')));
    await tester.pumpAndSettle();

    expect(find.text('/home page'), findsOneWidget);
    expect(await prefs.getBool('onboarding.completed'), isTrue);
    final profile = (await business.getProfile()).valueOrNull!;
    expect(profile.name, 'Royal Tailors');
    expect(profile.currencyCode, 'PKR');
  });

  testWidgets('Next walks through the welcome pages', (tester) async {
    await pumpRouter(tester);
    for (final label in ['Next', 'Next', 'Get started']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.text('Tell us about your shop'), findsOneWidget);
  });

  testWidgets('returning users go straight home', (tester) async {
    await prefs.setBool('onboarding.completed', value: true);
    await pumpRouter(tester);

    expect(find.text('/home page'), findsOneWidget);
  });
}
