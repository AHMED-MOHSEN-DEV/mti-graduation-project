/// نفس قيم الـ enum `user_role` في الداتابيز.
enum UserRole {
  student('student', 'الطالب', '/student'),
  advisor('advisor', 'المرشد الأكاديمي', '/advisor'),
  coordinator('coordinator', 'منسق البرنامج', '/coordinator'),
  admin('admin', 'مدير النظام', '/admin', landing: '/admin/overview'),
  instructor('instructor', 'عضو هيئة التدريس', '/instructor'),

  /// بيشوف شاشات الأدمن كلها، وزيادة: الحسابات واللوائح ونقل البيانات.
  systemManager(
    'system_manager',
    'مسئول النظام',
    '/admin',
    landing: '/admin/manage/accounts',
  );

  const UserRole(this.dbValue, this.labelAr, this.homePath, {this.landing});

  /// القيمة زي ما هي في الداتابيز.
  final String dbValue;
  final String labelAr;

  /// أول route للدور؛ كل شاشات الدور بتبدأ بيه.
  final String homePath;
  final String? landing;

  /// الصفحة اللي بيفتحها بعد تسجيل الدخول.
  String get landingPath => landing ?? homePath;

  static UserRole? tryParse(Object? value) {
    for (final role in values) {
      if (role.dbValue == value) return role;
    }
    return null;
  }
}
