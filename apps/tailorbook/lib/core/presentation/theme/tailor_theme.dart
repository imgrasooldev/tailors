import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'field_border.dart';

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
      inputDecorationTheme: _fields(colors, text, brightness),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.primary,
        selectionColor: colors.primary.withValues(alpha: 0.25),
        selectionHandleColor: colors.primary,
      ),
      listTileTheme: kit.listTileTheme.copyWith(
        shape: const RoundedRectangleBorder(borderRadius: Corners.mdBorder),
      ),
    );
  }

  /// Text fields: a bright, softly bordered box with the label inside it.
  /// Focus turns the ring, label and icon to the brand colour; errors turn
  /// them red. Works on the page background and inside cards alike.
  static InputDecorationTheme _fields(
    ColorScheme colors,
    TextTheme text,
    Brightness brightness,
  ) {
    final light = brightness == Brightness.light;
    final rest = colors.outlineVariant.withValues(alpha: light ? 0.9 : 0.6);
    Color tint(Set<WidgetState> s, {required Color idle}) {
      if (s.contains(WidgetState.disabled)) {
        return colors.onSurface.withValues(alpha: 0.38);
      }
      if (s.contains(WidgetState.error)) return colors.error;
      if (s.contains(WidgetState.focused)) return colors.primary;
      return idle;
    }

    return InputDecorationTheme(
      filled: true,
      fillColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? colors.onSurface.withValues(alpha: 0.04)
            : light
            ? colors.surfaceContainerLowest
            : colors.surfaceContainerHigh,
      ),
      hoverColor: colors.primary.withValues(alpha: 0.04),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      border: FieldBorder(borderSide: BorderSide(color: rest)),
      enabledBorder: FieldBorder(borderSide: BorderSide(color: rest)),
      focusedBorder: FieldBorder(
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
      errorBorder: FieldBorder(borderSide: BorderSide(color: colors.error)),
      focusedErrorBorder: FieldBorder(
        borderSide: BorderSide(color: colors.error, width: 2),
      ),
      disabledBorder: FieldBorder(
        borderSide: BorderSide(color: rest.withValues(alpha: 0.4)),
      ),
      labelStyle: WidgetStateTextStyle.resolveWith(
        (s) => (text.bodyLarge ?? const TextStyle()).copyWith(
          color: tint(s, idle: colors.onSurfaceVariant),
        ),
      ),
      floatingLabelStyle: WidgetStateTextStyle.resolveWith(
        (s) => (text.bodyMedium ?? const TextStyle()).copyWith(
          fontWeight: FontWeight.w600,
          color: tint(s, idle: colors.onSurfaceVariant),
        ),
      ),
      hintStyle: text.bodyLarge?.copyWith(
        color: colors.onSurfaceVariant.withValues(alpha: 0.6),
      ),
      helperStyle: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
      errorStyle: text.bodySmall?.copyWith(
        color: colors.error,
        fontWeight: FontWeight.w500,
      ),
      prefixIconColor: WidgetStateColor.resolveWith(
        (s) => tint(s, idle: colors.onSurfaceVariant),
      ),
      suffixIconColor: WidgetStateColor.resolveWith(
        (s) => tint(s, idle: colors.onSurfaceVariant),
      ),
      prefixStyle: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
      suffixStyle: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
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
