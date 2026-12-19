import 'package:bloc_test/bloc_test.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/core/data/repositories/local_business_repository.dart';
import 'package:tailorbook/core/domain/entities/business_profile.dart';
import 'package:tailorbook/features/onboarding/presentation/shop_setup_cubit.dart';

void main() {
  late AppDatabase db;
  late LocalBusinessRepository business;
  late int completed;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
    business = LocalBusinessRepository(db, FixedClock(DateTime.utc(2026, 12)));
    completed = 0;
  });

  tearDown(() => db.close());

  ShopSetupCubit build() =>
      ShopSetupCubit(business, onCompleted: () async => completed++);

  blocTest<ShopSetupCubit, ShopSetupState>(
    'empty name is rejected and nothing is saved',
    build: build,
    act: (c) async {
      await c.start();
      await c.submit();
    },
    skip: 1,
    expect: () => [
      isA<ShopSetupState>().having(
        (s) => s.fieldErrors['name'],
        'name error',
        ShopSetupState.nameRequired,
      ),
    ],
    verify: (_) => expect(completed, 0),
  );

  blocTest<ShopSetupCubit, ShopSetupState>(
    'a bad phone number is rejected',
    build: build,
    act: (c) async {
      await c.start();
      c
        ..nameChanged('Royal')
        ..phoneChanged('abc');
      await c.submit();
    },
    verify: (c) {
      expect(c.state.fieldErrors['phone'], ShopSetupState.phoneInvalid);
      expect(completed, 0);
    },
  );

  test('choosing a country sets currency and its usual unit', () async {
    final cubit = build();
    await cubit.start();
    final uk = CountryPreset.all.firstWhere((c) => c.code == 'GB');
    cubit
      ..nameChanged('Savile Stitch')
      ..countryChanged(uk);
    expect(cubit.state.unit, uk.unit);

    await cubit.submit();

    expect(cubit.state.status, ShopSetupStatus.done);
    expect(completed, 1);
    final profile = (await business.getProfile()).valueOrNull!;
    expect(profile.name, 'Savile Stitch');
    expect(profile.currencyCode, uk.currencyCode);
    expect(profile.countryCode, 'GB');
    await cubit.close();
  });

  test('start pre-fills an existing profile', () async {
    await business.saveProfile(
      const BusinessProfile(name: 'Old Shop', phone: '0300 1112223'),
    );
    final cubit = build();
    await cubit.start();

    expect(cubit.state.name, 'Old Shop');
    expect(cubit.state.phone, '0300 1112223');
    await cubit.close();
  });
}
