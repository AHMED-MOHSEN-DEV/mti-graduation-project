import 'package:supabase_flutter/supabase_flutter.dart';

import 'offered_section.dart';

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
}
