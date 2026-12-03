import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/brand.dart';

enum PanelSide { start, end }

/// لوح بيطلع فوق المحتوى من جنب (بدل ما يقسم الشاشة ويزنق المحتوى)،
/// وتحته ستارة خفيفة؛ الضغط عليها أو Esc بيقفله.
class SlideOverPanel extends StatelessWidget {
  const SlideOverPanel({
    super.key,
    required this.open,
    required this.panel,
    required this.child,
    required this.onDismiss,
    this.side = PanelSide.end,
    this.width = 440,
  });

  final bool open;
  final Widget panel;
  final Widget child;
  final VoidCallback onDismiss;
  final PanelSide side;
  final double width;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final fromStart = side == PanelSide.start;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = width.clamp(0.0, constraints.maxWidth * 0.9);
        return Stack(
          children: [
            Positioned.fill(child: child),
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !open,
                child: AnimatedOpacity(
                  duration: Brand.motion,
                  opacity: open ? 1 : 0,
                  child: GestureDetector(
                    key: const Key('slide-over-scrim'),
                    behavior: HitTestBehavior.opaque,
                    onTap: onDismiss,
                    child: ColoredBox(
                      color: brand.inkDeep.withValues(alpha: 0.28),
                    ),
                  ),
                ),
              ),
            ),
            AnimatedPositionedDirectional(
              duration: Brand.motion,
              curve: Curves.easeOutCubic,
              top: 0,
              bottom: 0,
              width: w,
              start: fromStart ? (open ? 0 : -w - 8) : null,
              end: fromStart ? null : (open ? 0 : -w - 8),
              child: Visibility(
                visible: open,
                maintainState: true,
                maintainAnimation: true,
                child: CallbackShortcuts(
                  bindings: {
                    const SingleActivator(LogicalKeyboardKey.escape): onDismiss,
                  },
                  child: Focus(
                    autofocus: open,
                    child: Container(
                      decoration: BoxDecoration(
                        color: brand.paper,
                        border: BorderDirectional(
                          start: fromStart
                              ? BorderSide.none
                              : BorderSide(color: brand.seal, width: 3),
                          end: fromStart
                              ? BorderSide(color: brand.seal, width: 3)
                              : BorderSide.none,
                        ),
                      ),
                      child: panel,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
