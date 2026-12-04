import 'package:flutter/material.dart';

import '../../../../core/theme/brand.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../coordination/data/coordination_models.dart';
import '../../../manager/data/catalog_models.dart';
import '../../../manager/presentation/widgets/course_picker_dialog.dart';
import '../../data/semester_models.dart';
import '../../providers/operations_providers.dart';
import '../../../../core/l10n/l10n.dart';

Map<String, String> get _messages => {
  ...catalogMessages,
  'has_enrollments': tr.aSectionWithRegisteredStudents,
};

/// إضافة شعبة ([section] = null) أو تعديل شعبة موجودة، ومواعيدها ومدرسها.
/// بيرجّع true لو اتحفظت أو اتحذفت.
Future<bool> showSectionFormDialog(
  BuildContext context, {
  required int semesterId,
  StaffSection? section,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) =>
          SectionFormDialog(semesterId: semesterId, section: section),
    ) ??
    false;

/// ميعاد وهو بيتعدل (الحقول بتتحكم فيها controllers).
class _MeetingRow {
  _MeetingRow({
    this.day = 0,
    String start = '',
    String end = '',
    this.kind = 'lecture',
    String room = '',
    this.staff = '',
  }) : start = TextEditingController(text: start),
       end = TextEditingController(text: end),
       room = TextEditingController(text: room);

  int day;
  String kind;

  /// المحاضر من جدول الكلية: بيتساب زي ما هو (مش بيتعدل من هنا).
  final String staff;
  final TextEditingController start;
  final TextEditingController end;
  final TextEditingController room;

  void dispose() {
    start.dispose();
    end.dispose();
    room.dispose();
  }

  MeetingInput toInput() => MeetingInput(
    day: day,
    start: start.text.trim(),
    end: end.text.trim(),
    kind: kind,
    room: room.text.trim(),
    staff: staff,
  );
}

class SectionFormDialog extends ConsumerStatefulWidget {
  const SectionFormDialog({super.key, required this.semesterId, this.section});

  final int semesterId;
  final StaffSection? section;

  @override
  ConsumerState<SectionFormDialog> createState() => _SectionFormDialogState();
}

class _SectionFormDialogState extends ConsumerState<SectionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _sectionNo = TextEditingController(
    text: '${widget.section?.sectionNo ?? 1}',
  );
  late final _capacity = TextEditingController(
    text: '${widget.section?.capacity ?? 40}',
  );
  late final List<_MeetingRow> _meetings = [
    for (final m in widget.section?.meetings ?? const [])
      _MeetingRow(
        day: m.day,
        start: m.start,
        end: m.end,
        kind: m.kind,
        room: m.room ?? '',
        staff: m.staff ?? '',
      ),
  ];
  CourseInfo? _course;
  late String? _instructorId = widget.section?.instructorId;

  /// بعد أول حفظ ناجح للشعبة (حتى لو المواعيد اترفضت) أي حفظ تاني بيعدّل نفس الشعبة.
  late int? _sectionId = widget.section?.sectionId;

  bool get _editing => _sectionId != null;

  @override
  void dispose() {
    _sectionNo.dispose();
    _capacity.dispose();
    for (final m in _meetings) {
      m.dispose();
    }
    super.dispose();
  }

  Future<void> _pickCourse() async {
    final picked = await showCoursePickerDialog(context);
    if (picked != null) setState(() => _course = picked);
  }

  Future<String> _save() async {
    final actions = ref.read(operationsActionsProvider);
    final courseId = _course?.id ?? widget.section!.courseId;

    final saved = await actions.saveSection(
      id: _sectionId,
      semesterId: widget.semesterId,
      courseId: courseId,
      sectionNo: IntField.parse(_sectionNo)!,
      capacity: IntField.parse(_capacity)!,
      instructorId: _instructorId,
    );
    if (!saved.ok) return saved.result;

    _sectionId = saved.id;
    return actions.setSectionMeetings(saved.id!, [
      for (final m in _meetings) m.toInput(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final instructors =
        ref.watch(instructorsProvider).value ?? const <InstructorOption>[];
    final courseTitle = _course == null
        ? (widget.section == null
              ? null
              : (code: widget.section!.code, title: widget.section!.title))
        : (code: _course!.code, title: _course!.title);

    return FormDialogFrame(
      title: widget.section == null
          ? context.l10n.newSection
          : context.l10n.editSection,
      formKey: _formKey,
      messages: _messages,
      onSubmit: _save,
      onDelete: widget.section == null
          ? null
          : () => ref
                .read(operationsActionsProvider)
                .deleteSection(widget.section!.sectionId),
      deleteTitle: context.l10n.deleteSection,
      deleteMessage: context.l10n.sectionOfWillBeDeleted(
        widget.section?.sectionNo ?? 0,
        widget.section?.code ?? '',
      ),
      width: 520,
      children: [
        InputDecorator(
          decoration: InputDecoration(labelText: context.l10n.course),
          child: Row(
            children: [
              Expanded(
                child: courseTitle == null
                    ? Text(
                        context.l10n.noCourseSelectedYet,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    : CourseHeading(
                        code: courseTitle.code,
                        title: courseTitle.title,
                      ),
              ),
              // المادة بتتحدد وقت الإنشاء بس؛ الشعبة اللي فيها طلاب مادتها ثابتة
              if (!_editing)
                TextButton(
                  key: const Key('pick-course'),
                  onPressed: _pickCourse,
                  child: Text(
                    _course == null ? context.l10n.choose : context.l10n.change,
                  ),
                ),
            ],
          ),
        ),
        if (!_editing && _course == null)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 4, end: 12),
            child: FormField<bool>(
              validator: (_) =>
                  _course == null ? context.l10n.chooseACourse : null,
              builder: (state) => state.hasError
                  ? Text(
                      state.errorText!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: IntField(
                key: const Key('section-no'),
                controller: _sectionNo,
                label: context.l10n.sectionNumber,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: IntField(
                key: const Key('section-capacity'),
                controller: _capacity,
                label: context.l10n.capacity,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String?>(
          key: const Key('section-instructor'),
          initialValue: instructors.any((i) => i.id == _instructorId)
              ? _instructorId
              : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.instructor),
          onChanged: (id) => setState(() => _instructorId = id),
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(context.l10n.noInstructor),
            ),
            for (final i in instructors)
              DropdownMenuItem(
                value: i.id,
                child: Text('${i.universityCode} · ${i.fullName}'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.meetings,
                style: theme.textTheme.titleSmall,
              ),
            ),
            TextButton.icon(
              key: const Key('add-meeting'),
              onPressed: () => setState(() => _meetings.add(_MeetingRow())),
              icon: const Icon(Icons.add, size: 18),
              label: Text(context.l10n.addAMeeting),
            ),
          ],
        ),
        if (_meetings.isEmpty)
          Text(
            context.l10n.noMeetingsAddedASection,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        for (final (i, m) in _meetings.indexed)
          _MeetingEditor(
            key: ObjectKey(m),
            row: m,
            index: i,
            onChanged: () => setState(() {}),
            onRemove: () => setState(() => _meetings.removeAt(i).dispose()),
          ),
      ],
    );
  }
}

class _MeetingEditor extends StatelessWidget {
  const _MeetingEditor({
    super.key,
    required this.row,
    required this.index,
    required this.onChanged,
    required this.onRemove,
  });

  final _MeetingRow row;
  final int index;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  String? _time(String? v) => MeetingInput.validTime(v ?? '') ? null : 'HH:mm';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: Brand.shape(
            side: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      key: Key('meeting-day-$index'),
                      initialValue: row.day,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.l10n.day,
                        isDense: true,
                      ),
                      onChanged: (d) {
                        row.day = d ?? row.day;
                        onChanged();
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
                      key: Key('meeting-kind-$index'),
                      initialValue: row.kind,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.l10n.type,
                        isDense: true,
                      ),
                      onChanged: (k) {
                        row.kind = k ?? row.kind;
                        onChanged();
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
                  IconButton(
                    key: Key('meeting-remove-$index'),
                    tooltip: context.l10n.deleteMeeting,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onRemove,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      key: Key('meeting-start-$index'),
                      controller: row.start,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        labelText: context.l10n.from,
                        hintText: '09:00',
                        isDense: true,
                      ),
                      validator: _time,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      key: Key('meeting-end-$index'),
                      controller: row.end,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        labelText: context.l10n.to,
                        hintText: '10:40',
                        isDense: true,
                      ),
                      validator: _time,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      key: Key('meeting-room-$index'),
                      controller: row.room,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        labelText: context.l10n.room,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
