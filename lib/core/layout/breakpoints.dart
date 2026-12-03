import 'package:flutter/widgets.dart';

/// أحجام الشاشة المدعومة. ده المكان الوحيد اللي بيقرا عرض الشاشة؛
/// أي شاشة تستخدم `context.screenSize` أو `AdaptiveScaffold` بدل ما تحسب بنفسها.
enum ScreenSize { mobile, tablet, desktop }

abstract final class Breakpoints {
  /// أقل من كده = موبايل
  static const double mobileMax = 600;

  /// لحد كده = تابلت، وأكبر منه = ديسكتوب
  static const double tabletMax = 1024;

  /// أقصى عرض للمحتوى على الشاشات الكبيرة
  static const double maxContentWidth = 1440;

  static ScreenSize fromWidth(double width) {
    if (width < mobileMax) return ScreenSize.mobile;
    if (width <= tabletMax) return ScreenSize.tablet;
    return ScreenSize.desktop;
  }
}

extension ScreenSizeContext on BuildContext {
  ScreenSize get screenSize =>
      Breakpoints.fromWidth(MediaQuery.sizeOf(this).width);

  bool get isMobile => screenSize == ScreenSize.mobile;
  bool get isDesktop => screenSize == ScreenSize.desktop;
}
