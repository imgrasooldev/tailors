import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tailorbook/core/domain/entities/business_profile.dart';
import 'package:tailorbook/core/domain/entities/garment_settings.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/entities/worker.dart';
import 'package:tailorbook/core/domain/repositories/business_repository.dart';
import 'package:tailorbook/core/domain/repositories/garment_repository.dart';
import 'package:tailorbook/core/presentation/shop/shop_cubit.dart';
import 'package:tailorbook/core/presentation/theme/tailor_theme.dart';
import 'package:tailorbook/features/workshop/presentation/widgets/assign_worker_sheet.dart';
import 'package:tailorbook/l10n/l10n.dart';

class _MockBusiness extends Mock implements BusinessRepository;

class _MockGarments extends Mock implements GarmentRepository;

ShopCubit _shop() {
  final business = _MockBusiness();
  final garments = _MockGarments();
  when(business.watchProfile).thenAnswer(
    (_) => Stream.value(const BusinessProfile(name: 'Royal Tailors')),
  );
  when(garments.watchCatalog)
      .thenAnswer((_) => Stream.value(const GarmentCatalog()));
  return ShopCubit(business, garments);
}

ProductionCard _card({String? workerId, int workerRate = 0}) => ProductionCard(
  item: OrderItem(
    id: 'item-1',
    garmentKey: 'shalwar_kameez',
    garmentName: 'Shalwar Kameez',
    quantity: 2,
    unitPrice: 3500,
    workerId: workerId,
    workerRate: workerRate,
  ),
  orderId: 'order-1',
  orderNumber: 'TB-0007',
  customerName: 'Ali Raza',
  dueAt: DateTime.utc(2026, 12, 24),
);

const _rashid = Worker(
  id: 'w-1',
  name: 'Rashid Ahmed',
  skill: 'Shalwar kameez',
  rates: {'shalwar_kameez': 600},
);
const _bilal = Worker(id: 'w-2', name: 'Bilal Khan');

void main() {
  late Future<WorkerChoice?> result;

  Future<void> open(
    WidgetTester tester,
    ProductionCard card, {
    List<Worker> workers = const [_rashid, _bilal],
    VoidCallback? onAdd,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // The sheet opens on the root navigator, so the shop sits above it, as
    // in the app (where it is provided above the router).
    await tester.pumpWidget(
      MaterialApp(
        theme: TailorTheme.light.copyWith(
          splashFactory: InkRipple.splashFactory,
        ),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) =>
            BlocProvider(create: (_) => _shop(), child: child),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => result = showAssignWorkerSheet(
                  context,
                  card: card,
                  workers: workers,
                  onAddWorker: onAdd ?? () {},
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('picking a karigar prefills their rate, editable', (
    tester,
  ) async {
    await open(tester, _card());
    expect(find.text('Who will stitch this?'), findsOneWidget);
    expect(find.text('Unassign'), findsNothing);

    await tester.tap(find.text('Rashid Ahmed'));
    await tester.pumpAndSettle();
    final rate = find.byKey(const ValueKey('assign-rate'));
    expect(tester.widget<TextField>(rate).controller!.text, '600');
    expect(find.text('2 × Rs 600 = Rs 1,200'), findsOneWidget);

    await tester.enterText(rate, '650');
    await tester.pumpAndSettle();
    expect(find.text('2 × Rs 650 = Rs 1,300'), findsOneWidget);

    await tester.tap(find.text('Assign'));
    await tester.pumpAndSettle();
    expect(await result, (workerId: 'w-1', rate: 650));
  });

  testWidgets('a karigar with no rate starts at zero', (tester) async {
    await open(tester, _card());
    await tester.tap(find.text('Bilal Khan'));
    await tester.pumpAndSettle();
    final rate = find.byKey(const ValueKey('assign-rate'));
    expect(tester.widget<TextField>(rate).controller!.text, isEmpty);
  });

  testWidgets('an assigned piece keeps its agreed rate and can be unassigned', (
    tester,
  ) async {
    await open(tester, _card(workerId: 'w-1', workerRate: 700));
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await tester.tap(find.text('Rashid Ahmed'));
    await tester.pumpAndSettle();
    final rate = find.byKey(const ValueKey('assign-rate'));
    expect(tester.widget<TextField>(rate).controller!.text, '700');

    await tester.tap(find.text('Unassign'));
    await tester.pumpAndSettle();
    expect(await result, (workerId: null, rate: 0));
  });

  testWidgets('no karigars: hint and the add shortcut', (tester) async {
    var added = false;
    await open(tester, _card(), workers: const [], onAdd: () => added = true);
    expect(find.textContaining('No karigars yet'), findsOneWidget);
    await tester.tap(find.text('Add karigar'));
    await tester.pumpAndSettle();
    expect(added, isTrue);
    expect(await result, isNull);
  });
}
