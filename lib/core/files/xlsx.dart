/// قراءة وكتابة ملفات Excel (.xlsx) من غير مكتبة خارجية: الملف zip فيه XML.
/// القراءة بترجع الخلايا كنصوص بنفس شكل CSV، عشان الاستيراد يمشي بنفس الطريق.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// ورقة واحدة: اسمها وصفوفها (من غير افتراض إن فيه header).
class SheetData {
  const SheetData(this.name, this.rows);

  final String name;
  final List<List<String>> rows;
}

/// الملف مش xlsx صالح (أو تالف).
class XlsxFormatException implements Exception {
  const XlsxFormatException(this.message);

  final String message;

  @override
  String toString() => 'XlsxFormatException: $message';
}

/// كل أوراق الملف بالترتيب، والخلايا كنصوص.
/// الأرقام الصحيحة بتتكتب من غير `.0` (Excel بيخزن 3 كـ 3.0، والكود الجامعي كرقم).
List<SheetData> readXlsx(Uint8List bytes) {
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw const XlsxFormatException('not a zip file');
  }

  String? read(String path) {
    final file = archive.findFile(path);
    if (file == null) return null;
    return utf8.decode(file.content as List<int>, allowMalformed: true);
  }

  final workbookXml = read('xl/workbook.xml');
  if (workbookXml == null) throw const XlsxFormatException('no workbook');

  // الـ sheet بيوصل لملفه عن طريق relationship id
  final targets = <String, String>{};
  final relsXml = read('xl/_rels/workbook.xml.rels');
  if (relsXml != null) {
    for (final rel in XmlDocument.parse(relsXml).findAllElements('Relationship')) {
      final id = rel.getAttribute('Id');
      var target = rel.getAttribute('Target');
      if (id == null || target == null) continue;
      if (target.startsWith('/')) {
        target = target.substring(1);
      } else if (!target.startsWith('xl/')) {
        target = 'xl/$target';
      }
      targets[id] = target;
    }
  }

  final shared = <String>[];
  final sharedXml = read('xl/sharedStrings.xml');
  if (sharedXml != null) {
    for (final si in XmlDocument.parse(sharedXml).findAllElements('si')) {
      // النص ممكن يبقى مقسوم على runs بتنسيقات مختلفة
      shared.add(si.findAllElements('t').map((t) => t.innerText).join());
    }
  }

  final sheets = <SheetData>[];
  var index = 0;
  for (final sheet in XmlDocument.parse(workbookXml).findAllElements('sheet')) {
    index++;
    final name = sheet.getAttribute('name') ?? 'Sheet$index';
    final relId = sheet.getAttribute('r:id') ??
        sheet.attributes
            .where((a) => a.name.local == 'id')
            .map((a) => a.value)
            .firstOrNull;
    final path = targets[relId] ?? 'xl/worksheets/sheet$index.xml';
    final xml = read(path);
    if (xml == null) continue;
    sheets.add(SheetData(name, _readSheet(xml, shared)));
  }
  return sheets;
}

List<List<String>> _readSheet(String xml, List<String> shared) {
  final rows = <List<String>>[];
  for (final row in XmlDocument.parse(xml).findAllElements('row')) {
    final cells = <int, String>{};
    var next = 0;
    for (final c in row.findElements('c')) {
      final ref = c.getAttribute('r');
      final col = ref == null ? next : _columnIndex(ref);
      next = col + 1;
      final type = c.getAttribute('t');
      final v = c.getElement('v')?.innerText;
      final String value;
      switch (type) {
        case 's':
          final i = int.tryParse(v ?? '');
          value = i != null && i < shared.length ? shared[i] : '';
        case 'inlineStr':
          value = c.findAllElements('t').map((t) => t.innerText).join();
        case 'b':
          value = v == '1' ? 'true' : 'false';
        case 'str' || 'e':
          value = v ?? '';
        default:
          value = _number(v);
      }
      cells[col] = value.trim();
    }
    if (cells.isEmpty) continue;
    final width = cells.keys.reduce((a, b) => a > b ? a : b) + 1;
    final values = [for (var i = 0; i < width; i++) cells[i] ?? ''];
    if (values.every((v) => v.isEmpty)) continue;
    rows.add(values);
  }
  return rows;
}

/// "AB12" → 27
int _columnIndex(String ref) {
  var n = 0;
  for (final code in ref.codeUnits) {
    if (code < 65 || code > 90) break;
    n = n * 26 + (code - 64);
  }
  return n - 1;
}

String _number(String? v) {
  if (v == null || v.isEmpty) return '';
  final d = double.tryParse(v);
  if (d == null) return v;
  if (d == d.roundToDouble() && d.abs() < 1e15) return d.toInt().toString();
  return d.toString();
}

/// ملف xlsx بورقة واحدة وكل الخلايا نصوص (للنماذج والتصدير).
/// [rtl] بيعرض الورقة من اليمين للشمال في Excel.
Uint8List writeXlsx(List<List<String>> rows, {String sheetName = 'Sheet1', bool rtl = false}) {
  String esc(String s) => const HtmlEscape(HtmlEscapeMode.element).convert(s);
  String col(int i) {
    var n = i + 1;
    final b = StringBuffer();
    while (n > 0) {
      final r = (n - 1) % 26;
      b.write(String.fromCharCode(65 + r));
      n = (n - 1) ~/ 26;
    }
    return b.toString().split('').reversed.join();
  }

  final sheet = StringBuffer()
    ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
    ..write('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">')
    ..write('<sheetViews><sheetView workbookViewId="0"${rtl ? ' rightToLeft="1"' : ''}/></sheetViews>')
    ..write('<sheetData>');
  for (var r = 0; r < rows.length; r++) {
    sheet.write('<row r="${r + 1}">');
    for (var c = 0; c < rows[r].length; c++) {
      final value = rows[r][c];
      if (value.isEmpty) continue;
      sheet.write('<c r="${col(c)}${r + 1}" t="inlineStr"${r == 0 ? ' s="1"' : ''}>'
          '<is><t xml:space="preserve">${esc(value)}</t></is></c>');
    }
    sheet.write('</row>');
  }
  sheet.write('</sheetData></worksheet>');

  const contentTypes = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
      '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
      '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
      '</Types>';
  const rootRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
      '</Relationships>';
  final workbook = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
      '<sheets><sheet name="${esc(sheetName)}" sheetId="1" r:id="rId1"/></sheets></workbook>';
  const workbookRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
      '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
      '</Relationships>';
  // style 1 = عنوان الأعمدة بخط عريض
  const styles = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font>'
      '<font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
      '<fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills>'
      '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
      '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
      '<cellXfs count="2"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
      '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/></cellXfs>'
      '</styleSheet>';

  ArchiveFile file(String name, String content) {
    final data = utf8.encode(content);
    return ArchiveFile(name, data.length, data);
  }

  final archive = Archive()
    ..addFile(file('[Content_Types].xml', contentTypes))
    ..addFile(file('_rels/.rels', rootRels))
    ..addFile(file('xl/workbook.xml', workbook))
    ..addFile(file('xl/_rels/workbook.xml.rels', workbookRels))
    ..addFile(file('xl/styles.xml', styles))
    ..addFile(file('xl/worksheets/sheet1.xml', sheet.toString()));
  return Uint8List.fromList(ZipEncoder().encode(archive));
}
