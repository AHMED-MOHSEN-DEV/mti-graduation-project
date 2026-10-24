import 'package:flutter/material.dart';

import '../../../../core/files/spreadsheet.dart';
import '../../../../core/l10n/l10n.dart';
import '../../data/import_file.dart';

/// الملف بعد ما اتقرا: الورقة المختارة وأي عمود يقابل أي حقل.
/// بيختار أول ورقة أعمدتها المطلوبة كاملة، ولو مفيش بيفتح المطابقة عشان المستخدم يحدد بنفسه.
class SheetSelection {
  SheetSelection(this.spec, this.sheets) {
    final fits = sheets.indexWhere(
        (s) => missingFields(spec, autoMapColumns(spec, _headersOf(s))).isEmpty);
    _select(fits < 0 ? 0 : fits);
  }

  final ImportSpec spec;
  final List<SheetData> sheets;

  int sheet = 0;
  Map<String, int> mapping = {};
  bool showMapping = false;

  static List<String> _headersOf(SheetData s) =>
      s.rows.isEmpty ? const [] : s.rows.first;

  List<String> get headers => _headersOf(sheets[sheet]);

  void _select(int index) {
    sheet = index;
    mapping = autoMapColumns(spec, headers);
    if (missingFields(spec, mapping).isNotEmpty) showMapping = true;
  }

  void selectSheet(int index) => _select(index);

  /// [column] = null أو -1 يعني الحقل مش موجود في الملف.
  void setColumn(String field, int? column) {
    mapping = {...mapping}..remove(field);
    if (column != null && column >= 0) mapping[field] = column;
  }

  ParsedImport get parsed =>
      parseTableWithSpec(spec, sheets[sheet].rows, mapping: mapping);
}

/// اختيار الورقة (لو أكتر من واحدة) ومطابقة الأعمدة.
class SheetOptions extends StatelessWidget {
  const SheetOptions({
    super.key,
    required this.selection,
    required this.onChanged,
    this.enabled = true,
  });

  final SheetSelection selection;
  final VoidCallback onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final s = selection;
    final headers = s.headers;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';

    String columnLabel(int i) =>
        headers[i].isEmpty ? context.l10n.importColumnN(i + 1) : headers[i];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (s.sheets.length > 1) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            key: const Key('import-sheet'),
            initialValue: s.sheet,
            isExpanded: true,
            decoration: InputDecoration(labelText: context.l10n.importSheet),
            items: [
              for (var i = 0; i < s.sheets.length; i++)
                DropdownMenuItem(
                  value: i,
                  child: Text(context.l10n.importSheetRows(
                      s.sheets[i].name, s.sheets[i].rows.isEmpty ? 0 : s.sheets[i].rows.length - 1)),
                ),
            ],
            onChanged: enabled
                ? (i) {
                    if (i == null) return;
                    s.selectSheet(i);
                    onChanged();
                  }
                : null,
          ),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('import-mapping-toggle'),
            onPressed: enabled
                ? () {
                    s.showMapping = !s.showMapping;
                    onChanged();
                  }
                : null,
            icon: const Icon(Icons.tune),
            label: Text(s.showMapping
                ? context.l10n.importHideColumns
                : context.l10n.importMatchColumns),
          ),
        ),
        if (s.showMapping)
          KeyedSubtree(
            key: ValueKey('mapping-${s.sheet}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.l10n.importMatchHelp, style: muted),
                for (final field in specFields(s.spec))
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: DropdownButtonFormField<int>(
                      key: Key('import-map-$field'),
                      initialValue: s.mapping[field] ?? -1,
                      isExpanded: true,
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: [field, if (arabic) fieldArabicHint(s.spec, field)]
                                .whereType<String>()
                                .join(' · ') +
                            (s.spec.required.contains(field) ? ' *' : ''),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: -1,
                          child: Text(context.l10n.importColumnNone, style: muted),
                        ),
                        for (var i = 0; i < headers.length; i++)
                          DropdownMenuItem(value: i, child: Text(columnLabel(i))),
                      ],
                      onChanged: enabled
                          ? (i) {
                              s.setColumn(field, i);
                              onChanged();
                            }
                          : null,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
