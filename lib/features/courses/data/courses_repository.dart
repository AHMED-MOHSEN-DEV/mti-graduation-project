import 'package:supabase_flutter/supabase_flutter.dart';

import 'offered_section.dart';
import 'plan_course.dart';

class CoursesRepository {
  CoursesRepository(this._client);

  final SupabaseClient _client;

  /// كل سكاشن الترم الحالي من خطة الطالب، ومعاها الأهلية والمواعيد والمتطلبات.
  Future<List<OfferedSection>> fetchOfferedSections() async {
    final rows = await _client.rpc('my_offered_sections') as List;
    return [
      for (final row in rows)
        OfferedSection.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  /// كل مواد برنامج الطالب، ومع كل مادة حالته فيها (ناجح / مسجلة / راسب / متبقية).
  Future<List<PlanCourse>> fetchMyStudyPlan() async {
    final rows = await _client.rpc('my_study_plan') as List;
    return [
      for (final row in rows)
        PlanCourse.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }
}
