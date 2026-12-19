import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/core/data/repositories/local_business_repository.dart';
import 'package:tailorbook/core/data/repositories/local_customer_repository.dart';
import 'package:tailorbook/core/data/repositories/local_garment_repository.dart';
import 'package:tailorbook/core/data/repositories/local_order_repository.dart';
import 'package:tailorbook/core/domain/entities/customer.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/repositories/backup_history.dart';
import 'package:tailorbook/core/presentation/routes.dart';
import 'package:tailorbook/core/presentation/shop/shop_cubit.dart';
import 'package:tailorbook/core/presentation/theme/tailor_theme.dart';
import 'package:tailorbook/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:tailorbook/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:tailorbook/l10n/l10n.dart';

class _FakeBackups implements BackupHistory {
  final _last = StreamController<DateTime?>.broadcast();
  DateTime? value;

  @override
  Stream<DateTime?> watchLastBackup() async* {
    yield value;
    yield* _last.stream;
  }

  @override
  Future<void> recordBackup(DateTime atUtc) async {
    value = atUtc;
    _last.add(atUtc);
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 15, 9);

  group('backup reminder rule', () {
    DashboardState state({
      bool enabled = true,
      int customers = 3,
      DateTime? last,
      bool dismissed = false,
    }) => DashboardState(
      status: DashboardStatus.ready,
      now: now,
      customerCount: customers,
      backupsEnabled: enabled,
      lastBackup: last,
      backupReminderDismissed: dismissed,
    );

    test('shows when there is data and no backup ever', () {
      expect(state().showBackupReminder, isTrue);
      expect(state().daysSinceBackup, isNull);
    });

    test('shows when the last backup is older than a week', () {
      final s = state(last: now.subtract(const Duration(days: 9)));
      expect(s.showBackupReminder, isTrue);
      expect(s.daysSinceBackup, 9);
    });

    test('hidden for a fresh backup, an empty shop, when dismissed or off', () {
      expect(
        state(last: now.subtract(const Duration(days: 2))).showBackupReminder,
        isFalse,
      );
      expect(state(customers: 0).showBackupReminder, isFalse);
      expect(state(dismissed: true).showBackupReminder, isFalse);
      expect(state(enabled: false).showBackupReminder, isFalse);
    });
  });

  group('home page', () {
    late AppDatabase db;
    late LocalCustomerRepository customers;
    late LocalOrderRepository orders;
    late ShopCubit shop;
    late _FakeBackups backups;

    setUp(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = AppDatabase(NativeDatabase.memory());
      final ids = SequentialIdGenerator();
      final clock = FixedClock(now);
      customers = LocalCustomerRepository(db: db, ids: ids, clock: clock);
      orders = LocalOrderRepository(db: db, ids: ids, clock: clock);
      shop = ShopCubit(
        LocalBusinessRepository(db, clock),
        LocalGarmentRepository(db: db, ids: ids, clock: clock),
      );
      backups = _FakeBackups();
    });

    /// Unmounts first so drift's stream timers finish, then closes.
    Future<void> finish(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(() async {
        await shop.close();
        await db.close();
      });
    }

    Future<String> seedLateOrder(WidgetTester tester) async {
      late String customerId;
      await tester.runAsync(() async {
        final c = (await customers.saveCustomer(
          const CustomerDraft(name: 'Ali Raza', phone: '03001234567'),
        )).valueOrNull!;
        customerId = c.id;
        await orders.saveOrder(
          OrderDraft(
            customerId: c.id,
            bookedAt: now.subtract(const Duration(days: 9)),
            dueAt: now.subtract(const Duration(days: 2)),
            items: const [
              OrderItemDraft(
                garmentKey: 'shalwar_kameez',
                garmentName: 'Shalwar Kameez',
                unitPrice: 3000,
              ),
            ],
          ),
        );
      });
      return customerId;
    }

    Future<List<String>> pumpHome(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      final visited = <String>[];
      final router = GoRouter(
        initialLocation: AppRoutes.home,
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (_, _) => BlocProvider(
              create: (_) => DashboardCubit(
                orders: orders,
                customers: customers,
                clock: FixedClock(now),
                backups: backups,
              )..start(),
              child: const DashboardPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (_, state) {
              visited.add(state.uri.toString());
              return const Scaffold(body: Text('orders'));
            },
          ),
        ],
      );
      await tester.pumpWidget(
        BlocProvider.value(
          value: shop,
          child: MaterialApp.router(
            theme: TailorTheme.light.copyWith(
              splashFactory: InkRipple.splashFactory,
            ),
            locale: const Locale('en'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 50));
      }
      return visited;
    }

    testWidgets('a status tile opens the orders list on its chip', (
      tester,
    ) async {
      await seedLateOrder(tester);
      final visited = await pumpHome(tester);

      final late = find.byKey(const Key('status-overdue'));
      expect(
        find.descendant(of: late, matching: find.text('1')),
        findsOneWidget,
      );
      await tester.tap(late);
      await tester.pumpAndSettle();
      expect(visited, [AppRoutes.ordersFiltered('overdue')]);
      await finish(tester);
    });

    testWidgets('backup reminder shows until closed', (tester) async {
      await seedLateOrder(tester);
      await pumpHome(tester);

      expect(find.byKey(const Key('backup-reminder')), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('backup-reminder')),
          matching: find.byIcon(Icons.close),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('backup-reminder')), findsNothing);
      await finish(tester);
    });

    testWidgets('a recent backup hides the reminder', (tester) async {
      backups.value = now.subtract(const Duration(days: 1));
      await seedLateOrder(tester);
      await pumpHome(tester);

      expect(find.byKey(const Key('backup-reminder')), findsNothing);
      await finish(tester);
    });
  });
}
