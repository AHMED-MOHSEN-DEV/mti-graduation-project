import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/course_heading.dart';
import '../../manager/data/manager_models.dart';
import '../data/transcript_models.dart';
import '../data/transcript_pdf.dart';
import '../providers/transcript_providers.dart';

/// بيفتح كشف الدرجات كصفحة كاملة. [studentId] = null يعني كشف الطالب الحالي.
Future<void> openTranscript(BuildContext context, {String? studentId}) =>
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => TranscriptScreen(studentId: studentId),
      ),
    );

/// كشف الدرجات: الفصول بالترتيب ومواد كل فصل وتقديراتها والمعدلات، مع طباعة وحفظ PDF.
class TranscriptScreen extends ConsumerStatefulWidget {
  const TranscriptScreen({super.key, this.studentId});

  final String? studentId;

  @override
  ConsumerState<TranscriptScreen> createState() => _TranscriptScreenState();
}

class _TranscriptScreenState extends ConsumerState<TranscriptScreen> {
  bool _busy = false;

  Future<void> _export(Transcript t, {required bool print}) async {
    final l10n = context.l10n;
    final rtl = context.isArabic;
    final messenger = ScaffoldMessenger.of(context);
    final errorColor = Theme.of(context).colorScheme.error;
    final printer = ref.read(transcriptPrinterProvider);
    setState(() => _busy = true);
    try {
      final bytes = await buildTranscriptPdf(
        t,
        l10n: l10n,
        fonts: await TranscriptFonts.load(),
        rtl: rtl,
      );
      final name = 'transcript-${t.student.universityCode}.pdf';
      if (print) {
        await printer.printPdf(bytes, name: name);
      } else if (await printer.savePdf(bytes, name: name)) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.transcriptSaved)));
      }
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.transcriptPrintFailed),
          backgroundColor: errorColor,
        ),
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = transcriptProvider(widget.studentId);
    final value = ref.watch(provider);
    final transcript = value.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.transcriptTitle),
        actions: [
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            )
          else if (transcript != null) ...[
            IconButton(
              key: const Key('transcript-save'),
              tooltip: context.l10n.transcriptSavePdf,
              icon: const Icon(Icons.download_outlined),
              onPressed: () => _export(transcript, print: false),
            ),
            IconButton(
              key: const Key('transcript-print'),
              tooltip: context.l10n.transcriptPrint,
              icon: const Icon(Icons.print_outlined),
              onPressed: () => _export(transcript, print: true),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: AsyncValueView<Transcript>(
          value: value,
          onRetry: () => ref.invalidate(provider),
          loading: const SkeletonList(count: 4, itemHeight: 140),
          data: (t) => Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(
                key: const Key('transcript-list'),
                padding: const EdgeInsets.all(16),
                children: [
                  _StudentCard(t),
                  const SizedBox(height: 12),
                  if (t.isEmpty)
                    SizedBox(
                      height: 240,
                      child: EmptyView(
                        icon: Icons.grading_outlined,
                        title: context.l10n.transcriptEmpty,
                      ),
                    ),
                  for (final s in t.semesters) _SemesterCard(s),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StudentCard extends StatelessWidget {
  const _StudentCard(this.t);

  final Transcript t;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final s = t.student;
    final muted = theme.colorScheme.onSurfaceVariant;

    Widget field(String label, String value, {Key? key}) => SizedBox(
      width: 260,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: muted),
          ),
          Text(value, key: key, style: theme.textTheme.titleSmall),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            field(l10n.transcriptName, s.fullName),
            field(l10n.transcriptCode, s.universityCode),
            field(
              l10n.transcriptProgram,
              '${s.programName} (${s.programCode})',
            ),
            field(l10n.transcriptRegulation, s.regulationName),
            if (s.admissionYear != null)
              field(
                l10n.transcriptAdmission,
                semesterLabel(s.admissionYear!, s.admissionTerm ?? ''),
              ),
            if (s.status != null)
              field(
                l10n.transcriptStatus,
                studentStatuses[s.status] ?? s.status!,
              ),
            if (t.level != null)
              field(l10n.transcriptLevel, levelLabel(t.level!)),
            field(
              l10n.transcriptGpa,
              t.gpa?.toStringAsFixed(2) ?? '—',
              key: const Key('transcript-gpa'),
            ),
            field(
              l10n.transcriptEarned,
              l10n.transcriptEarnedOf(t.earnedCredits, s.programCredits),
            ),
          ],
        ),
      ),
    );
  }
}

class _SemesterCard extends StatelessWidget {
  const _SemesterCard(this.semester);

  final TranscriptSemester semester;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    String gpa(double? v) => v?.toStringAsFixed(2) ?? '—';

    return Card(
      key: Key('transcript-semester-${semester.semesterId}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              semesterLabel(semester.academicYear, semester.term),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            for (final c in semester.courses) _CourseRow(c),
            const Divider(height: 20),
            Wrap(
              spacing: 20,
              runSpacing: 4,
              children: [
                Text(
                  l10n.transcriptSemesterGpa(gpa(semester.semesterGpa)),
                  style: muted,
                ),
                Text(
                  l10n.transcriptCumulativeGpa(gpa(semester.cumulativeGpa)),
                  style: muted,
                ),
                Text(
                  l10n.transcriptSemesterCredits(
                    semester.earnedCredits,
                    semester.attemptedCredits,
                  ),
                  style: muted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseRow extends StatelessWidget {
  const _CourseRow(this.course);

  final TranscriptCourse course;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final grade = course.grade;
    final failed = grade == 'F' || grade == 'FW';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: CourseHeading(code: course.code, title: course.title),
          ),
          if (course.isImprovement)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Text(
                l10n.transcriptImprovement,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: UiStatus.inCart.color(context),
                ),
              ),
            ),
          SizedBox(
            width: 44,
            child: Text(
              '${course.credits}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          SizedBox(
            width: 72,
            child: Text(
              grade ?? l10n.transcriptInProgress,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: grade == null ? null : AppTheme.monoFontFamily,
                fontWeight: FontWeight.w600,
                color: failed
                    ? UiStatus.rejected.color(context)
                    : grade == null
                    ? UiStatus.pending.color(context)
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
