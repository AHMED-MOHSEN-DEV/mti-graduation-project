import '../l10n/l10n.dart';
import 'csv.dart';
import 'file_gateway.dart';
import 'xlsx.dart';

export 'xlsx.dart' show SheetData;

/// الامتدادات اللي شاشات الاستيراد بتقبلها.
const spreadsheetExtensions = ['xlsx', 'csv', 'txt'];

const xlsxMimeType =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

/// الملف مش جدول نقدر نقراه، والرسالة جاهزة للعرض.
class SpreadsheetException implements Exception {
  const SpreadsheetException(this.message);

  final String message;
}

/// أوراق الملف: Excel ممكن يبقى فيه أكتر من ورقة، و CSV ورقة واحدة باسم الملف.
List<SheetData> readSheets(PickedTextFile file) {
  final name = file.name.toLowerCase();
  if (name.endsWith('.xls')) throw SpreadsheetException(tr.importXlsOld);
  if (name.endsWith('.xlsx')) {
    final bytes = file.bytes;
    if (bytes == null) throw SpreadsheetException(tr.importXlsxInvalid);
    final List<SheetData> sheets;
    try {
      sheets = readXlsx(bytes);
    } catch (_) {
      // zip تالف أو XML مكسور
      throw SpreadsheetException(tr.importXlsxInvalid);
    }
    if (sheets.isEmpty) throw SpreadsheetException(tr.csvEmpty);
    return sheets;
  }
  return [SheetData(file.name, parseCsv(file.content))];
}
