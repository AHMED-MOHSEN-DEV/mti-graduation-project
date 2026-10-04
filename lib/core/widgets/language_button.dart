import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../l10n/locale_controller.dart';

/// زرار تغيير اللغة (العربية / English). أسماء اللغات بتتكتب بلغتها هي دايمًا.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  static const _names = {'ar': 'العربية', 'en': 'English'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider);

    return PopupMenuButton<Locale>(
      key: const Key('language-button'),
      tooltip: context.l10n.language,
      icon: const Icon(Icons.translate),
      initialValue: current,
      onSelected: (locale) => ref.read(localeProvider.notifier).select(locale),
      itemBuilder: (context) => [
        for (final locale in LocaleController.supported)
          PopupMenuItem(
            key: Key('language-${locale.languageCode}'),
            value: locale,
            child: Row(
              children: [
                Icon(
                  locale == current ? Icons.check : null,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(_names[locale.languageCode]!),
              ],
            ),
          ),
      ],
    );
  }
}
