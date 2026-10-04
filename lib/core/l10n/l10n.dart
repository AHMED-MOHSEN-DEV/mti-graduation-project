import 'package:flutter/widgets.dart';

import '../../l10n/gen/app_localizations.dart';

export '../../l10n/gen/app_localizations.dart';

/// اللغة الحالية للتطبيق. بيحدّثها [LocaleController] عند تغيير اللغة.
/// الدوال اللي مفيهاش `BuildContext` (رسائل الرفض، التواريخ، أسماء الحالات) بتقرا منها.
Locale currentLocale = const Locale('ar');

/// نصوص اللغة الحالية من غير `BuildContext`. بنستخدمها في الدوال والـ models بس؛
/// في الـ widgets استخدم `context.l10n` عشان الشاشة تتحدث مع تغيير اللغة.
AppLocalizations get tr => lookupAppLocalizations(currentLocale);

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// اللغة الحالية (ar أو en).
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
}
