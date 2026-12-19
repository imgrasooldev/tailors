// Renders the Google Play listing graphics from the real app with demo data:
// 8 phone screenshots (1080×1920), the feature graphic (1024×500) and the
// 512×512 icon. Skipped in normal runs (see dart_test.yaml). Run:
//
//   flutter test test/store --run-skipped                  # English
//   $env:STORE_LANG='ur'; flutter test test/store --run-skipped   # Urdu
//
// Output: apps/tailorbook/store/ (committed, uploaded to Play Console).
// Urdu text needs a font with Arabic-script glyphs; the Urdu run borrows
// Segoe UI from C:\Windows\Fonts (test-only, nothing is added to the app).
@Tags(['store'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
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

import 'png.dart';

// Brand colours (TailorTheme ink navy + brass).
const _inkDeep = Color(0xFF12263F);
const _ink = Color(0xFF1E3A5F);
const _inkLight = Color(0xFF2C5282);
const _brass = Color(0xFFB8893B);
const _brassLight = Color(0xFFE2B866);

final _urdu = Platform.environment['STORE_LANG'] == 'ur';

Future<void> _loadFonts() async {
  final sdk =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  final dir = '$sdk/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      final bytes = File(p).readAsBytesSync();
      loader.addFont(Future.syncValue(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  if (_urdu) {
    // Segoe UI covers Latin and the Urdu letters (ٹ ڈ ڑ ں ے ھ).
    const win = r'C:\Windows\Fonts';
    await load('Roboto', [
      '$win\\segoeui.ttf',
      '$win\\seguisb.ttf',
      '$win\\segoeuib.ttf',
    ]);
  } else {
    await load('Roboto', [
      for (final f in ['regular', 'medium', 'bold', 'light', 'black'])
        if (File('$dir/roboto-$f.ttf').existsSync()) '$dir/roboto-$f.ttf',
    ]);
  }
  await load('MaterialIcons', ['$dir/materialicons-regular.otf']);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 25; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Map<String, double> _values(String garment, double base) {
  final keys = GarmentLibrary.byKey[garment]!.fieldKeys;
  return {for (final (i, k) in keys.indexed) k: ((base + i * 1.375) % 44) + 6};
}

const _urduNames = {
  'shalwar_kameez': 'شلوار قمیض',
  'ladies_suit': 'لیڈیز سوٹ',
  'sherwani': 'شیروانی',
  'lehenga_choli': 'لہنگا چولی',
  'kurta_pajama': 'کرتا پاجامہ',
  'frock_kurti': 'فراک / کرتی',
  'waistcoat': 'واسکٹ',
};

/// Demo shop "Royal Tailors" with customers, orders, karigars and two orders
/// that have been waiting on the rack for days.
Future<Map<String, String>> _seed() async {
  final now = DateTime.now().toUtc();
  await di<BusinessRepository>().saveProfile(
    BusinessProfile(
      name: _urdu ? 'رائل ٹیلرز' : 'Royal Tailors',
      ownerName: 'Ahmed',
      phone: '0300 1234567',
      address: 'Liberty Market, Lahore',
    ),
  );
  await di<OnboardingRepository>().complete();
  final customers = di<CustomerRepository>();
  final names = _urdu
      ? [
          ('محمد عثمان', '0301 2345678', true, Gender.male),
          ('عائشہ خان', '0321 9876543', false, Gender.female),
          ('بلال احمد', '0333 4455667', false, Gender.male),
          ('فاطمہ نور', '0345 1122334', true, Gender.female),
          ('حمزہ علی', '0312 7788990', false, Gender.male),
          ('زینب رضا', '0300 5566778', false, Gender.female),
        ]
      : [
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
  final latest = (await measures.save(
    MeasurementDraft(
      customerId: ids[0],
      garmentKey: 'shalwar_kameez',
      values: _values('shalwar_kameez', 14.5),
      fit: FitPreference.slim,
    ),
  )).valueOrNull!;
  final orders = di<OrderRepository>();
  final orderIds = <String>[];
  final plan = [
    (0, 'shalwar_kameez', 'Shalwar Kameez', 2, 3500, 3, 2000),
    (1, 'ladies_suit', 'Ladies Suit', 1, 4500, 1, 1000),
    (2, 'sherwani', 'Sherwani', 1, 25000, 10, 10000),
    (3, 'lehenga_choli', 'Lehenga Choli', 1, 35000, 0, 15000),
    (4, 'kurta_pajama', 'Kurta Pajama', 3, 2800, -2, 0),
    (5, 'frock_kurti', 'Frock / Kurti', 2, 3000, 5, 3000),
    (2, 'waistcoat', 'Waistcoat', 1, 6500, -4, 3000),
  ];
  for (final (c, key, name, qty, price, dueDays, advance) in plan) {
    final r = await orders.saveOrder(
      OrderDraft(
        customerId: ids[c],
        bookedAt: now.subtract(const Duration(days: 6)),
        dueAt: now.add(Duration(days: dueDays)),
        isExpress: dueDays == 1,
        advance: advance,
        items: [
          OrderItemDraft(
            garmentKey: key,
            garmentName: _urdu ? _urduNames[key] ?? name : name,
            quantity: qty,
            unitPrice: price,
            measurements: _values(key, 13),
          ),
        ],
      ),
    );
    orderIds.add(r.valueOrNull!.id);
  }
  final cards = await orders.watchProduction().first;
  final workers = di<WorkerRepository>();
  final rashid = (await workers.saveWorker(
    WorkerDraft(
      name: _urdu ? 'راشد احمد' : 'Rashid Ahmed',
      phone: '0301 2223344',
      skill: _urdu ? 'شلوار قمیض، کرتا' : 'Shalwar kameez, kurta',
      rates: const {
        'shalwar_kameez': 600,
        'kurta_pajama': 500,
        'ladies_suit': 800,
        'frock_kurti': 700,
        'waistcoat': 900,
      },
    ),
  )).valueOrNull!;
  final bilal = (await workers.saveWorker(
    WorkerDraft(
      name: _urdu ? 'بلال خان' : 'Bilal Khan',
      phone: '0333 5556677',
      skill: _urdu ? 'شیروانی، برائیڈل' : 'Sherwani, bridal',
      rates: const {'sherwani': 3000, 'lehenga_choli': 4000},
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
  // Workshop spread: cutting, stitching, finishing, trial…
  final spread = [
    ProductionStage.received,
    ProductionStage.stitching,
    ProductionStage.cutting,
    ProductionStage.trial,
    ProductionStage.finishing,
    ProductionStage.stitching,
    ProductionStage.cutting,
    ProductionStage.stitching,
  ];
  for (final (i, card) in cards.indexed) {
    await orders.setItemStage(card.item.id, spread[i % spread.length]);
  }
  // Two orders ready and waiting on the rack (kurta: 9 days, waistcoat: 4).
  final db = di<AppDatabase>();
  for (final (index, days, rack) in [(4, 9, 'B-12'), (6, 4, 'A-3')]) {
    final order = (await orders.getOrder(orderIds[index])).valueOrNull!;
    for (final item in order.items) {
      await orders.setItemStage(item.id, ProductionStage.ready);
    }
    await orders.setRack(order.id, rack);
    await (db.update(db.orders)..where((t) => t.id.equals(order.id))).write(
      OrdersCompanion(readyAt: Value(now.subtract(Duration(days: days)))),
    );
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
  // A payment so "collected this month" isn't zero.
  await orders.addPayment(
    PaymentDraft(
      customerId: ids[2],
      orderId: orderIds[2],
      amount: 5000,
      paidAt: now,
    ),
  );
  return {
    'customer': ids[0],
    'order': orderIds[0],
    'worker': rashid.id,
    'measurement': latest.id,
  };
}

/// One marketing frame: caption over the brand gradient, app screen in a
/// phone.
class _Caption {
  const new(this.title, this.subtitle, {this.lightStatus = false});
  final String title;
  final String subtitle;

  /// White status-bar icons (screen top is dark).
  final bool lightStatus;
}

const _captionsEn = [
  _Caption(
    'Your whole shop\nin one diary',
    'Orders, deliveries and cash at a glance',
    lightStatus: true,
  ),
  _Caption(
    'Measurements for\nevery garment',
    '50+ garments · inches with ¼ ½ ¾',
  ),
  _Caption('Orders, advance\n& balance', 'A clear bill for every customer'),
  _Caption('Track every\npiece', 'Cutting · stitching · trial · ready'),
  _Caption(
    'Karigar wages,\nauto-calculated',
    'Piece rates, advances and payslips',
  ),
  _Caption(
    'Never forget\na pickup',
    'Waiting days, racks & WhatsApp reminders',
  ),
  _Caption('Learn stitching\n& new trends', '31 lessons · 38 designs & trends'),
  _Caption(
    '100% offline\n& private',
    'No signup, no internet. Data stays on your phone',
  ),
];

const _captionsUr = [
  _Caption(
    'پوری دکان\nایک ڈائری میں',
    'آرڈر، ڈلیوری اور حساب ایک نظر میں',
    lightStatus: true,
  ),
  _Caption('ہر لباس کا\nناپ محفوظ', '50 سے زیادہ لباس · انچ میں ¼ ½ ¾'),
  _Caption('آرڈر، ایڈوانس\nاور بقایا', 'ہر گاہک کا صاف ستھرا بل'),
  _Caption('ہر پیس پر\nنظر رکھیں', 'کٹنگ · سلائی · ٹرائل · تیار'),
  _Caption('کاریگر کی اجرت\nخود بخود حساب', 'فی پیس ریٹ، ایڈوانس اور پرچی'),
  _Caption('کوئی سوٹ\nپڑا نہ رہے', 'انتظار کے دن، ریک اور واٹس ایپ یاد دہانی'),
  _Caption('سلائی سیکھیں\nنئے ٹرینڈ جانیں', '31 اسباق · 38 ڈیزائن اور ٹرینڈ'),
  _Caption(
    '100٪ آف لائن\nاور محفوظ',
    'نہ سائن اپ، نہ انٹرنیٹ۔ ڈیٹا آپ کے فون میں',
  ),
];

/// Draws the brand background with soft brass and blue glows.
class _Backdrop extends StatelessWidget {
  const new({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [_inkDeep, _ink, _inkLight],
      ),
    ),
    child: Stack(
      children: [
        Positioned(
          top: -120,
          right: -100,
          child: _glow(320, _brass.withValues(alpha: 0.30)),
        ),
        Positioned(
          bottom: -140,
          left: -120,
          child: _glow(360, const Color(0xFF4A7BB7).withValues(alpha: 0.35)),
        ),
        Positioned.fill(child: child),
      ],
    ),
  );

  static Widget _glow(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  );
}

/// A phone body around a captured screen, with a drawn status bar.
class _Phone extends StatelessWidget {
  const new({
    required this.screen,
    required this.width,
    this.lightStatus = false,
  });

  final ui.Image screen;
  final double width;
  final bool lightStatus;

  @override
  Widget build(BuildContext context) {
    const bezel = 7.0;
    final screenWidth = width - bezel * 2;
    final screenHeight = screenWidth * screen.height / screen.width;
    final scale = screenWidth / 360;
    final status = lightStatus ? Colors.white : const Color(0xFF1B1B1F);
    return Container(
      width: width,
      padding: const EdgeInsets.all(bezel),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0F17),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: const Color(0xFF3A4556), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 40,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(27),
        child: SizedBox(
          width: screenWidth,
          height: screenHeight,
          child: Stack(
            children: [
              Positioned.fill(
                child: RawImage(
                  image: screen,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  filterQuality: FilterQuality.high,
                ),
              ),
              // Status bar (the app reserves 24 dp at the top).
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 24 * scale,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24 * scale),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      children: [
                        Text(
                          '9:41',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: status,
                            fontSize: 12 * scale,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        for (final icon in [
                          Icons.signal_cellular_alt,
                          Icons.wifi,
                          Icons.battery_full,
                        ])
                          Padding(
                            padding: EdgeInsets.only(left: 3 * scale),
                            child: Icon(icon, size: 13 * scale, color: status),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              // Camera hole.
              Positioned(
                top: 6 * scale,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 11 * scale,
                    height: 11 * scale,
                    decoration: const BoxDecoration(
                      color: Color(0xFF05070B),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScreenshotFrame extends StatelessWidget {
  const new({required this.caption, required this.screen, this.badge});

  final _Caption caption;
  final ui.Image screen;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final rtl = _urdu;
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: SizedBox(
        width: 360,
        height: 640,
        child: _Backdrop(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 34,
                left: 22,
                right: 22,
                child: Column(
                  children: [
                    Container(
                      width: 34,
                      height: 4,
                      decoration: BoxDecoration(
                        color: _brassLight,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      caption.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: Colors.white,
                        fontSize: rtl ? 27 : 29,
                        height: rtl ? 1.3 : 1.12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: rtl ? 0 : -0.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      caption.subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 13.5,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: rtl ? 196 : 182,
                left: 0,
                right: 0,
                child: Center(
                  child: _Phone(
                    screen: screen,
                    width: 272,
                    lightStatus: caption.lightStatus,
                  ),
                ),
              ),
              if (badge != null)
                Positioned(
                  top: rtl ? 172 : 158,
                  left: 0,
                  right: 0,
                  child: badge!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfflineBadge extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: _brass,
        borderRadius: BorderRadius.circular(40),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, color: Colors.white, size: 16),
          const SizedBox(width: 7),
          Text(
            _urdu ? 'انٹرنیٹ کے بغیر چلتی ہے' : 'Works without internet',
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _FeatureGraphic extends StatelessWidget {
  const new({required this.icon, required this.screen});

  final ui.Image icon;
  final ui.Image screen;

  @override
  Widget build(BuildContext context) {
    final rtl = _urdu;
    final text = Padding(
      padding: const EdgeInsetsDirectional.only(start: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: RawImage(
              image: icon,
              width: 56,
              height: 56,
              filterQuality: FilterQuality.high,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'TailorBook',
            style: TextStyle(
              fontFamily: 'Roboto',
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            rtl
                ? 'درزی کی ڈائری · ناپ · آرڈر · کاریگر'
                : 'Tailor diary · Measurements\nOrders · Karigar wages',
            style: TextStyle(
              fontFamily: 'Roboto',
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: rtl ? 15 : 13.5,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _brass,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              rtl
                  ? '100٪ آف لائن · اردو اور انگریزی'
                  : '100% offline · English & Urdu',
              style: const TextStyle(
                fontFamily: 'Roboto',
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: SizedBox(
        width: 512,
        height: 250,
        child: _Backdrop(
          child: Stack(
            children: [
              Positioned.fill(
                child: Row(
                  children: [
                    Expanded(child: text),
                    const SizedBox(width: 196),
                  ],
                ),
              ),
              PositionedDirectional(
                end: 34,
                top: 26,
                child: Transform.rotate(
                  angle: rtl ? 0.14 : -0.14,
                  child: _Phone(screen: screen, width: 150, lightStatus: true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('store listing graphics', (tester) async {
    // A 9:16 phone: 360×640 dp at 3× = 1080×1920 px (Play's max ratio is 2:1).
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 72);
    tester.view.viewPadding = const FakeViewPadding(top: 72);
    addTearDown(tester.view.reset);
    TailorTheme.splashOverride = InkRipple.splashFactory;
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    await tester.runAsync(_loadFonts);

    final preferences = InMemoryPreferencesStore();
    if (_urdu) preferences.values['appearance.locale'] = 'ur';
    preferences.values['appearance.theme_mode'] = 'light';
    // Backed up today: no backup reminder on the marketing home screen.
    preferences.values['backup.last_at'] = DateTime.now()
        .toUtc()
        .toIso8601String();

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
    final ids = (await tester.runAsync(_seed))!;

    const appKey = Key('app');
    await tester.pumpWidget(const RepaintBoundary(key: appKey, child: App()));
    await _settle(tester);

    // Full-resolution capture (flutter_test's captureImage is 1×).
    Future<ui.Image> capture(Key key) async => (await tester.runAsync(
      () => (tester.renderObject(find.byKey(key)) as RenderRepaintBoundary)
          .toImage(pixelRatio: tester.view.devicePixelRatio),
    ))!;

    Future<ui.Image> grab() => capture(appKey);

    Future<ui.Image> screen(
      String route, {
      double scroll = 0,
      Offset? swipeAt,
      Finder? tap,
    }) async {
      di<GoRouter>().go(route);
      await _settle(tester);
      if (tap != null && tap.evaluate().isNotEmpty) {
        await tester.tap(tap.first);
        await _settle(tester);
      }
      if (swipeAt != null) {
        await tester.dragFrom(swipeAt, Offset(_urdu ? 300 : -300, 0));
        await _settle(tester);
      }
      if (scroll != 0) {
        await tester.drag(find.byType(Scrollable).first, Offset(0, -scroll));
        await _settle(tester);
      }
      return await grab();
    }

    final guideFile = File('assets/guide/guide_${_urdu ? 'ur' : 'en'}.json')
        .readAsStringSync();
    final trendId = RegExp(r'"id":\s*"(trend-[^"]+)"')
        .firstMatch(guideFile)
        ?.group(1);

    final shots = <ui.Image>[
      await screen(AppRoutes.home),
      await screen(
        AppRoutes.measurementNew(
          ids['customer']!,
          garmentKey: 'shalwar_kameez',
          fromId: ids['measurement'],
        ),
        tap: find.byIcon(Icons.content_copy),
      ),
      await screen(AppRoutes.order(ids['order']!), scroll: 420),
      await screen(AppRoutes.workshop, swipeAt: const Offset(180, 470)),
      await screen(AppRoutes.worker(ids['worker']!)),
      await screen(AppRoutes.ordersFiltered('ready')),
      await screen(
        trendId == null ? AppRoutes.guide : AppRoutes.guideTrend(trendId),
      ),
      await screen(AppRoutes.customer(ids['customer']!)),
    ];
    final home = shots.first;

    final iconBytes = File('assets/brand/icon.png').readAsBytesSync();
    final icon = (await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(iconBytes);
      return (await codec.getNextFrame()).image;
    }))!;

    // Leave the app; render the frames.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));

    const boundary = Key('frame');
    Future<void> save(String path, Widget child, {bool alpha = false}) async {
      await tester.pumpWidget(RepaintBoundary(key: boundary, child: child));
      await tester.pump();
      await tester.runAsync(() async {
        final image =
            await (tester.renderObject(find.byKey(boundary))
                    as RenderRepaintBoundary)
                .toImage(pixelRatio: tester.view.devicePixelRatio);
        final raw = await image.toByteData();
        File(path)
          ..parent.createSync(recursive: true)
          ..writeAsBytesSync(
            encodePng(
              raw!.buffer.asUint8List(),
              image.width,
              image.height,
              alpha: alpha,
            ),
          );
      });
    }

    final lang = _urdu ? 'ur' : 'en';
    final captions = _urdu ? _captionsUr : _captionsEn;
    for (final (i, caption) in captions.indexed) {
      await save(
        'store/$lang/0${i + 1}.png',
        Center(
          child: _ScreenshotFrame(
            caption: caption,
            screen: shots[i],
            badge: i == 7 ? const _OfflineBadge() : null,
          ),
        ),
      );
    }

    // Feature graphic: 512×250 dp at 2× = 1024×500 px.
    tester.view.physicalSize = const Size(1024, 500);
    tester.view.devicePixelRatio = 2;
    await save(
      'store/feature_graphic${_urdu ? '_ur' : ''}.png',
      Center(
        child: _FeatureGraphic(icon: icon, screen: home),
      ),
    );

    if (!_urdu) {
      // Play icon: the square full-bleed icon at 512×512 (Play masks it).
      tester.view.physicalSize = const Size(512, 512);
      tester.view.devicePixelRatio = 1;
      await save(
        'store/icon_512.png',
        Center(
          child: RawImage(
            image: icon,
            width: 512,
            height: 512,
            filterQuality: FilterQuality.high,
          ),
        ),
        alpha: true,
      );
    }

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => di<AppDatabase>().close());
  });
}
