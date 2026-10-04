import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// حالات العرض وألوانها، ثابتة في كل التطبيق.
enum UiStatus {
  available(Icons.check_circle_outline, Color(0xFF2E7D32), Color(0xFF81C784)),
  inCart(Icons.assignment_outlined, Color(0xFF1565C0), Color(0xFF90CAF9)),
  approved(Icons.verified_outlined, Color(0xFF1B5E20), Color(0xFF66BB6A)),
  locked(Icons.lock_outline, Color(0xFF616161), Color(0xFFBDBDBD)),
  warning(Icons.error_outline, Color(0xFFE65100), Color(0xFFFFB74D)),
  rejected(Icons.cancel_outlined, Color(0xFFC62828), Color(0xFFEF9A9A)),
  pending(Icons.hourglass_top, Color(0xFFB26A00), Color(0xFFFFD54F));

  const UiStatus(this.icon, this._light, this._dark);

  /// اسم الحالة بلغة التطبيق الحالية.
  String get label => switch (this) {
        available => tr.available,
        inCart => tr.selected,
        approved => tr.approved,
        locked => tr.locked,
        warning => tr.statusUnavailable,
        rejected => tr.rejected,
        pending => tr.statusUnderReview,
      };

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
