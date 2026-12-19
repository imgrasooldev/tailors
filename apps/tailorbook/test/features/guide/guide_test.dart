import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tailorbook/core/domain/entities/business_profile.dart';
import 'package:tailorbook/core/domain/entities/garment_settings.dart';
import 'package:tailorbook/core/domain/repositories/business_repository.dart';
import 'package:tailorbook/core/domain/repositories/garment_repository.dart';
import 'package:tailorbook/core/presentation/shop/shop_cubit.dart';
import 'package:tailorbook/core/presentation/theme/tailor_theme.dart';
import 'package:tailorbook/features/guide/data/guide_repository.dart';
import 'package:tailorbook/features/guide/domain/guide_content.dart';
import 'package:tailorbook/features/guide/presentation/guide_cubit.dart';
import 'package:tailorbook/features/guide/presentation/pages/lesson_page.dart';
import 'package:tailorbook/l10n/l10n.dart';

const Map<String, Object?> _fixture = {
  'version': 1,
  'updated': '2026-12',
  'season': {'title': 'Eid 2027', 'subtitle': 'What sells this season'},
  'categories': [
    {'id': 'basics', 'title': 'Basics'},
    {'id': 'men', 'title': 'Menswear'},
  ],
  'lessons': [
    {
      'id': 'measure',
      'category': 'basics',
      'title': 'Taking measurements',
      'summary': 'Tape, posture and ease',
      'level': 'beginner',
      'minutes': 10,
      'garments': ['shalwar_kameez'],
      'tools': ['Measuring tape'],
      'steps': [
        {'title': 'Stand straight', 'body': 'Ask the customer to relax.'},
        {
          'title': 'Chest',
          'body': 'Around the fullest part.',
          'tip': 'Two fingers ease.',
        },
      ],
      'mistakes': ['Pulling the tape tight'],
      'proTips': ['Write it down at once'],
    },
    {
      'id': 'collar',
      'category': 'men',
      'title': 'Band collar',
      'level': 'intermediate',
      'garments': ['kurta_pajama'],
      'steps': ['Cut the band', 'Interface it'],
    },
  ],
  'trends': [
    {
      'id': 'sage',
      'title': 'Sage straight shirts',
      'when': 'Eid ul Fitr 2027',
      'audience': 'women',
      'heat': 3,
      'garments': ['kameez'],
      'colors': [
        {'name': 'Sage', 'hex': '#9CAF88'},
        {'name': 'bad', 'hex': 'nope'},
      ],
      'measurements': ['Hip + 3 in ease'],
      'stitching': [
        {'title': 'Cut straight', 'body': 'No flare.'},
      ],
    },
    {
      'id': 'sherwani',
      'kind': 'classic',
      'title': 'Classic sherwani',
      'audience': 'men',
      'heat': 2,
      'garments': ['shalwar_kameez'],
    },
    {
      'id': 'frock',
      'kind': 'classic',
      'title': 'Kids frock',
      'audience': 'kids',
    },
  ],
  'tips': ['Tip A', 'Tip B', 'Tip C'],
};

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

GuideRepository _repo(Map<String, Object?> files) =>
    GuideRepository(reader: (path) async => files[path] as String?);

void main() {
  final content = GuideContent.fromJson(_fixture);

  group('parser', () {
    test('reads the full format', () {
      expect(content.season.title, 'Eid 2027');
      expect(content.updatedAt, DateTime(2026, 12));
      expect(content.lessons, hasLength(2));
      final lesson = content.lesson('measure')!;
      expect(lesson.level, LessonLevel.beginner);
      expect(lesson.steps[1].tip, 'Two fingers ease.');
      // Plain-string steps become bodies.
      expect(content.lesson('collar')!.steps.first.body, 'Cut the band');
      final trend = content.trend('sage')!;
      expect(trend.kind, TrendKind.trend);
      expect(trend.audience, TrendAudience.women);
      expect(trend.colors, [const TrendColor(name: 'Sage', value: 0xFF9CAF88)]);
      expect(trend.measurements, ['Hip + 3 in ease']);
      expect(content.trend('sherwani')!.isClassic, isTrue);
      expect(content.seasonTrends.map((t) => t.id), ['sage']);
      expect(content.designs.map((t) => t.id), ['sherwani', 'frock']);
    });

    test('tolerates junk', () {
      final c = GuideContent.fromJson(const {
        'version': 'x',
        'lessons': [
          {'id': 'a'}, // no title: dropped
          {'id': 'b', 'title': 'B', 'level': 'expert', 'minutes': '12'},
          42,
        ],
        'trends': {'not': 'a list'},
        'tips': ['', 'ok', 3],
      });
      expect(c.version, 1);
      expect(c.lessons.single.level, LessonLevel.beginner);
      expect(c.lessons.single.minutes, 12);
      expect(c.trends, isEmpty);
      expect(c.tips, ['ok', '3']);
      expect(GuideContent.fromJson(null).isEmpty, isTrue);
    });

    test('next lesson, related lessons and a stable daily tip', () {
      expect(content.nextLesson('measure')!.id, 'collar');
      expect(content.nextLesson('collar'), isNull);
      expect(content.lessonsFor(content.trend('sherwani')!).map((l) => l.id), [
        'measure',
      ]);
      final day = DateTime(2026, 12, 19, 8);
      expect(content.tipFor(day), content.tipFor(DateTime(2026, 12, 19, 22)));
      expect(
        content.tipFor(day),
        isNot(content.tipFor(DateTime(2026, 12, 20))),
      );
    });
  });

  group('repository', () {
    test('falls back to English when the language file is missing', () async {
      final repo = _repo({GuideRepository.pathFor('en'): jsonEncode(_fixture)});
      expect((await repo.load('ur')).lessons, hasLength(2));
    });

    test('uses the language file when present, and caches it', () async {
      var reads = 0;
      final repo = GuideRepository(
        reader: (path) async {
          reads++;
          return path.endsWith('_ur.json')
              ? jsonEncode({
                  ..._fixture,
                  'season': {'title': 'عید'},
                })
              : null;
        },
      );
      expect((await repo.load('ur')).season.title, 'عید');
      await repo.load('ur');
      expect(reads, 1);
    });

    test('broken JSON gives empty content, not a crash', () async {
      final repo = _repo({GuideRepository.pathFor('en'): '{oops'});
      expect((await repo.load('en')).isEmpty, isTrue);
    });

    test('progress survives a restart', () async {
      final prefs = InMemoryPreferencesStore();
      final first = GuideProgress(prefs);
      await first.toggleDone('measure');
      await first.toggleSaved('sage');
      await first.toggleSaved('collar');
      await first.toggleSaved('collar');
      final again = await GuideProgress(prefs).current;
      expect(again.done, {'measure'});
      expect(again.saved, {'sage'});
    });
  });

  group('cubit', () {
    GuideCubit build() => GuideCubit(
      _repo({GuideRepository.pathFor('en'): jsonEncode(_fixture)}),
      GuideProgress(InMemoryPreferencesStore()),
    );

    blocTest<GuideCubit, GuideState>(
      'filters lessons by category and search',
      build: build,
      act: (c) async {
        await c.start('en');
        c.selectCategory('men');
        expect(c.state.visibleLessons.map((l) => l.id), ['collar']);
        c
          ..selectCategory('men') // tapping again clears it
          ..search('TAPE');
      },
      verify: (c) {
        expect(c.state.category, isNull);
        expect(c.state.visibleLessons.map((l) => l.id), ['measure']);
      },
    );

    blocTest<GuideCubit, GuideState>(
      'designs filter by audience and keep everyone-designs',
      build: build,
      act: (c) async {
        await c.start('en');
        c
          ..selectTab(GuideTab.designs)
          ..selectAudience(TrendAudience.men);
        expect(c.state.visibleTrends.map((t) => t.id), ['sage']);
        expect(c.state.visibleDesigns.map((t) => t.id), ['sherwani']);
        c.selectAudience(null);
      },
      verify: (c) => expect(c.state.visibleDesigns, hasLength(2)),
    );

    blocTest<GuideCubit, GuideState>(
      'done and saved flow into the state',
      build: build,
      act: (c) async {
        await c.start('en');
        await c.toggleDone('measure');
        await c.toggleSaved('sage');
        await Future<void>.delayed(Duration.zero);
      },
      verify: (c) {
        expect(c.state.doneCount, 1);
        expect(c.state.savedTrends.map((t) => t.id), ['sage']);
      },
    );
  });

  testWidgets('lesson page shows steps, mistakes and marks done', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1080, 2436)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final cubit = GuideCubit(
      _repo({GuideRepository.pathFor('en'): jsonEncode(_fixture)}),
      GuideProgress(InMemoryPreferencesStore()),
    );
    addTearDown(cubit.close);
    await cubit.start('en');

    await tester.pumpWidget(
      MaterialApp(
        theme: TailorTheme.light.copyWith(
          splashFactory: InkRipple.splashFactory,
        ),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => _shop()),
            BlocProvider.value(value: cubit),
          ],
          child: const LessonPage(lessonId: 'measure'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Taking measurements'), findsOneWidget);
    expect(find.text('Stand straight'), findsOneWidget);
    expect(find.text('Two fingers ease.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Pulling the tape tight'), 200);
    expect(find.text('Common mistakes'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lesson-done')));
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(cubit.state.done, {'measure'});
    expect(find.text('Done — tap to undo'), findsOneWidget);
  });
}
