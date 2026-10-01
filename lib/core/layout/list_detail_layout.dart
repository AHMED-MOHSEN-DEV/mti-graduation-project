import 'package:flutter/material.dart';

import 'breakpoints.dart';

/// على الديسكتوب: القائمة والتفاصيل جنب بعض.
/// على الموبايل والتابلت: القائمة بس، والتفاصيل بتتفتح كصفحة لوحدها.
class ListDetailLayout extends StatelessWidget {
  const ListDetailLayout({
    super.key,
    required this.list,
    required this.detail,
    this.listWidth = 420,
  });

  final Widget list;

  /// بيتعرض على الديسكتوب بس.
  final Widget detail;
  final double listWidth;

  /// هل التفاصيل معروضة جنب القائمة في الحجم الحالي؟
  static bool showsDetail(BuildContext context) => context.isDesktop;

  @override
  Widget build(BuildContext context) {
    if (!showsDetail(context)) return list;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: listWidth, child: list),
        const VerticalDivider(width: 1),
        Expanded(child: detail),
      ],
    );
  }
}
