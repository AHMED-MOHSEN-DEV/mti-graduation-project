import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/brand.dart';
import 'breakpoints.dart';
import 'slide_over_panel.dart';

/// قائمة وتفاصيلها.
///
/// - الموبايل والتابلت: القائمة بس، والتفاصيل بتتفتح كصفحة لوحدها.
/// - الديسكتوب العريض (المساحة تكفي القائمة + [detailMinWidth]): الاتنين جنب بعض.
/// - الديسكتوب العادي: لوح واحد في المرة. من غير اختيار القائمة لوحدها، ولما تختار عنصر
///   التفاصيل بتاخد العرض كله، وفوقها "رجوع للقائمة" و"القائمة" اللي بتطلّع القائمة فوق التفاصيل
///   (من غير ما تزنقها) للتنقل السريع، وبتقفل لوحدها بعد الاختيار.
///
/// [selection] و[onClose] لازم يتبعتوا مع بعض: الاختيار الحالي (null = مفيش)، وإلغاؤه.
class ListDetailLayout extends StatefulWidget {
  const ListDetailLayout({
    super.key,
    required this.list,
    required this.detail,
    this.listWidth = 420,
    this.detailMinWidth = 880,
    this.selection,
    this.onClose,
  });

  final Widget list;

  /// بيتعرض على الديسكتوب بس.
  final Widget detail;
  final double listWidth;

  /// أقل عرض للتفاصيل عشان تتعرض جنب القائمة بدل ما تاخد مكانها.
  final double detailMinWidth;
  final Object? selection;
  final VoidCallback? onClose;

  /// هل التفاصيل بتتعرض جوه نفس الشاشة (مش صفحة منفصلة) في الحجم الحالي؟
  static bool showsDetail(BuildContext context) => context.isDesktop;

  @override
  State<ListDetailLayout> createState() => _ListDetailLayoutState();
}

class _ListDetailLayoutState extends State<ListDetailLayout> {
  bool _listOpen = false;

  @override
  void didUpdateWidget(ListDetailLayout old) {
    super.didUpdateWidget(old);
    // اختيار عنصر من القائمة الطايرة بيقفلها
    if (old.selection != widget.selection && _listOpen) _listOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    if (!ListDetailLayout.showsDetail(context)) return widget.list;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= widget.listWidth + widget.detailMinWidth;
        if (wide || widget.onClose == null) return _sideBySide(context);
        if (widget.selection == null) return _listOnly();
        return _focused(context);
      },
    );
  }

  Widget _sideBySide(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(width: widget.listWidth, child: widget.list),
      Container(width: 1, color: context.brand.hairline),
      Expanded(child: widget.detail),
    ],
  );

  // القائمة لوحدها: بعرض مريح للقراءة مش ممطوطة على الشاشة كلها
  Widget _listOnly() => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.listWidth + 360),
      child: widget.list,
    ),
  );

  Widget _focused(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FocusBar(
          listOpen: _listOpen,
          onBack: widget.onClose!,
          onToggleList: () => setState(() => _listOpen = !_listOpen),
        ),
        Expanded(
          child: SlideOverPanel(
            open: _listOpen,
            side: PanelSide.start,
            width: widget.listWidth,
            onDismiss: () => setState(() => _listOpen = false),
            panel: widget.list,
            child: widget.detail,
          ),
        ),
      ],
    );
  }
}

class _FocusBar extends StatelessWidget {
  const _FocusBar({
    required this.listOpen,
    required this.onBack,
    required this.onToggleList,
  });

  final bool listOpen;
  final VoidCallback onBack;
  final VoidCallback onToggleList;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Brand.space3,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: brand.paperSunken,
        border: Border(bottom: BorderSide(color: brand.hairline)),
      ),
      child: Row(
        children: [
          TextButton.icon(
            key: const Key('detail-back'),
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
            label: Text(context.l10n.backToList),
          ),
          const SizedBox(width: Brand.space2),
          TextButton.icon(
            key: const Key('detail-browse'),
            onPressed: onToggleList,
            icon: Icon(listOpen ? Icons.close : Icons.view_sidebar_outlined),
            label: Text(context.l10n.browseList),
          ),
        ],
      ),
    );
  }
}
