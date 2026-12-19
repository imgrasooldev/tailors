import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../l10n/l10n.dart';

/// Home card: today's stitching tip and a door to the season trends.
///
/// Reads only `tips` and `season` from the bundled guide file — the Guide
/// feature owns the full content.
class GuideTeaserCard extends StatefulWidget {
  const new({this.today, super.key});

  /// Day used to pick the tip (tests); defaults to now.
  final DateTime? today;

  @override
  State<GuideTeaserCard> createState() => _GuideTeaserCardState();
}

class _GuideTeaserCardState extends State<GuideTeaserCard> {
  Future<_Teaser?>? _teaser;
  String? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (language != _language) {
      _language = language;
      _teaser = _load(language, widget.today ?? DateTime.now());
    }
  }

  static Future<_Teaser?> _load(String language, DateTime day) async {
    for (final lang in {language, 'en'}) {
      try {
        final raw = await rootBundle.loadString(
          'assets/guide/guide_$lang.json',
        );
        final map = jsonDecode(raw);
        if (map is! Map) continue;
        final tips = [
          for (final t in (map['tips'] as List?) ?? const [])
            if (t is String && t.trim().isNotEmpty) t.trim(),
        ];
        final season = map['season'];
        final title = season is Map ? '${season['title'] ?? ''}'.trim() : '';
        if (tips.isEmpty && title.isEmpty) continue;
        final dayOfYear = DateTime(
          day.year,
          day.month,
          day.day,
        ).difference(DateTime(day.year)).inDays;
        return _Teaser(
          tip: tips.isEmpty
              ? null
              : tips[(day.year * 366 + dayOfYear) % tips.length],
          season: title,
        );
      } on Object {
        continue;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<_Teaser?>(
    future: _teaser,
    builder: (context, snapshot) {
      final teaser = snapshot.data;
      if (teaser == null) return const SizedBox.shrink();
      return _Card(teaser: teaser);
    },
  );
}

class _Teaser {
  const new({required this.tip, required this.season});

  final String? tip;
  final String season;
}

class _Card extends StatelessWidget {
  const new({required this.teaser});

  final _Teaser teaser;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = context.palette;
    final l10n = context.l10n;
    return Card(
      child: InkWell(
        onTap: () => context.push(AppRoutes.guide),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (teaser.tip != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.md,
                  Space.md,
                  Space.md,
                  Space.sm,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: p.warningContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.lightbulb_outline, color: p.warning),
                    ),
                    const SizedBox(width: Space.sm + Space.xxs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.guideTipOfDay,
                            style: context.text.labelLarge?.copyWith(
                              color: p.warning,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            teaser.tip!,
                            style: context.text.bodyMedium?.copyWith(
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: 1, indent: Space.md, endIndent: Space.md),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.sm + Space.xxs,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_fire_department,
                    size: 20,
                    color: Color(0xFFE8590C),
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Text(
                      teaser.season.isEmpty
                          ? l10n.guideSeasonTrends
                          : '${l10n.guideSeasonTrends} · ${teaser.season}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    l10n.guideOpen,
                    style: context.text.labelLarge?.copyWith(color: c.primary),
                  ),
                  Icon(Icons.chevron_right, color: c.primary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
