import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/files/file_gateway.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/status_style.dart';
import '../../data/registration_export.dart';
import '../../providers/coordination_providers.dart';

enum _Format { xlsx, csv }

/// "تصدير المعتمد": التسجيل المعتمد نهائيًا في الفصل الحالي كملف Excel أو CSV، صف لكل مادة،
/// عشان يتبعت لسيرفر الجامعة الرئيسي (`admin_export_registrations`).
class ExportRegistrationsButton extends ConsumerStatefulWidget {
  const ExportRegistrationsButton({super.key});

  @override
  ConsumerState<ExportRegistrationsButton> createState() =>
      _ExportRegistrationsButtonState();
}

class _ExportRegistrationsButtonState
    extends ConsumerState<ExportRegistrationsButton> {
  bool _busy = false;

  Future<void> _export(_Format format) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final ok = UiStatus.available.color(context);
    final bad = Theme.of(context).colorScheme.error;
    final files = ref.read(fileGatewayProvider);
    void show(String message, [Color? color]) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), backgroundColor: color));

    setState(() => _busy = true);
    try {
      final rows = await ref
          .read(coordinationRepositoryProvider)
          .fetchRegistrationExport();
      if (rows.isEmpty) {
        show(l10n.noApprovedRegistrationsToExport);
      } else {
        final saved = switch (format) {
          _Format.xlsx => await files.saveBinaryFile(
            fileName: registrationExportFileName(rows, 'xlsx'),
            bytes: registrationExportXlsx(rows),
            mimeType:
                'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          ),
          _Format.csv => await files.saveTextFile(
            fileName: registrationExportFileName(rows, 'csv'),
            content: registrationExportCsv(rows),
          ),
        };
        final students = {for (final r in rows) r['student_code']}.length;
        if (saved) show(l10n.registrationsExported(students, rows.length), ok);
      }
    } catch (_) {
      show(l10n.exportFailedPleaseTryAgain, bad);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_busy) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return PopupMenuButton<_Format>(
      key: const Key('export-registrations'),
      tooltip: l10n.exportApprovedRegistrations,
      icon: const Icon(Icons.file_download_outlined),
      onSelected: _export,
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: false,
          child: Text(
            l10n.exportApprovedRegistrationsHelp,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        PopupMenuItem(
          key: const Key('export-registrations-xlsx'),
          value: _Format.xlsx,
          child: ListTile(
            leading: const Icon(Icons.table_chart_outlined),
            title: Text(l10n.exportAsExcel),
          ),
        ),
        PopupMenuItem(
          key: const Key('export-registrations-csv'),
          value: _Format.csv,
          child: ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.exportAsCsv),
          ),
        ),
      ],
    );
  }
}
