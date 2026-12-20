// Contact sheets of the guide's SVG drawings, for design review.
//
//   flutter test test/art --run-skipped --update-goldens
//   ART_FILTER=flat- flutter test test/art --run-skipped --update-goldens
//
// Writes test/art/out/sheet_NN.png (git-ignored): 3 columns, each drawing on
// the white "plate" the app shows it on, with its file name underneath.
@Tags(['art'])
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _loadRoboto() async {
  final sdk =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  final loader = FontLoader('Roboto');
  for (final f in ['roboto-regular.ttf', 'roboto-bold.ttf']) {
    final bytes = File('$sdk/bin/cache/artifacts/material_fonts/$f')
        .readAsBytesSync();
    loader.addFont(Future.syncValue(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  testWidgets('art contact sheets', (tester) async {
    await tester.runAsync(_loadRoboto);
    final filter = Platform.environment['ART_FILTER'] ?? '';
    final files =
        Directory('assets/guide/art')
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.svg'))
            .where((f) => f.uri.pathSegments.last.contains(filter))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    if (files.isEmpty) return;

    const perSheet = 9;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (var s = 0; s * perSheet < files.length; s++) {
      final batch = files.skip(s * perSheet).take(perSheet).toList();
      tester.view.physicalSize = const Size(1200, 1500);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(fontFamily: 'Roboto'),
          home: Scaffold(
            backgroundColor: const Color(0xFFE9ECF2),
            body: GridView.count(
              crossAxisCount: 3,
              padding: const EdgeInsets.all(16),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.78,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final f in batch)
                  Column(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.all(12),
                          child: SvgPicture.string(f.readAsStringSync()),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        f.uri.pathSegments.last,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      );
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile(
          'out/sheet_${filter.isEmpty ? 'all' : filter}'
          '${(s + 1).toString().padLeft(2, '0')}.png',
        ),
      );
    }
  });
}
