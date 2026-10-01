/// قراءة وكتابة CSV بسيطة (RFC 4180): علامات اقتباس، وفواصل وسطور جوه الخلية.
/// بتتعرف تلقائيًا على الفاصل `,` أو `;` أو Tab (Excel بالعربي غالبًا بيحفظ بـ `;`).
library;

/// الصفوف زي ما هي، من غير ما نفترض إن فيه header.
List<List<String>> parseCsv(String text) {
  final source = text.startsWith('\u{FEFF}') ? text.substring(1) : text;
  final delimiter = _detectDelimiter(source);
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var inQuotes = false;

  void endCell() {
    row.add(cell.toString());
    cell.clear();
  }

  void endRow() {
    endCell();
    // سطر فاضل خالص بنتجاهله
    if (row.length > 1 || row.first.trim().isNotEmpty) rows.add(row);
    row = <String>[];
  }

  for (var i = 0; i < source.length; i++) {
    final c = source[i];
    if (inQuotes) {
      if (c == '"') {
        if (i + 1 < source.length && source[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        cell.write(c);
      }
    } else if (c == '"' && cell.isEmpty) {
      inQuotes = true;
    } else if (c == delimiter) {
      endCell();
    } else if (c == '\n') {
      endRow();
    } else if (c == '\r') {
      if (i + 1 < source.length && source[i + 1] == '\n') i++;
      endRow();
    } else {
      cell.write(c);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) endRow();
  return rows;
}

String _detectDelimiter(String source) {
  // أول سطر بره علامات الاقتباس هو اللي بنحسب منه
  final counts = {',': 0, ';': 0, '\t': 0};
  var inQuotes = false;
  for (final c in source.split('')) {
    if (c == '"') inQuotes = !inQuotes;
    if (!inQuotes && (c == '\n' || c == '\r')) break;
    if (!inQuotes && counts.containsKey(c)) counts[c] = counts[c]! + 1;
  }
  final best = counts.entries.reduce((a, b) => b.value > a.value ? b : a);
  return best.value == 0 ? ',' : best.key;
}

/// الصف الأول header، وكل صف بعده map بأسماء الأعمدة (lowercase، من غير مسافات حوالين الاسم).
/// الأعمدة اللي ملهاش اسم بتتجاهل.
List<Map<String, String>> csvToMaps(List<List<String>> rows) {
  if (rows.isEmpty) return const [];
  final header = [for (final h in rows.first) h.trim().toLowerCase()];
  return [
    for (final row in rows.skip(1))
      {
        for (var i = 0; i < header.length; i++)
          if (header[i].isNotEmpty)
            header[i]: i < row.length ? _unescape(row[i].trim()) : '',
      },
  ];
}

/// عكس الحماية اللي بنعملها في [toCsv] للخلايا اللي بتبدأ بـ = + - @.
String _unescape(String value) =>
    value.length > 1 && value[0] == "'" && '=+-@'.contains(value[1])
        ? value.substring(1)
        : value;

String _escape(String value) {
  // خلية بتبدأ بـ = أو + أو - أو @ ممكن Excel يفسرها كمعادلة
  var v = value;
  if (v.isNotEmpty && '=+-@'.contains(v[0]) && double.tryParse(v) == null) {
    v = "'$v";
  }
  return v.contains(RegExp(r'[",\n\r;]')) ? '"${v.replaceAll('"', '""')}"' : v;
}

String toCsv(List<List<String>> rows) =>
    '${rows.map((r) => r.map(_escape).join(',')).join('\r\n')}\r\n';
