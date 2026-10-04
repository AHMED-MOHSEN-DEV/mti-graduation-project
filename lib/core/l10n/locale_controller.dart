import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n.dart';

/// لغة التطبيق (العربية أو الإنجليزية). الاختيار بيتحفظ على الجهاز ويرجع في المرة الجاية.
/// العربية هي الافتراضية، وأي فشل في قراءة أو حفظ الاختيار مبيعطلش التطبيق.
class LocaleController extends Notifier<Locale> {
  static const _prefsKey = 'app_locale';
  static const supported = [Locale('ar'), Locale('en')];

  @override
  Locale build() {
    currentLocale = const Locale('ar');
    _restore();
    return const Locale('ar');
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_prefsKey);
      final saved = supported.where((l) => l.languageCode == code).firstOrNull;
      if (saved != null && saved != state) {
        currentLocale = saved;
        state = saved;
      }
    } catch (_) {
      // من غير تخزين على الجهاز بنفضل على العربية
    }
  }

  Future<void> select(Locale locale) async {
    if (!supported.contains(locale)) return;
    currentLocale = locale;
    state = locale;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, locale.languageCode);
    } catch (_) {
      // الاختيار شغال في الجلسة دي حتى لو متحفظش
    }
  }
}

final localeProvider =
    NotifierProvider<LocaleController, Locale>(LocaleController.new);
