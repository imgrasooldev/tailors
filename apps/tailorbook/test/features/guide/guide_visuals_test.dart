import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tailorbook/core/presentation/theme/tailor_theme.dart';
import 'package:tailorbook/features/guide/data/guide_art.dart';
import 'package:tailorbook/features/guide/data/guide_repository.dart';
import 'package:tailorbook/features/guide/domain/guide_content.dart';
import 'package:tailorbook/features/guide/presentation/guide_cubit.dart';
import 'package:tailorbook/features/guide/presentation/pages/dictionary_pages.dart';
import 'package:tailorbook/features/guide/presentation/widgets/art_plate.dart';
import 'package:tailorbook/features/guide/presentation/widgets/guide_widgets.dart';
import 'package:tailorbook/l10n/l10n.dart';

/// Every drawing request gets one small inline SVG, so tests don't depend on
/// which art files the art set has today.
const _svg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 500"> '
    '<path d="M100 60 L300 60 L320 440 L80 440 Z" fill="#F3F5F9" '
    'stroke="#1F3A5F" stroke-width="2.5"/></svg>';

class _ArtBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key.endsWith('.svg')) {
      return ByteData.sublistView(Uint8List.fromList(utf8.encode(_svg)));
    }
    return await rootBundle.load(key);
  }
}

const Map<String, Object?> _dictionary = {
  'version': 1,
  'groups': [
    {
      'id': 'necklines',
      'title': 'Necklines',
      'summary': 'Front neck shapes',
      'items': [
        {
          'id': 'round',
          'name': 'Round',
          'note': 'Classic',
          'image': 'dict-necklines-round.svg',
        },
        {'id': 'v', 'name': 'V neck', 'image': 'dict-necklines-v.svg'},
        {'id': 'no-image', 'name': 'Broken'},
        'junk',
      ],
    },
    {'id': 'empty', 'title': 'Empty', 'items': <Object?>[]},
  ],
  'charts': [
    {
      'id': 'men',
      'title': 'Men',
      'image': 'measure-men.svg',
      'points': [
        {'n': 1, 'name': 'Chest', 'how': 'Fullest part'},
        {'name': 'Waist'},
        {'n': 3},
      ],
    },
    {'id': 'no-image', 'title': 'x'},
  ],
};

GuideArt _art(Iterable<String> files) =>
    GuideArt(lister: () async => files.map((f) => '${GuideArt.dir}$f'));

void main() {
  group('parsing', () {
    test('captions on lessons and steps are optional', () {
      final lesson = GuideLesson.fromJson(const {
        'id': 'l',
        'title': 'L',
        'coverCaption': ' 1 = chest ',
        'steps': [
          {'title': 'a', 'imageCaption': 'A is the fold'},
          'b',
        ],
      });
      expect(lesson.coverCaption, '1 = chest');
      expect(lesson.steps.first.imageCaption, 'A is the fold');
      expect(lesson.steps.last.imageCaption, '');
    });

    test('dictionary drops broken entries and numbers points', () {
      final d = GuideDictionary.fromJson(_dictionary);
      expect(d.groups.map((g) => g.id), ['necklines']);
      expect(d.group('necklines')!.items.map((i) => i.id), ['round', 'v']);
      expect(d.charts.map((c) => c.id), ['men']);
      expect(d.chart('men')!.points.map((p) => (p.n, p.name)), [
        (1, 'Chest'),
        (2, 'Waist'),
      ]);
      expect(d.search('v n').map((m) => m.$2.id), ['v']);
      expect(d.search('  '), isEmpty);
      expect(GuideDictionary.fromJson('nonsense').isEmpty, isTrue);
    });

    test('repository falls back to the English dictionary', () async {
      final repo = GuideRepository(
        reader: (path) async => switch (path) {
          final p when p == GuideRepository.dictionaryPathFor('ur') => '{bad',
          final p when p == GuideRepository.dictionaryPathFor('en') =>
            jsonEncode(_dictionary),
          _ => null,
        },
      );
      final d = await repo.dictionary('ur');
      expect(d.groups.single.title, 'Necklines');
      expect(
        await GuideRepository(reader: (_) async => null).dictionary('en'),
        GuideDictionary.empty,
      );
    });
  });

  group('GuideArt', () {
    test('finds drawings by naming convention', () async {
      final art = GuideArt(
        lister: () async => [
          'assets/guide/art/flat-sage.svg',
          'assets/guide/art/lesson-measure.svg',
          'assets/guide/art/step-measure-2.svg',
          'assets/guide/art/STYLE.md',
          'assets/guide/guide_en.json',
        ],
      );
      await art.load();
      expect(art.flatFor('sage'), 'assets/guide/art/flat-sage.svg');
      expect(art.flatFor('other'), isNull);
      expect(art.coverFor('measure'), 'assets/guide/art/lesson-measure.svg');
      expect(art.stepFor('measure', 1), isNull);
      expect(art.stepFor('measure', 2), 'assets/guide/art/step-measure-2.svg');
      expect(art.file('STYLE.md'), isNull);
      expect(art.file(''), isNull);
    });

    test('an unreadable manifest means no drawings, not a crash', () async {
      final art = GuideArt(lister: () async => throw StateError('x'));
      await expectLater(art.load(), throwsStateError);
      expect(art.isEmpty, isTrue);
    });
  });

  Widget app(Widget child, {GuideCubit? cubit}) => DefaultAssetBundle(
    bundle: _ArtBundle(),
    child: MaterialApp(
      theme: TailorTheme.light.copyWith(splashFactory: InkRipple.splashFactory),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: cubit == null
          ? child
          : BlocProvider.value(value: cubit, child: child),
    ),
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
  }

  void phone(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(1080, 2436)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('a plate opens the zoom viewer and swipes its gallery', (
    tester,
  ) async {
    phone(tester);
    const gallery = [
      ArtImage('assets/guide/art/a.svg', title: 'First', caption: 'One'),
      ArtImage('assets/guide/art/b.svg', title: 'Second', caption: 'Two'),
    ];
    await tester.pumpWidget(
      app(
        Scaffold(
          body: Center(
            child: SizedBox(
              width: 200,
              child: ArtPlate(image: gallery.first, gallery: gallery),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.byType(ArtPlate));
    await settle(tester);

    expect(find.byKey(const Key('art-viewer')), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('One'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-600, 0), 1500);
    await settle(tester);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('Two'), findsOneWidget);

    await tester.tap(find.byKey(const Key('art-viewer-close')));
    await settle(tester);
    expect(find.byKey(const Key('art-viewer')), findsNothing);
  });

  testWidgets('step drawings appear inside the timeline', (tester) async {
    phone(tester);
    await tester.pumpWidget(
      app(
        const Scaffold(
          body: SingleChildScrollView(
            child: StepTimeline(
              [
                GuideStep(title: 'Cut', imageCaption: 'A to B is the chest'),
                GuideStep(title: 'Sew'),
              ],
              images: ['assets/guide/art/step-x-1.svg', null],
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    expect(find.byKey(const Key('step-art-1')), findsOneWidget);
    expect(find.byKey(const Key('step-art-2')), findsNothing);
    expect(find.text('A to B is the chest'), findsOneWidget);
  });

  testWidgets('dictionary item → show to customer', (tester) async {
    phone(tester);
    final cubit = GuideCubit(
      GuideRepository(
        reader: (path) async => path == GuideRepository.dictionaryPathFor('en')
            ? jsonEncode(_dictionary)
            : null,
      ),
      GuideProgress(InMemoryPreferencesStore()),
      art: _art(['dict-necklines-round.svg', 'dict-necklines-v.svg']),
    );
    addTearDown(cubit.close);
    await cubit.start('en');

    await tester.pumpWidget(
      app(const DictionaryGroupPage(groupId: 'necklines'), cubit: cubit),
    );
    await settle(tester);
    expect(find.text('Necklines'), findsOneWidget);
    await tester.tap(find.byKey(const Key('dictionary-item-v')));
    await settle(tester);
    expect(find.text('V neck'), findsWidgets);

    await tester.tap(find.byKey(const Key('dictionary-present')));
    await settle(tester);
    expect(find.byKey(const Key('art-viewer')), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('art-viewer-present-name')))
          .data,
      'V neck',
    );
  });

  testWidgets('measuring chart lists its points and highlights one', (
    tester,
  ) async {
    phone(tester);
    final cubit = GuideCubit(
      GuideRepository(
        reader: (path) async => path == GuideRepository.dictionaryPathFor('en')
            ? jsonEncode(_dictionary)
            : null,
      ),
      GuideProgress(InMemoryPreferencesStore()),
      art: _art(['measure-men.svg']),
    );
    addTearDown(cubit.close);
    await cubit.start('en');

    await tester.pumpWidget(
      app(const MeasureChartPage(chartId: 'men'), cubit: cubit),
    );
    await settle(tester);
    expect(find.text('Chest'), findsOneWidget);
    expect(find.text('Fullest part'), findsOneWidget);
    await tester.tap(find.byKey(const Key('chart-point-2')));
    await settle(tester);
    // With Waist selected, other points hide their "how".
    expect(find.text('Fullest part'), findsNothing);
  });
}
