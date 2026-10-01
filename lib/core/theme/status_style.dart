import 'package:flutter/material.dart';

/// حالات العرض وألوانها، ثابتة في كل التطبيق.
enum UiStatus {
  available('متاحة', Icons.check_circle_outline, Color(0xFF2E7D32),
      Color(0xFF81C784)),
  inCart('في السلة', Icons.shopping_cart_outlined, Color(0xFF1565C0),
      Color(0xFF90CAF9)),
  approved('معتمدة', Icons.verified_outlined, Color(0xFF1B5E20),
      Color(0xFF66BB6A)),
  locked('مقفولة', Icons.lock_outline, Color(0xFF616161), Color(0xFFBDBDBD)),
  warning('غير متاحة', Icons.error_outline, Color(0xFFE65100),
      Color(0xFFFFB74D)),
  rejected('مرفوض', Icons.cancel_outlined, Color(0xFFC62828),
      Color(0xFFEF9A9A)),
  pending('قيد المراجعة', Icons.hourglass_top, Color(0xFFB26A00),
      Color(0xFFFFD54F));

  const UiStatus(this.label, this.icon, this._light, this._dark);

  final String label;
  final IconData icon;
  final Color _light;
  final Color _dark;

  /// لون النص والأيقونة.
  Color color(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _dark : _light;

  /// خلفية خفيفة للـ badges والـ banners.
  Color background(BuildContext context) =>
      color(context).withValues(alpha: 0.14);
}
