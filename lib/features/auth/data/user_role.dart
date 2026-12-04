import '../../../core/l10n/l10n.dart';

/// نفس قيم الـ enum `user_role` في الداتابيز.
enum UserRole {
  student('student', '/student'),
  advisor('advisor', '/advisor'),
  admin('admin', '/admin', landing: '/admin/overview'),

  /// المعيد: بيراجع طلب التسجيل قبل المرشد (الطالب بيختاره).
  assistant('assistant', '/assistant'),

  /// بيشوف شاشات الأدمن كلها، وزيادة: الحسابات واللوائح ونقل البيانات.
  systemManager(
    'system_manager',
    '/admin',
    landing: '/admin/manage/accounts',
  );

  const UserRole(this.dbValue, this.homePath, {this.landing});

  /// القيمة زي ما هي في الداتابيز.
  final String dbValue;

  /// اسم الدور بلغة التطبيق الحالية.
  String get labelAr => switch (this) {
        student => tr.roleStudent,
        advisor => tr.roleAdvisor,
        admin => tr.roleAdmin,
        assistant => tr.roleAssistant,
        systemManager => tr.roleSystemManager,
      };

  /// أول route للدور؛ كل شاشات الدور بتبدأ بيه.
  final String homePath;
  final String? landing;

  /// يقدر يضيف ويعدّل اللوائح والبرامج والمواد والخطط (الأدمن ومسئول النظام).
  bool get canEditCatalog => this == admin || this == systemManager;

  /// الصفحة اللي بيفتحها بعد تسجيل الدخول.
  String get landingPath => landing ?? homePath;

  static UserRole? tryParse(Object? value) {
    for (final role in values) {
      if (role.dbValue == value) return role;
    }
    // عضو هيئة التدريس اتدمج في المرشد (migration 37): الدكتور بيرشد وبيدرّس
    if (value == 'instructor') return advisor;
    // منسق البرنامج اتلغى (migration 47): الاعتماد النهائي للكنترول (الأدمن)
    if (value == 'coordinator') return admin;
    return null;
  }
}
