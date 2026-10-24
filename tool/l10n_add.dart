// بيضيف نصوص جديدة لملفي الترجمة مع بعض، وبعدها شغّل `flutter gen-l10n`.
//
//   dart run tool/l10n_add.dart strings.json
//
// strings.json: {"key": {"ar": "...", "en": "...", "meta": {...اختياري}}}
// - المفتاح الموجود بنفس النصين بيتساب، وبنص مختلف بيوقف الأداة (عشان ميتغيرش نص بالغلط)
//   إلا لو ضفت --replace.
// - الرسالة اللي فيها أكتر من placeholder بتتسجل في `@key` بترتيب ظهورها، لأن gen-l10n
//   بيرتب الـ parameters أبجديًا غير كده.
import 'dart:convert';
import 'dart:io';

final _placeholder = RegExp(r'\{(\w+)(?:,|\})');

List<String> _placeholders(String message) {
  final names = <String>[];
  for (final m in _placeholder.allMatches(message)) {
    if (!names.contains(m.group(1))) names.add(m.group(1)!);
  }
  return names;
}

void main(List<String> args) {
  final files = args.where((a) => !a.startsWith('--')).toList();
  final replace = args.contains('--replace');
  if (files.isEmpty) {
    stderr.writeln('usage: dart run tool/l10n_add.dart strings.json [--replace]');
    exit(64);
  }

  final arFile = File('lib/l10n/app_ar.arb');
  final enFile = File('lib/l10n/app_en.arb');
  final ar = jsonDecode(arFile.readAsStringSync()) as Map<String, dynamic>;
  final en = jsonDecode(enFile.readAsStringSync()) as Map<String, dynamic>;

  var added = 0;
  for (final path in files) {
    final fragment = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    for (final entry in fragment.entries) {
      final key = entry.key;
      final value = entry.value as Map<String, dynamic>;
      final arText = value['ar'] as String;
      final enText = value['en'] as String;

      final arNames = _placeholders(arText).toSet();
      final enNames = _placeholders(enText).toSet();
      if (arNames.length != enNames.length || !arNames.containsAll(enNames)) {
        stderr.writeln('$key: placeholders differ (ar $arNames, en $enNames)');
        exit(1);
      }

      if (ar.containsKey(key) && !replace) {
        if (ar[key] == arText && en[key] == enText) continue;
        stderr.writeln('$key already exists with a different text (use --replace)');
        exit(1);
      }

      ar[key] = arText;
      en[key] = enText;
      final meta = value['meta'];
      final names = _placeholders(arText);
      if (meta != null) {
        ar['@$key'] = meta;
      } else if (names.length >= 2) {
        ar['@$key'] = {
          'placeholders': {for (final n in names) n: <String, Object>{}},
        };
      } else {
        ar.remove('@$key');
      }
      added++;
    }
  }

  const encoder = JsonEncoder.withIndent('  ');
  arFile.writeAsStringSync('${encoder.convert(ar)}\n');
  enFile.writeAsStringSync('${encoder.convert(en)}\n');
  stdout.writeln('added or updated $added messages; now run: flutter gen-l10n');
}
