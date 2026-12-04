import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../coordination/data/coordination_models.dart';
import '../../../courses/data/offered_section.dart';
import '../../../manager/data/catalog_models.dart';
import '../../../manager/presentation/widgets/course_picker_dialog.dart';
import '../../data/semester_models.dart';
import '../../providers/operations_providers.dart';
import 'section_form_dialog.dart';

/// تعديل ميعاد واحد من الجدول الأسبوعي: المادة واليوم والوقت والنوع والقاعة والمحاضر.
/// الداتابيز (`admin_edit_meeting`) بترفض تعارض القاعة والمدرس، وبتحذّر من التداخل في المجموعة
/// والمحاضر المشغول والطلاب اللي هيتعارض عندهم؛ التحذيرات بتظهر هنا والحفظ بعدها بـ "احفظ برضه".
/// "تعديل الشعبة كلها" بيفتح [showSectionFormDialog].
Future<bool> showMeetingEditDialog(
  BuildContext context, {
  required int semesterId,
  required StaffSection section,
  required Meeting meeting,
  List<StaffSection> shared = const [],
}) async {
  // الشعبة المربوطة بتمشي ورا أصلها: التعديل هناك
  if (section.isLinked) {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.editMeetingTitle),
        content: Text(
          context.l10n.rejectLinkedSection,
          key: const Key('linked-section-note'),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.close),
          ),
        ],
      ),
    );
    return false;
  }
  final result = await showDialog<Object>(
    context: context,
    builder: (context) => MeetingEditDialog(
      section: section,
      meeting: meeting,
      shared: shared,
    ),
  );
  if (result == MeetingEditDialog.wholeSection && context.mounted) {
    return showSectionFormDialog(
      context,
      semesterId: semesterId,
      section: section,
    );
  }
  return result == true;
}

class MeetingEditDialog extends ConsumerStatefulWidget {
  const MeetingEditDialog({
    super.key,
    required this.section,
    required this.meeting,
    this.shared = const [],
  });

  /// القيمة اللي الحوار بيرجعها لما يختار "تعديل الشعبة كلها".
  static const wholeSection = 'section';

  final StaffSection section;
  final Meeting meeting;

  /// نفس المحاضرة في شعب المجموعات التانية (محاضرة مشتركة)، وبتتعدل معاها.
  final List<StaffSection> shared;

  @override
  ConsumerState<MeetingEditDialog> createState() => _MeetingEditDialogState();
}

class _MeetingEditDialogState extends ConsumerState<MeetingEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late int _day = widget.meeting.day;
  late String _kind = widget.meeting.kind;
  late final _start = TextEditingController(text: widget.meeting.start);
  late final _end = TextEditingController(text: widget.meeting.end);
  late final _room = TextEditingController(text: widget.meeting.room ?? '');
  late final _staff = TextEditingController(text: widget.meeting.staff ?? '');
  CourseInfo? _course;

  /// تحذيرات آخر محاولة حفظ؛ لو موجودة الحفظ الجاي بيبقى "احفظ برضه".
  List<MeetingWarning> _warnings = const [];

  /// المواد اللي واخدة القاعة أو المدرس (مع رفض room_conflict / instructor_conflict).
  List<String> _takenBy = const [];

  @override
  void initState() {
    super.initState();
    for (final c in [_start, _end, _room, _staff]) {
      c.addListener(_edited);
    }
  }

  @override
  void dispose() {
    for (final c in [_start, _end, _room, _staff]) {
      c.dispose();
    }
    super.dispose();
  }

  /// أي تغيير بعد التحذيرات = لازم يتفحص تاني.
  void _edited() {
    if (_warnings.isEmpty && _takenBy.isEmpty) return;
    setState(() {
      _warnings = const [];
      _takenBy = const [];
    });
  }

  Future<void> _pickCourse() async {
    final picked = await showCoursePickerDialog(context);
    if (picked == null) return;
    _edited();
    setState(
      () => _course = picked.id == widget.section.courseId ? null : picked,
    );
  }

  String? _time(String? v) => MeetingInput.validTime(v ?? '') ? null : 'HH:mm';

  String? _endTime(String? v) {
    final error = _time(v);
    if (error != null) return error;
    return MeetingInput.validTime(_start.text) &&
            v!.trim().compareTo(_start.text.trim()) <= 0
        ? context.l10n.rejectInvalidMeeting
        : null;
  }

  Future<String> _save() async {
    final result = await ref
        .read(operationsActionsProvider)
        .editMeeting(
          sectionId: widget.section.sectionId,
          day: widget.meeting.day,
          start: widget.meeting.start,
          courseId: _course?.id,
          meeting: MeetingInput(
            day: _day,
            start: _start.text.trim(),
            end: _end.text.trim(),
            kind: _kind,
            room: _room.text.trim(),
            staff: _staff.text.trim(),
          ),
          force: _warnings.isNotEmpty,
          shared: [for (final s in widget.shared) s.sectionId],
        );
    if (!mounted) return result.result;
    if (result.result != 'ok') {
      setState(() => _takenBy = result.codes);
      return result.result;
    }
    if (result.applied) return 'ok';
    setState(() => _warnings = result.warnings);
    return 'warnings';
  }

  String _warningText(MeetingWarning w) {
    final l10n = context.l10n;
    final codes = w.codes.join('، ');
    return switch (w.kind) {
      'group_conflict' => l10n.warnGroupConflict(codes),
      'staff_busy' => l10n.warnStaffBusy(codes),
      'students_clash' => l10n.warnStudentsClash(w.count ?? 0, codes),
      'source_has_students' => l10n.warnSourceHasStudents(w.count ?? 0),
      _ => w.kind,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final code = _course?.code ?? widget.section.code;
    final title = _course?.title ?? widget.section.title;
    final warnColor = UiStatus.warning.color(context);

    return FormDialogFrame(
      title: l10n.editMeetingTitle,
      formKey: _formKey,
      messages: {'warnings': l10n.meetingHasWarnings},
      onSubmit: _save,
      submitLabel: _warnings.isEmpty ? null : l10n.saveAnyway,
      width: 520,
      extraActions: [
        TextButton(
          key: const Key('meeting-whole-section'),
          onPressed: () =>
              Navigator.of(context).pop(MeetingEditDialog.wholeSection),
          child: Text(l10n.editWholeSection),
        ),
      ],
      children: [
        InputDecorator(
          decoration: InputDecoration(labelText: l10n.meetingCourseLabel),
          child: Row(
            children: [
              Expanded(
                child: CourseHeading(code: code, title: title),
              ),
              TextButton(
                key: const Key('meeting-pick-course'),
                onPressed: _pickCourse,
                child: Text(l10n.change),
              ),
            ],
          ),
        ),
        if (widget.shared.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.sharedLectureGroups(
                ({
                  for (final s in [widget.section, ...widget.shared])
                    s.groupName ?? '${s.code}/${s.sectionNo}',
                }.toList()..sort()).join('، '),
              ),
              key: const Key('meeting-shared-groups'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          )
        else if (widget.section.groupName != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.sectionGroup(widget.section.groupName!),
              style: theme.textTheme.bodySmall,
            ),
          ),
        if (_course != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.meetingChangeCourseHint,
              key: const Key('meeting-course-hint'),
              style: theme.textTheme.bodySmall?.copyWith(color: warnColor),
            ),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                key: const Key('meeting-day'),
                initialValue: _day,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.day),
                onChanged: (d) {
                  _edited();
                  setState(() => _day = d ?? _day);
                },
                items: [
                  for (var d = 0; d <= 6; d++)
                    DropdownMenuItem(value: d, child: Text(dayName(d))),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String>(
                key: const Key('meeting-kind'),
                initialValue: _kind,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.type),
                onChanged: (k) {
                  _edited();
                  setState(() => _kind = k ?? _kind);
                },
                items: [
                  for (final k in const ['lecture', 'tutorial', 'lab'])
                    DropdownMenuItem(
                      value: k,
                      child: Text(meetingKindLabel(k)),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                key: const Key('meeting-start'),
                controller: _start,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: l10n.from,
                  hintText: '09:00',
                ),
                validator: _time,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                key: const Key('meeting-end'),
                controller: _end,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: l10n.to,
                  hintText: '10:30',
                ),
                validator: _endTime,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          key: const Key('meeting-room'),
          controller: _room,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(labelText: l10n.room),
        ),
        const SizedBox(height: 8),
        TextFormField(
          key: const Key('meeting-staff'),
          controller: _staff,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(labelText: l10n.meetingStaffLabel),
          onFieldSubmitted: (_) =>
              FormDialogFrameState.maybeOf(context)?.submit(),
        ),
        if (_takenBy.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              l10n.takenBy(_takenBy.join('، ')),
              key: const Key('meeting-taken-by'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: UiStatus.rejected.color(context),
              ),
            ),
          ),
        if (_warnings.isNotEmpty)
          Container(
            key: const Key('meeting-warnings'),
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(10),
            decoration: Brand.tint(warnColor),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(UiStatus.warning.icon, color: warnColor, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.meetingWarningsTitle,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
                for (final w in _warnings)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 26,
                      top: 4,
                    ),
                    child: Text('• ${_warningText(w)}'),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
