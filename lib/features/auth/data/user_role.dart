/// نفس قيم الـ enum `user_role` في الداتابيز.
enum UserRole {
  student('الطالب', '/student'),
  advisor('المرشد الأكاديمي', '/advisor'),
  coordinator('منسق البرنامج', '/coordinator'),
  admin('مدير النظام', '/admin'),
  instructor('عضو هيئة التدريس', '/instructor');

  const UserRole(this.labelAr, this.homePath);

  final String labelAr;

  /// أول route للدور؛ كل شاشات الدور بتبدأ بيه.
  final String homePath;

  static UserRole? tryParse(Object? value) {
    for (final role in values) {
      if (role.name == value) return role;
    }
    return null;
  }
}
