import 'package:supabase_flutter/supabase_flutter.dart';

import 'transcript_models.dart';

/// كشف الدرجات من الداتابيز. الصلاحية هناك: الطالب بيشوف كشفه بس، والمرشد طلابه،
/// والمنسق طلاب برامجه، والأدمن ومسئول النظام أي طالب.
class TranscriptRepository {
  TranscriptRepository(this._client);

  final SupabaseClient _client;

  Future<Transcript> fetchMine() async {
    final json = await _client.rpc('my_transcript');
    return Transcript.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<Transcript> fetchFor(String studentId) async {
    final json = await _client.rpc('student_transcript', params: {'p_student': studentId});
    return Transcript.fromJson(Map<String, dynamic>.from(json as Map));
  }
}
