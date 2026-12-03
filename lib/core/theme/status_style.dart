import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// حالات العرض وألوانها، ثابتة في كل التطبيق.
enum UiStatus {
  // ألوان الحالات بدرجات بتمشي مع الورق والحبر (هوية "دفتر")، ومعناها ثابت في كل التطبيق
  available(Icons.check_circle_outline, Color(0xFF2F7A4C), Color(0xFF86D3A3)),
  inCart(Icons.assignment_outlined, Color(0xFF2A5BB0), Color(0xFFA3BFF3)),
  approved(Icons.verified_outlined, Color(0xFF1E5638), Color(0xFF63C28B)),
  locked(Icons.lock_outline, Color(0xFF6E6757), Color(0xFFB9B1A0)),
  warning(Icons.error_outline, Color(0xFFC25E0C), Color(0xFFFFB06A)),
  rejected(Icons.cancel_outlined, Color(0xFFB0261E), Color(0xFFF2A39B)),
  pending(Icons.hourglass_top, Color(0xFF9C6C00), Color(0xFFF0C75A));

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
      color(context).withValues(alpha: 0.12);
}
