import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

/// TailorBook's look: deep "ink navy" with a warm brass accent — the colours
/// of a tailor's chalk, thread and measuring tape — on calm, roomy surfaces.
///
/// Built on the kit's [AppTheme] so every kit widget keeps working; this only
/// adds brand colours and component polish. Screens never use hex values:
/// they read `context.colors` and [TailorPalette].
abstract final class TailorTheme {
  static const _ink = Color(0xFF1E3A5F);
  static const _brass = Color(0xFFB8893B);

  /// Tests swap the GPU ink sparkle for a plain ripple: the test renderer
  /// cannot load the sparkle shader.
  @visibleForTesting
  static InteractiveInkFeatureFactory? splashOverride;

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    const base = AppTheme(seedColor: _ink);
    final kit = brightness == Brightness.light ? base.light : base.dark;
    final accent = ColorScheme.fromSeed(
      seedColor: _brass,
      brightness: brightness,
    );
    final colors = kit.colorScheme.copyWith(
      tertiary: accent.primary,
      onTertiary: accent.onPrimary,
      tertiaryContainer: accent.primaryContainer,
      onTertiaryContainer: accent.onPrimaryContainer,
    );
    final text = kit.textTheme.copyWith(
      displaySmall: kit.textTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      headlineMedium: kit.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      headlineSmall: kit.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: kit.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: kit.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      labelLarge: kit.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );

    return kit.copyWith(
      splashFactory: splashOverride ?? kit.splashFactory,
      colorScheme: colors,
      textTheme: text,
      scaffoldBackgroundColor: colors.surface,
      extensions: [TailorPalette.of(brightness)],
      appBarTheme: kit.appBarTheme.copyWith(
        backgroundColor: colors.surface,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge?.copyWith(color: colors.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colors.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: Corners.lgBorder,
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surfaceContainer,
        indicatorColor: colors.primaryContainer,
        elevation: 0,
        // Five tabs on a 360 dp phone: keep labels on one line.
        labelTextStyle: WidgetStatePropertyAll(
          text.labelMedium?.copyWith(fontSize: 12, letterSpacing: 0),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 2,
        shape: const RoundedRectangleBorder(borderRadius: Corners.lgBorder),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: colors.outlineVariant),
        labelStyle: text.labelLarge,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: colors.primaryContainer,
          selectedForegroundColor: colors.onPrimaryContainer,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceContainerLow,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Corners.lg)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceContainerHigh,
        shape: const RoundedRectangleBorder(borderRadius: Corners.lgBorder),
      ),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant.withValues(alpha: 0.6),
        space: 1,
      ),
      listTileTheme: kit.listTileTheme.copyWith(
        shape: const RoundedRectangleBorder(borderRadius: Corners.mdBorder),
      ),
    );
  }
}

/// Status colours that Material's scheme has no slot for (success, warning,
/// "info"), tuned for light and dark. Read with `context.palette`.
@immutable
class TailorPalette extends ThemeExtension<TailorPalette> {
  const new({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.info,
    required this.infoContainer,
    required this.heroStart,
    required this.heroEnd,
  });

  factory of(Brightness brightness) => brightness == Brightness.light
      ? const TailorPalette(
          success: Color(0xFF1E7A4C),
          onSuccess: Color(0xFFFFFFFF),
          successContainer: Color(0xFFD4F2E0),
          warning: Color(0xFFB45309),
          onWarning: Color(0xFFFFFFFF),
          warningContainer: Color(0xFFFDE9CF),
          info: Color(0xFF2563A8),
          infoContainer: Color(0xFFDCE8F8),
          heroStart: Color(0xFF1E3A5F),
          heroEnd: Color(0xFF2E5A88),
        )
      : const TailorPalette(
          success: Color(0xFF6FD39C),
          onSuccess: Color(0xFF00391E),
          successContainer: Color(0xFF0F4A2E),
          warning: Color(0xFFF5B66A),
          onWarning: Color(0xFF452400),
          warningContainer: Color(0xFF5A3410),
          info: Color(0xFF9CC3F2),
          infoContainer: Color(0xFF1D3B60),
          heroStart: Color(0xFF16304F),
          heroEnd: Color(0xFF23486F),
        );

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color info;
  final Color infoContainer;

  /// Gradient behind the dashboard greeting.
  final Color heroStart;
  final Color heroEnd;

  @override
  TailorPalette copyWith() => this;

  @override
  TailorPalette lerp(TailorPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return TailorPalette(
      success: l(success, other.success),
      onSuccess: l(onSuccess, other.onSuccess),
      successContainer: l(successContainer, other.successContainer),
      warning: l(warning, other.warning),
      onWarning: l(onWarning, other.onWarning),
      warningContainer: l(warningContainer, other.warningContainer),
      info: l(info, other.info),
      infoContainer: l(infoContainer, other.infoContainer),
      heroStart: l(heroStart, other.heroStart),
      heroEnd: l(heroEnd, other.heroEnd),
    );
  }
}

extension TailorPaletteX on BuildContext {
  TailorPalette get palette =>
      Theme.of(this).extension<TailorPalette>() ??
      TailorPalette.of(Theme.of(this).brightness);
}
