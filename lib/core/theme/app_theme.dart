import 'package:flutter/material.dart';

abstract final class AppTheme {
  /// أزرق MTI
  static const brandBlue = Color(0xFF2F5DAA);

  /// برتقالي MTI: للأزرار المهمة والتنبيهات
  static const brandOrange = Color(0xFFF07D1A);

  // الخطوط متضمنة في assets/fonts (مش بتتحمل من النت)
  static const fontFamily = 'IBM Plex Sans Arabic';
  static const monoFontFamily = 'IBM Plex Mono';

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: brandBlue,
      secondary: brandOrange,
      onSecondary: Colors.white,
      brightness: brightness,
    );

    return ThemeData(
      colorScheme: scheme,
      fontFamily: fontFamily,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// ستايل الأزرار المهمة (سجّل موادك، إرسال للمرشد): برتقالي MTI.
  static ButtonStyle primaryAction(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton.styleFrom(
      backgroundColor: scheme.secondary,
      foregroundColor: scheme.onSecondary,
      minimumSize: const Size(0, 48),
    );
  }
}
