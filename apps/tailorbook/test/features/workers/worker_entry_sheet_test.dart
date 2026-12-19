import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tailorbook/core/domain/entities/business_profile.dart';
import 'package:tailorbook/core/domain/entities/garment_settings.dart';
import 'package:tailorbook/core/domain/entities/worker.dart';
import 'package:tailorbook/core/domain/repositories/business_repository.dart';
import 'package:tailorbook/core/domain/repositories/garment_repository.dart';
import 'package:tailorbook/core/presentation/shop/shop_cubit.dart';
import 'package:tailorbook/features/workers/presentation/detail/worker_entry_sheet.dart';

import '../../helpers/pump_app.dart';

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

void main() {
  final now = DateTime.utc(2026, 12, 19, 9);

  Future<List<WorkerEntryDraft>> open(
    WidgetTester tester, {
    required int balance,
    Locale locale = const Locale('en'),
  }) async {
    // A 360 dp phone, like the smallest common Android screens.
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final saved = <WorkerEntryDraft>[];
    await tester.pumpApp(
      BlocProvider(
        create: (_) => _shop(),
        child: Scaffold(
          body: WorkerEntrySheet(
            workerId: 'w-1',
            balance: balance,
            now: now,
            onSave: (draft) async {
              saved.add(draft);
              return null;
            },
          ),
        ),
      ),
      locale: locale,
    );
    await tester.pumpAndSettle();
    return saved;
  }

  TextField amount(WidgetTester tester) =>
      tester.widget(find.byKey(const ValueKey('entry-amount')));

  testWidgets('money owed: payout prefilled with the balance', (tester) async {
    final saved = await open(tester, balance: 4200);
    expect(amount(tester).controller!.text, '4200');
    expect(find.text('Balance now: Rs 4,200'), findsOneWidget);

    // Switching kind takes the untouched prefill away…
    await tester.tap(find.text('Advance'));
    await tester.pumpAndSettle();
    expect(amount(tester).controller!.text, isEmpty);

    // …and saving empty is refused.
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter an amount'), findsOneWidget);
    expect(saved, isEmpty);

    await tester.enterText(find.byKey(const ValueKey('entry-amount')), '500');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(saved.single.kind, WorkerEntryKind.advance);
    expect(saved.single.amount, 500);
    expect(saved.single.at, now);
  });

  testWidgets('nothing owed starts on advance with no amount', (tester) async {
    await open(tester, balance: -500);
    expect(amount(tester).controller!.text, isEmpty);
    final segmented = tester.widget<SegmentedButton<WorkerEntryKind>>(
      find.byType(SegmentedButton<WorkerEntryKind>),
    );
    expect(segmented.selected, {WorkerEntryKind.advance});
  });

  testWidgets('a typed amount survives a kind change', (tester) async {
    await open(tester, balance: 4200);
    await tester.enterText(find.byKey(const ValueKey('entry-amount')), '1000');
    await tester.tap(find.text('Bonus'));
    await tester.pumpAndSettle();
    expect(amount(tester).controller!.text, '1000');
  });

  testWidgets('fits a 360 dp screen in Urdu', (tester) async {
    await open(tester, balance: 4200, locale: const Locale('ur'));
    expect(tester.takeException(), isNull);
  });
}
