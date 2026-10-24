import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../manager/data/manager_models.dart';
import 'transcript_models.dart';

/// خطوط التطبيق نفسها جوه الـ PDF، عشان العربي يتكتب ويتوصل صح.
class TranscriptFonts {
  const TranscriptFonts({required this.regular, required this.bold, required this.mono});

  final pw.Font regular;
  final pw.Font bold;
  final pw.Font mono;

  static Future<TranscriptFonts> load() async {
    Future<pw.Font> font(String file) async =>
        pw.Font.ttf(await rootBundle.load('assets/fonts/$file'));
    return TranscriptFonts(
      regular: await font('IBMPlexSansArabic-Regular.ttf'),
      bold: await font('IBMPlexSansArabic-Bold.ttf'),
      mono: await font('IBMPlexMono-Regular.ttf'),
    );
  }
}

const _blue = PdfColor.fromInt(0xFF2F5DAA);
const _muted = PdfColor.fromInt(0xFF5F6368);
const _line = PdfColor.fromInt(0xFFD0D5DD);
const _headerFill = PdfColor.fromInt(0xFFEEF2F9);

String _gpa(double? v) => v == null ? '—' : v.toStringAsFixed(2);

final _arabicText = RegExp(r'[؀-ۿ]');

/// كشف الدرجات كملف PDF (A4) بلغة التطبيق الحالية: بيانات الطالب، ثم كل فصل بمواده
/// وتقديراتها ومعدله الفصلي والتراكمي، وفي الآخر الإجمالي.
Future<Uint8List> buildTranscriptPdf(
  Transcript t, {
  required AppLocalizations l10n,
  required TranscriptFonts fonts,
  required bool rtl,
  DateTime? issuedOn,
}) async {
  final direction = rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr;
  final s = t.student;
  final issued = issuedOn ?? DateTime.now();

  pw.TextStyle style({double size = 9, bool bold = false, PdfColor? color}) => pw.TextStyle(
        font: bold ? fonts.bold : fonts.regular,
        fontSize: size,
        color: color,
      );
  final codeStyle = pw.TextStyle(font: fonts.mono, fontSize: 8.5, color: _muted);

  // البيانات نفسها (اسم الطالب مثلًا) ممكن تبقى عربي جوه صفحة إنجليزي، فاتجاهها حسب محتواها.
  pw.TextDirection dirOf(String text) =>
      _arabicText.hasMatch(text) ? pw.TextDirection.rtl : pw.TextDirection.ltr;

  pw.Widget info(String label, String value) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(width: 95, child: pw.Text(label, style: style(color: _muted))),
            pw.Expanded(
              child: pw.Text(value, style: style(bold: true), textDirection: dirOf(value)),
            ),
          ],
        ),
      );

  pw.Widget cell(String text, {pw.TextStyle? textStyle, pw.Alignment? align}) => pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3.5),
        alignment: align ?? (rtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft),
        child: pw.Text(text, style: textStyle ?? style(), textDirection: dirOf(text)),
      );

  // الجدول مبيقلبش الأعمدة لوحده في RTL، فبنرتبها إحنا: الكود يمين في العربي وشمال في الإنجليزي.
  List<T> ordered<T>(List<T> cells) => rtl ? cells.reversed.toList() : cells;
  const widths = <pw.TableColumnWidth>[
    pw.FixedColumnWidth(62),
    pw.FlexColumnWidth(),
    pw.FixedColumnWidth(42),
    pw.FixedColumnWidth(64),
    pw.FixedColumnWidth(42),
  ];

  pw.Widget semesterBlock(TranscriptSemester sem) {
    final header = [
      cell(l10n.transcriptCourseCode, textStyle: style(bold: true)),
      cell(l10n.transcriptCourseTitle, textStyle: style(bold: true)),
      cell(l10n.transcriptCredits, textStyle: style(bold: true), align: pw.Alignment.center),
      cell(l10n.transcriptGrade, textStyle: style(bold: true), align: pw.Alignment.center),
      cell(l10n.transcriptPoints, textStyle: style(bold: true), align: pw.Alignment.center),
    ];
    final rows = [
      for (final c in sem.courses)
        [
          cell(c.code, textStyle: codeStyle),
          cell(c.isImprovement ? '${c.title} · ${l10n.transcriptImprovement}' : c.title),
          cell('${c.credits}', align: pw.Alignment.center),
          cell(c.grade ?? l10n.transcriptInProgress,
              textStyle: style(bold: c.grade != null), align: pw.Alignment.center),
          cell(c.countsInGpa && c.points != null ? c.points!.toStringAsFixed(2) : '—',
              align: pw.Alignment.center),
        ],
    ];

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.SizedBox(height: 10),
        pw.Text(semesterLabel(sem.academicYear, sem.term), style: style(size: 10.5, bold: true, color: _blue)),
        pw.SizedBox(height: 4),
        pw.Table(
          border: pw.TableBorder.all(color: _line, width: 0.6),
          columnWidths: {
            for (final (i, w) in ordered(widths).indexed) i: w,
          },
          children: [
            pw.TableRow(
                decoration: const pw.BoxDecoration(color: _headerFill),
                children: ordered(header)),
            for (final r in rows) pw.TableRow(children: ordered(r)),
          ],
        ),
        pw.SizedBox(height: 3),
        pw.Wrap(
          spacing: 18,
          children: [
            pw.Text(l10n.transcriptSemesterGpa(_gpa(sem.semesterGpa)), style: style(size: 8.5)),
            pw.Text(l10n.transcriptCumulativeGpa(_gpa(sem.cumulativeGpa)), style: style(size: 8.5)),
            pw.Text(l10n.transcriptSemesterCredits(sem.earnedCredits, sem.attemptedCredits),
                style: style(size: 8.5)),
          ],
        ),
      ],
    );
  }

  final doc = pw.Document(title: '${l10n.transcriptTitle} - ${s.universityCode}');
  doc.addPage(
    pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 32, 36, 36),
        textDirection: direction,
        theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold),
      ),
      header: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(l10n.transcriptUniversity, style: style(size: 9, color: _muted)),
                    pw.Text(l10n.transcriptTitle, style: style(size: 16, bold: true, color: _blue)),
                  ],
                ),
              ),
              pw.Text(l10n.transcriptIssued('${issued.day}/${issued.month}/${issued.year}'), style: style(size: 8.5, color: _muted)),
            ],
          ),
          pw.Divider(color: _blue, thickness: 1.2),
        ],
      ),
      footer: (context) => pw.Column(
        children: [
          pw.Divider(color: _line, thickness: 0.6),
          pw.Row(
            children: [
              pw.Expanded(child: pw.Text(l10n.transcriptDisclaimer, style: style(size: 7.5, color: _muted))),
              pw.Text(l10n.transcriptPage(context.pageNumber, context.pagesCount),
                  style: style(size: 7.5, color: _muted)),
            ],
          ),
        ],
      ),
      build: (context) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(border: pw.Border.all(color: _line, width: 0.8)),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(children: [
                  info(l10n.transcriptName, s.fullName),
                  info(l10n.transcriptCode, s.universityCode),
                  info(l10n.transcriptProgram, '${s.programName} (${s.programCode})'),
                  info(l10n.transcriptRegulation, s.regulationName),
                ]),
              ),
              pw.SizedBox(width: 16),
              pw.Expanded(
                child: pw.Column(children: [
                  if (s.admissionYear != null)
                    info(l10n.transcriptAdmission, semesterLabel(s.admissionYear!, s.admissionTerm ?? '')),
                  if (s.status != null)
                    info(l10n.transcriptStatus, studentStatuses[s.status] ?? s.status!),
                  if (t.level != null) info(l10n.transcriptLevel, levelLabel(t.level!)),
                  info(l10n.transcriptGpa, _gpa(t.gpa)),
                  info(l10n.transcriptEarned,
                      l10n.transcriptEarnedOf(t.earnedCredits, s.programCredits)),
                ]),
              ),
            ],
          ),
        ),
        if (t.isEmpty)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 24),
            child: pw.Center(child: pw.Text(l10n.transcriptEmpty, style: style(size: 11, color: _muted))),
          ),
        for (final sem in t.semesters) semesterBlock(sem),
      ],
    ),
  );
  return doc.save();
}
