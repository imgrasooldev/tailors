// Renders every main screen with demo data and real fonts, for design
// review and store screenshots. Skipped in normal runs (see dart_test.yaml).
// Run:
//
//   flutter test test/screens --run-skipped --update-goldens
//
// Images land in test/screens/out/ (git-ignored).
@Tags(['screens'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tailorbook/app/app.dart';
import 'package:tailorbook/app/app_modules.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/app/di/injector.dart';
import 'package:tailorbook/core/domain/catalog/garment_library.dart';
import 'package:tailorbook/core/domain/entities/business_profile.dart';
import 'package:tailorbook/core/domain/entities/customer.dart';
import 'package:tailorbook/core/domain/entities/measurement.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/entities/payment.dart';
import 'package:tailorbook/core/domain/entities/worker.dart';
import 'package:tailorbook/core/domain/repositories/business_repository.dart';
import 'package:tailorbook/core/domain/repositories/customer_repository.dart';
import 'package:tailorbook/core/domain/repositories/expense_repository.dart';
import 'package:tailorbook/core/domain/repositories/measurement_repository.dart';
import 'package:tailorbook/core/domain/repositories/order_repository.dart';
import 'package:tailorbook/core/domain/repositories/worker_repository.dart';
import 'package:tailorbook/core/presentation/routes.dart';
import 'package:tailorbook/core/presentation/theme/tailor_theme.dart';
import 'package:tailorbook/features/onboarding/data/onboarding_repository.dart';

Future<void> _loadFonts() async {
  final sdk =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  final dir = '$sdk/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File('$dir/$f').readAsBytesSync();
      loader.addFont(Future.syncValue(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await load('Roboto', [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-light.ttf',
  ]);
  await load('MaterialIcons', ['materialicons-regular.otf']);
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 25; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Map<String, double> _values(String garment, double base) {
  final keys = GarmentLibrary.byKey[garment]!.fieldKeys;
  return {for (final (i, k) in keys.indexed) k: ((base + i * 1.375) % 44) + 6};
}

Future<Map<String, String>> _seed() async {
  final now = DateTime.now().toUtc();
  await di<BusinessRepository>().saveProfile(
    const BusinessProfile(
      name: 'Royal Tailors',
      ownerName: 'Ahmed',
      phone: '0300 1234567',
      address: 'Liberty Market, Lahore',
    ),
  );
  await di<OnboardingRepository>().complete();
  final customers = di<CustomerRepository>();
  final names = [
    ('Muhammad Usman', '0301 2345678', true, Gender.male),
    ('Ayesha Khan', '0321 9876543', false, Gender.female),
    ('Bilal Ahmed', '0333 4455667', false, Gender.male),
    ('Fatima Noor', '0345 1122334', true, Gender.female),
    ('Hamza Ali', '0312 7788990', false, Gender.male),
    ('Zainab Raza', '0300 5566778', false, Gender.female),
  ];
  final ids = <String>[];
  for (final (name, phone, vip, gender) in names) {
    final c = await customers.saveCustomer(
      CustomerDraft(name: name, phone: phone, isVip: vip, gender: gender),
    );
    ids.add(c.valueOrNull!.id);
  }
  final measures = di<MeasurementRepository>();
  await measures.save(
    MeasurementDraft(
      customerId: ids[0],
      garmentKey: 'shalwar_kameez',
      values: _values('shalwar_kameez', 14),
    ),
  );
  await measures.save(
    MeasurementDraft(
      customerId: ids[0],
      garmentKey: 'shalwar_kameez',
      values: _values('shalwar_kameez', 14.5),
      fit: FitPreference.slim,
    ),
  );
  await measures.save(
    MeasurementDraft(
      customerId: ids[1],
      garmentKey: 'ladies_suit',
      values: _values('ladies_suit', 12),
    ),
  );
  final orders = di<OrderRepository>();
  String? first;
  // PKR has no minor unit: amounts are whole rupees.
  final plan = [
    (0, 'shalwar_kameez', 'Shalwar Kameez', 2, 3500, 3, 2000),
    (1, 'ladies_suit', 'Ladies Suit', 1, 4500, 1, 1000),
    (2, 'sherwani', 'Sherwani', 1, 25000, 10, 10000),
    (3, 'lehenga_choli', 'Lehenga Choli', 1, 35000, -1, 15000),
    (4, 'kurta_pajama', 'Kurta Pajama', 3, 2800, 0, 0),
    (5, 'frock_kurti', 'Frock / Kurti', 2, 3000, 5, 3000),
  ];
  for (final (c, key, name, qty, price, dueDays, advance) in plan) {
    final r = await orders.saveOrder(
      OrderDraft(
        customerId: ids[c],
        bookedAt: now.subtract(const Duration(days: 4)),
        dueAt: now.add(Duration(days: dueDays)),
        isExpress: dueDays <= 1,
        advance: advance,
        items: [
          OrderItemDraft(
            garmentKey: key,
            garmentName: name,
            quantity: qty,
            unitPrice: price,
            measurements: _values(key, 13),
          ),
        ],
      ),
    );
    first ??= r.valueOrNull!.id;
  }
  final cards = await orders.watchProduction().first;
  // Two karigars, assigned before stages move so stitched pieces earn.
  final workers = di<WorkerRepository>();
  final rashid = (await workers.saveWorker(
    const WorkerDraft(
      name: 'Rashid Ahmed',
      phone: '0301 2223344',
      skill: 'Shalwar kameez, kurta',
      rates: {
        'shalwar_kameez': 600,
        'kurta_pajama': 500,
        'ladies_suit': 800,
        'frock_kurti': 700,
      },
    ),
  )).valueOrNull!;
  final bilal = (await workers.saveWorker(
    const WorkerDraft(
      name: 'Bilal Khan',
      phone: '0333 5556677',
      skill: 'Sherwani, bridal',
      rates: {'sherwani': 3000, 'lehenga_choli': 4000},
    ),
  )).valueOrNull!;
  for (final card in cards) {
    final key = card.item.garmentKey;
    final worker = bilal.rates.containsKey(key) ? bilal : rashid;
    await workers.assign(card.item.id, worker.id, rate: worker.rateFor(key));
  }
  for (final (worker, kind, amount, daysAgo) in [
    (rashid, WorkerEntryKind.advance, 1000, 1),
    (rashid, WorkerEntryKind.bonus, 200, 0),
    (bilal, WorkerEntryKind.advance, 5000, 2),
  ]) {
    await workers.addEntry(
      WorkerEntryDraft(
        workerId: worker.id,
        kind: kind,
        amount: amount,
        at: now.subtract(Duration(days: daysAgo)),
      ),
    );
  }
  const stages = ProductionStage.board;
  for (final (i, card) in cards.indexed) {
    final stage = stages[(i * 2) % (stages.length - 1)];
    await orders.setItemStage(card.item.id, stage);
  }
  final expenses = di<ExpenseRepository>();
  for (final (cat, amt) in [
    (ExpenseCategory.rent, 40000),
    (ExpenseCategory.electricity, 8500),
  ]) {
    await expenses.saveExpense(
      ExpenseDraft(category: cat, amount: amt, spentAt: now),
    );
  }
  return {'customer': ids[0], 'order': first!, 'worker': rashid.id};
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('screens', (tester) async {
    tester.view.physicalSize = const Size(1080, 2436);
    tester.view.devicePixelRatio = 3; // 360 dp wide, like a TECNO CL6
    addTearDown(tester.view.reset);
    TailorTheme.splashOverride = InkRipple.splashFactory;
    // flutter_test draws elevation as a hard black outline unless real
    // shadows are on; screenshots should look like the device.
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    await tester.runAsync(_loadFonts);

    // SCREENS_DARK=1 renders the dark theme (saved like the user's choice).
    final dark = Platform.environment['SCREENS_DARK'] == '1';
    final preferences = InMemoryPreferencesStore();
    if (dark) preferences.values['appearance.theme_mode'] = 'dark';

    await tester.runAsync(
      () => configureDependencies(
        const AppConfig(
          appName: 'TailorBook',
          environment: AppEnvironment.production,
          dataMode: DataMode.offline,
        ),
        appModules,
        database: AppDatabase(NativeDatabase.memory()),
        preferences: preferences,
        notifier: FakeNotifier(),
        installedVersion: const AppVersion(1, 0, 0),
      ),
    );
    final ids = await tester.runAsync(_seed);

    await tester.pumpWidget(const App());
    await settle(tester);

    Future<void> snap(String name) => expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('out/${dark ? 'dark_' : ''}$name.png'),
    );

    Future<void> shot(String name, String route) async {
      di<GoRouter>().go(route);
      await settle(tester);
      await snap(name);
    }

    await shot('01_home', AppRoutes.home);
    await shot('02_customers', AppRoutes.customers);
    await shot('03_customer', AppRoutes.customer(ids!['customer']!));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -1500));
    await settle(tester);
    await snap('03b_customer_khata');
    await shot('04_orders', AppRoutes.orders);
    await shot('05_order', AppRoutes.order(ids['order']!));
    await shot('06_workshop', AppRoutes.workshop);
    await shot(
      '07_measure',
      AppRoutes.measurementNew(ids['customer']!, garmentKey: 'shalwar_kameez'),
    );
    await shot('08_new_order', AppRoutes.orderNew(customerId: ids['customer']));
    await shot('09_more', AppRoutes.more);
    await shot('10_reports', AppRoutes.reports);
    await shot('11_garments', AppRoutes.garmentLibrary);
    await shot('12_karigars', AppRoutes.workers);
    await shot('13_karigar', AppRoutes.worker(ids['worker']!));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await settle(tester);
    await snap('13b_karigar_work');
    await shot('14_karigar_edit', AppRoutes.workerEdit(ids['worker']!));
    await shot('15_customer_new', AppRoutes.customerNew);
    await shot('16_customer_edit', AppRoutes.customerEdit(ids['customer']!));
    await shot('17_shop_profile', AppRoutes.businessProfile);
    await shot('18_garment_new', AppRoutes.garmentNew);
    await shot('19_new_order_blank', AppRoutes.orderNew());

    // Guide (bundled content; skipped until the content file exists).
    final guideFile = File('assets/guide/guide_en.json');
    if (guideFile.existsSync()) {
      final guide = jsonDecode(guideFile.readAsStringSync()) as Map;
      final lessons = (guide['lessons'] as List?) ?? const [];
      final trends = (guide['trends'] as List?) ?? const [];
      await shot('20_guide', AppRoutes.guide);
      Future<void> tab(String label) async {
        await tester.tap(find.text(label).first);
        await settle(tester);
      }

      await tab('Trends');
      await snap('20b_guide_trends');
      await tab('Designs');
      await snap('20c_guide_designs');
      await tab('Lessons');
      final dictFile = File('assets/guide/dictionary_en.json');
      if (dictFile.existsSync()) {
        final dict = jsonDecode(dictFile.readAsStringSync()) as Map;
        final groups = (dict['groups'] as List?) ?? const [];
        final charts = (dict['charts'] as List?) ?? const [];
        if (groups.isNotEmpty) {
          final g = find.byKey(
            Key('dictionary-group-${(groups.first as Map)['id']}'),
          );
          if (g.evaluate().isNotEmpty) {
            await tester.tap(g);
            await settle(tester);
            await snap('24_dictionary_group');
            await tester.pageBack();
            await settle(tester);
          }
        }
        if (charts.isNotEmpty) {
          final ch = find.byKey(Key('chart-${(charts.first as Map)['id']}'));
          if (ch.evaluate().isNotEmpty) {
            await tester.tap(ch);
            await settle(tester);
            await snap('25_measure_chart');
            await tester.pageBack();
            await settle(tester);
          }
        }
      }
      if (lessons.isNotEmpty) {
        await shot(
          '21_guide_lesson',
          AppRoutes.guideLesson('${(lessons.first as Map)['id']}'),
        );
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -1400),
        );
        await settle(tester);
        await snap('21b_guide_lesson_steps');
      }
      final trend = trends.cast<Map<String, Object?>>().where(
        (t) => t['kind'] != 'classic',
      );
      if (trend.isNotEmpty) {
        await shot(
          '22_guide_trend',
          AppRoutes.guideTrend('${trend.first['id']}'),
        );
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -1400),
        );
        await settle(tester);
        await snap('22b_guide_trend_stitch');
      }
      final classic = trends.cast<Map<String, Object?>>().where(
        (t) => t['kind'] == 'classic',
      );
      if (classic.isNotEmpty) {
        await shot(
          '23_guide_design',
          AppRoutes.guideTrend('${classic.first['id']}'),
        );
      }
    }

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => di<AppDatabase>().close());
  });
}
