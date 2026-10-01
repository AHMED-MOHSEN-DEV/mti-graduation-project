/// قيم الاتصال بـ Supabase، بتتقرا وقت البناء من dev.json:
/// `flutter run --dart-define-from-file=dev.json`
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
