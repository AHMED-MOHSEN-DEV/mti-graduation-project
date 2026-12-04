import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../auth/providers/auth_providers.dart';
import '../../coordination/providers/coordination_providers.dart';
import '../../courses/providers/courses_providers.dart';
import '../../manager/data/catalog_models.dart';
import '../../manager/data/manager_models.dart';
import '../data/operations_repository.dart';
import '../data/semester_models.dart';
import 'admin_providers.dart';

final operationsRepositoryProvider = Provider<OperationsRepository>(
  (ref) => OperationsRepository(ref.watch(supabaseClientProvider)),
);

final semesterRowsProvider = FutureProvider<List<SemesterRow>>((ref) {
  ref.watch(dataScopeProvider);
  return ref.watch(operationsRepositoryProvider).fetchSemesters();
});

/// معادلة المواد (اللي بتحضر مع بعض في الجدول) واقتراحاتها بالاسم.
final courseEquivalentsProvider =
    FutureProvider.autoDispose<List<CourseEquivalent>>(
      (ref) => ref.watch(operationsRepositoryProvider).fetchCourseEquivalents(),
    );
final equivalenceSuggestionsProvider =
    FutureProvider.autoDispose<List<CourseEquivalent>>(
      (ref) =>
          ref.watch(operationsRepositoryProvider).fetchEquivalenceSuggestions(),
    );

final instructorsProvider = FutureProvider<List<InstructorOption>>((ref) {
  ref.watch(dataScopeProvider);
  return ref.watch(operationsRepositoryProvider).fetchInstructors();
});

/// الفصل المعروض في صفحة الشعب. null = الحالي.
final sectionsSemesterProvider = NotifierProvider<ValueController<int?>, int?>(
  () => ValueController(null),
);

/// عمليات الفصول والشعب. كل عملية بترجع كود النتيجة، وبعدها بنحدّث كل اللي بيعرضها.
class OperationsActions {
  OperationsActions(this._ref);

  final Ref _ref;

  OperationsRepository get _repo => _ref.read(operationsRepositoryProvider);

  Future<SaveResult> saveSemester({
    int? id,
    required String academicYear,
    required String term,
    required DateTime startsOn,
    required DateTime endsOn,
    required DateTime registrationOpens,
    required DateTime lateRegistrationEnd,
    required DateTime addDeadline,
    required DateTime dropDeadline,
    required DateTime withdrawDeadline,
    required bool isCurrent,
  }) => _run(
    _repo.saveSemester(
      id: id,
      academicYear: academicYear,
      term: term,
      startsOn: startsOn,
      endsOn: endsOn,
      registrationOpens: registrationOpens,
      lateRegistrationEnd: lateRegistrationEnd,
      addDeadline: addDeadline,
      dropDeadline: dropDeadline,
      withdrawDeadline: withdrawDeadline,
      isCurrent: isCurrent,
    ),
  );

  Future<String> deleteSemester(int id) => _run(_repo.deleteSemester(id));

  Future<SaveResult> saveSection({
    int? id,
    required int semesterId,
    required int courseId,
    required int sectionNo,
    required int capacity,
    String? instructorId,
  }) => _run(
    _repo.saveSection(
      id: id,
      semesterId: semesterId,
      courseId: courseId,
      sectionNo: sectionNo,
      capacity: capacity,
      instructorId: instructorId,
    ),
  );

  Future<String> deleteSection(int id) => _run(_repo.deleteSection(id));

  Future<String> setSectionMeetings(
    int sectionId,
    List<MeetingInput> meetings,
  ) => _run(_repo.setSectionMeetings(sectionId, meetings));

  Future<String> setCourseEquivalent(int courseId, int? taughtWith) async {
    try {
      return await _repo.setCourseEquivalent(courseId, taughtWith);
    } finally {
      _ref.invalidate(courseEquivalentsProvider);
      _ref.invalidate(equivalenceSuggestionsProvider);
      await refresh();
    }
  }

  /// بيعمل refresh بس لو اتحفظ.
  Future<MeetingEditResult> editMeeting({
    required int sectionId,
    required int day,
    required String start,
    int? courseId,
    required MeetingInput meeting,
    bool force = false,
    List<int> shared = const [],
  }) async {
    final result = await _repo.editMeeting(
      sectionId: sectionId,
      day: day,
      start: start,
      courseId: courseId,
      meeting: meeting,
      force: force,
      shared: shared,
    );
    if (result.applied) await refresh();
    return result;
  }

  Future<ImportReport> importTimetable(
    int semesterId,
    List<Map<String, String>> rows, {
    required bool dryRun,
    bool skipUnknown = false,
  }) {
    final action = _repo.importTimetable(
      semesterId,
      rows,
      dryRun: dryRun,
      skipUnknown: skipUnknown,
    );
    return dryRun ? action : _run(action);
  }

  Future<T> _run<T>(Future<T> action) async {
    try {
      return await action;
    } finally {
      await refresh();
    }
  }

  Future<void> refresh() async {
    _ref.invalidate(semesterRowsProvider);
    _ref.invalidate(semestersProvider);
    _ref.invalidate(staffSectionsProvider);
    _ref.invalidate(staffOverviewProvider);
    _ref.invalidate(offeredSectionsProvider);
    try {
      await Future.wait<Object>([
        _ref.read(semesterRowsProvider.future),
        _ref.read(
          staffSectionsProvider(_ref.read(sectionsSemesterProvider)).future,
        ),
      ]).timeout(const Duration(seconds: 8));
    } catch (_) {
      // الشاشات نفسها بتعرض حالة الخطأ وزرار إعادة المحاولة
    }
  }
}

final operationsActionsProvider = Provider<OperationsActions>(
  (ref) => OperationsActions(ref),
);
