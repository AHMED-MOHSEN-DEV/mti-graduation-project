import 'package:flutter/material.dart';

import 'brand.dart';

/// ثيم التطبيق كله من هوية "دفتر" (`brand.dart`): ألوان مكتوبة بإيدينا (مش متولدة من لون واحد)،
/// وكل المكونات بالركن المقصوص وسطور رفيعة من غير ظلال.
abstract final class AppTheme {
  static const fontFamily = Brand.fontFamily;
  static const monoFontFamily = Brand.monoFontFamily;

  static ThemeData light() => _build(BrandPalette.light, _lightScheme);
  static ThemeData dark() => _build(BrandPalette.dark, _darkScheme);

  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF1B3A6B),
    onPrimary: Color(0xFFF4EEDF),
    primaryContainer: Color(0xFFDCE4F2),
    onPrimaryContainer: Color(0xFF10264A),
    secondary: Color(0xFFE0701A),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFF9E1CB),
    onSecondaryContainer: Color(0xFF4A2200),
    tertiary: Color(0xFF2D6B66),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFD2E9E5),
    onTertiaryContainer: Color(0xFF0B3A36),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF8DAD5),
    onErrorContainer: Color(0xFF5C0E09),
    surface: Color(0xFFF5F0E4),
    onSurface: Color(0xFF1F1B14),
    onSurfaceVariant: Color(0xFF5E5746),
    surfaceDim: Color(0xFFE5DDCA),
    surfaceBright: Color(0xFFFFFCF4),
    surfaceContainerLowest: Color(0xFFFFFCF4),
    surfaceContainerLow: Color(0xFFFAF6EC),
    surfaceContainer: Color(0xFFF1EBDD),
    surfaceContainerHigh: Color(0xFFEDE6D6),
    surfaceContainerHighest: Color(0xFFE6DECB),
    outline: Color(0xFF978C74),
    outlineVariant: Color(0xFFD9CEB6),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF1E2A40),
    onInverseSurface: Color(0xFFF4EEDF),
    inversePrimary: Color(0xFF9DB8EE),
    surfaceTint: Color(0x00000000),
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF9DB8EE),
    onPrimary: Color(0xFF0F2347),
    primaryContainer: Color(0xFF233F6E),
    onPrimaryContainer: Color(0xFFDCE6FA),
    secondary: Color(0xFFFF9442),
    onSecondary: Color(0xFF2A1300),
    secondaryContainer: Color(0xFF5A2D07),
    onSecondaryContainer: Color(0xFFFFDCC2),
    tertiary: Color(0xFF8FD0C8),
    onTertiary: Color(0xFF00332F),
    tertiaryContainer: Color(0xFF154C47),
    onTertiaryContainer: Color(0xFFC9EEE9),
    error: Color(0xFFF2A39B),
    onError: Color(0xFF5C0E09),
    errorContainer: Color(0xFF8C1D18),
    onErrorContainer: Color(0xFFFFDAD5),
    surface: Color(0xFF111A2B),
    onSurface: Color(0xFFEDE5D2),
    onSurfaceVariant: Color(0xFFB8AF9C),
    surfaceDim: Color(0xFF0D1522),
    surfaceBright: Color(0xFF25324B),
    surfaceContainerLowest: Color(0xFF182338),
    surfaceContainerLow: Color(0xFF141E31),
    surfaceContainer: Color(0xFF1A2539),
    surfaceContainerHigh: Color(0xFF1E2A40),
    surfaceContainerHighest: Color(0xFF25324B),
    outline: Color(0xFF7D7563),
    outlineVariant: Color(0xFF2C3A55),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFEDE5D2),
    onInverseSurface: Color(0xFF1F1B14),
    inversePrimary: Color(0xFF1B3A6B),
    surfaceTint: Color(0x00000000),
  );

  static ThemeData _build(BrandPalette brand, ColorScheme scheme) {
    final base = ThemeData(
      brightness: scheme.brightness,
      fontFamily: fontFamily,
    );
    final t = base.textTheme;
    final text = t
        .copyWith(
          headlineSmall: t.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
          titleLarge: t.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
            height: 1.3,
          ),
          titleMedium: t.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
          titleSmall: t.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
          labelLarge: t.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
          labelSmall: t.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
          bodyMedium: t.bodyMedium?.copyWith(height: 1.5),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final card = Brand.shape(side: BorderSide(color: brand.hairline));
    final control = Brand.shape(size: Brand.cutSmall + 3);
    final small = Brand.shape(size: Brand.cutSmall);
    final dialog = Brand.shape(size: Brand.cutLarge);

    // الحقول زي سطور الاستمارة: ورق غاطس وخط تحت بيتلون بالحبر وقت الكتابة
    UnderlineInputBorder line(Color color, [double width = 1]) =>
        UnderlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: text,
      extensions: [brand],
      scaffoldBackgroundColor: brand.paper,
      canvasColor: brand.paper,
      visualDensity: VisualDensity.standard,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: brand.paper,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: Brand.space5,
        titleTextStyle: text.titleLarge?.copyWith(color: brand.ink),
        shape: Border(bottom: BorderSide(color: brand.hairline)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brand.paperSunken.withValues(alpha: 0.7),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: line(brand.hairline),
        enabledBorder: line(scheme.outline.withValues(alpha: 0.6)),
        focusedBorder: line(brand.ink, 2.2),
        errorBorder: line(scheme.error),
        focusedErrorBorder: line(scheme.error, 2.2),
        disabledBorder: line(brand.hairline),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (s) => TextStyle(
            color: s.contains(WidgetState.error)
                ? scheme.error
                : s.contains(WidgetState.focused)
                ? brand.ink
                : brand.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: brand.paperRaised,
        surfaceTintColor: Colors.transparent,
        shape: card,
        clipBehavior: Clip.antiAlias,
      ),
      listTileTheme: ListTileThemeData(
        shape: small,
        selectedColor: brand.ink,
        selectedTileColor: brand.ink.withValues(alpha: 0.08),
        iconColor: brand.muted,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brand.ink,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: control,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: brand.ink,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape: control,
          side: BorderSide(color: brand.ink.withValues(alpha: 0.55)),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: brand.ink, shape: small),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(shape: small),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: brand.seal,
        foregroundColor: brand.onSeal,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: Brand.shape(size: Brand.cutLarge),
      ),
      chipTheme: ChipThemeData(
        shape: small,
        side: BorderSide(color: brand.hairline),
        backgroundColor: brand.paperRaised,
        selectedColor: brand.ink.withValues(alpha: 0.12),
        checkmarkColor: brand.ink,
        labelStyle: text.labelMedium,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(small),
          visualDensity: VisualDensity.comfortable,
          side: WidgetStatePropertyAll(BorderSide(color: brand.hairline)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? brand.ink
                : brand.paperRaised,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.selected) ? scheme.onPrimary : brand.ink,
          ),
          iconColor: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.selected) ? scheme.onPrimary : brand.ink,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: dialog,
        backgroundColor: brand.paperRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: text.titleLarge?.copyWith(color: brand.ink),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: brand.paperRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: Border(top: BorderSide(color: brand.seal, width: 3)),
        dragHandleColor: brand.hairline,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: brand.paperRaised,
        surfaceTintColor: Colors.transparent,
        shape: Brand.shape(side: BorderSide(color: brand.hairline)),
        elevation: 2,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(brand.paperRaised),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(
            Brand.shape(side: BorderSide(color: brand.hairline)),
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: brand.seal,
        indicatorShape: small,
        selectedIconTheme: IconThemeData(color: brand.onSeal),
        unselectedIconTheme: IconThemeData(
          color: brand.onInk.withValues(alpha: 0.72),
        ),
        selectedLabelTextStyle: text.labelLarge?.copyWith(
          color: brand.onInk,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: text.labelLarge?.copyWith(
          color: brand.onInk.withValues(alpha: 0.72),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: brand.paperRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: brand.ink,
        indicatorShape: small,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? scheme.onPrimary
                : brand.muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelMedium?.copyWith(
            color: s.contains(WidgetState.selected) ? brand.ink : brand.muted,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: brand.seal,
        textColor: brand.onSeal,
      ),
      dividerTheme: DividerThemeData(
        color: brand.hairline,
        space: 1,
        thickness: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: brand.seal,
        linearTrackColor: brand.paperSunken,
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 400),
        decoration: ShapeDecoration(color: brand.inkDeep, shape: small),
        textStyle: text.bodySmall?.copyWith(color: brand.onInk),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brand.inkDeep,
        contentTextStyle: text.bodyMedium?.copyWith(color: brand.onInk),
        actionTextColor: brand.seal,
        shape: Brand.shape(),
        elevation: 0,
      ),
      checkboxTheme: CheckboxThemeData(
        shape: Brand.facet(size: 3),
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? brand.ink : null,
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? brand.ink : null,
        ),
      ),
    );
  }

  /// الأزرار المهمة (سجّل موادك، إرسال للمرشد، إنشاء): بلون الختم.
  static ButtonStyle primaryAction(BuildContext context) =>
      FilledButton.styleFrom(
        backgroundColor: context.brand.seal,
        foregroundColor: context.brand.onSeal,
        minimumSize: const Size(0, 48),
      );
}
