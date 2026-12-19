import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/theme/tailor_theme.dart';
import '../../../l10n/l10n.dart';
import 'shop_setup_view.dart';
import 'welcome_art.dart';

/// Sets the app language (wired by the composition root, optional).
typedef LocaleSetter = Future<void> Function(Locale? locale);

/// First launch: three welcome pages, then the shop setup. There is no
/// sign-up — the shop works as a "guest" forever, entirely on the phone.
class OnboardingPage extends StatefulWidget {
  const new({this.onLanguageChanged, super.key});

  final LocaleSetter? onLanguageChanged;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

typedef _Slide = ({
  IconData icon,
  List<IconData> orbit,
  String title,
  String body,
});

class _OnboardingPageState extends State<OnboardingPage> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  List<_Slide> _slides(AppLocalizations l10n) => [
    (
      icon: Icons.menu_book_rounded,
      orbit: [Icons.straighten, Icons.content_cut, Icons.receipt_long],
      title: l10n.onboardingDiaryTitle,
      body: l10n.onboardingDiaryBody,
    ),
    (
      icon: Icons.public,
      orbit: [
        Icons.checkroom,
        Icons.dry_cleaning,
        Icons.woman,
        Icons.child_care,
      ],
      title: l10n.onboardingGarmentsTitle,
      body: l10n.onboardingGarmentsBody,
    ),
    (
      icon: Icons.cloud_off_rounded,
      orbit: [Icons.phone_android, Icons.lock_outline, Icons.backup_outlined],
      title: l10n.onboardingOfflineTitle,
      body: l10n.onboardingOfflineBody,
    ),
  ];

  void _goTo(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 380),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final slides = _slides(l10n);
    final setupIndex = slides.length;
    final onSetup = _index == setupIndex;

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_index - 1);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: _index > 0
              ? IconButton(
                  tooltip: l10n.actionBack,
                  icon: const BackButtonIcon(),
                  onPressed: () => _goTo(_index - 1),
                )
              : null,
          title: onSetup ? Text(l10n.setupTitle) : null,
          actions: [
            if (!onSetup)
              TextButton(
                onPressed: () => _goTo(setupIndex),
                child: Text(l10n.onboardingSkip),
              ),
          ],
        ),
        body: SafeArea(
          child: PageView(
            controller: _pages,
            onPageChanged: (index) => setState(() => _index = index),
            children: [
              for (final (i, slide) in slides.indexed)
                _WelcomeSlide(
                  slide: slide,
                  index: i,
                  count: slides.length,
                  onNext: () => _goTo(i + 1),
                ),
              ShopSetupView(onLanguageChanged: widget.onLanguageChanged),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeSlide extends StatelessWidget {
  const new({
    required this.slide,
    required this.index,
    required this.count,
    required this.onNext,
  });

  final _Slide slide;
  final int index;
  final int count;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final palette = context.palette;
    final tones = [
      (palette.heroStart, palette.heroEnd),
      (colors.tertiary, colors.primary),
      (palette.success, palette.heroEnd),
    ];
    final (start, end) = tones[index % tones.length];
    final isLast = index == count - 1;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: Column(
            children: [
              Expanded(
                flex: 5,
                child: Center(
                  child: WelcomeArt(
                    icon: slide.icon,
                    orbit: slide.orbit,
                    start: start,
                    end: end,
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Text(
                        slide.title,
                        textAlign: TextAlign.center,
                        style: context.text.headlineSmall,
                      ),
                      Space.gapMd,
                      Text(
                        slide.body,
                        textAlign: TextAlign.center,
                        style: context.text.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _Dots(index: index, count: count),
              Space.gapLg,
              AppButton(
                label: isLast ? l10n.onboardingStart : l10n.onboardingNext,
                icon: isLast ? Icons.storefront_outlined : null,
                expand: true,
                onPressed: onNext,
              ),
              Space.gapMd,
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const new({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${index + 1} / $count',
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            margin: const EdgeInsets.all(Space.xs),
            width: i == index ? Space.lg : Space.sm,
            height: Space.sm,
            decoration: BoxDecoration(
              color: i == index
                  ? context.colors.primary
                  : context.colors.outlineVariant,
              borderRadius: BorderRadius.circular(Space.xs),
            ),
          ),
      ],
    ),
  );
}
