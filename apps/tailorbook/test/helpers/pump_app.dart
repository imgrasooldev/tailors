import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tailorbook/core/presentation/theme/tailor_theme.dart';
import 'package:tailorbook/l10n/l10n.dart';

/// Pumps [widget] inside a `MaterialApp` with the app theme and
/// translations, the same way the real app does — so widget tests see
/// exactly what users see.
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    // InkRipple: the default sparkle needs a shader the test renderer lacks.
    return pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: TailorTheme.light.copyWith(
          splashFactory: InkRipple.splashFactory,
        ),
        darkTheme: TailorTheme.dark.copyWith(
          splashFactory: InkRipple.splashFactory,
        ),
        themeMode: themeMode,
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: widget,
      ),
    );
  }
}
