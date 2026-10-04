import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/status_style.dart';
import '../../../core/widgets/async_views.dart';
import '../data/notification_models.dart';
import '../providers/notifications_providers.dart';
import '../../../core/l10n/l10n.dart';

/// جرس الإشعارات في شريط العنوان لكل الأدوار، وعليه عدد غير المقروء.
class NotificationsBell extends ConsumerWidget {
  const NotificationsBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadNotificationsProvider);

    return IconButton(
      key: const Key('notifications-bell'),
      tooltip: unread > 0 ? context.l10n.notificationsUnread(unread) : context.l10n.notifications,
      onPressed: () => showNotifications(context),
      icon: Badge(
        key: const Key('notifications-badge'),
        isLabelVisible: unread > 0,
        label: Text(unread > 99 ? '99+' : '$unread'),
        child: Icon(unread > 0 ? Icons.notifications : Icons.notifications_outlined),
      ),
    );
  }
}

/// القايمة: ورقة من تحت على الموبايل، ونافذة على الشاشات الأوسع.
Future<void> showNotifications(BuildContext context) {
  if (context.isMobile) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: const NotificationsPanel(),
      ),
    );
  }
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 620),
        child: const NotificationsPanel(),
      ),
    ),
  );
}

class NotificationsPanel extends ConsumerWidget {
  const NotificationsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final unread = ref.watch(unreadNotificationsProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 4),
          child: Row(
            children: [
              Expanded(child: Text(context.l10n.notifications, style: theme.textTheme.titleLarge)),
              TextButton.icon(
                key: const Key('mark-all-read'),
                onPressed: unread == 0
                    ? null
                    : () => ref.read(notificationActionsProvider).markAllRead(),
                icon: const Icon(Icons.done_all),
                label: Text(context.l10n.markAllAsRead),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: AsyncValueView<List<AppNotification>>(
            value: ref.watch(notificationsProvider),
            onRetry: () => ref.invalidate(notificationsProvider),
            loading: const SkeletonList(count: 4, itemHeight: 72),
            data: (items) => items.isEmpty
                ? EmptyView(
                    icon: Icons.notifications_none,
                    title: context.l10n.noNotifications,
                    message: context.l10n.advisorAndCoordinatorDecisionsAnd,
                  )
                : ListView.separated(
                    key: const Key('notifications-list'),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) => _NotificationTile(items[i]),
                  ),
          ),
        ),
      ],
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile(this.item);

  final AppNotification item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return ListTile(
      key: Key('notification-${item.id}'),
      onTap: item.isRead
          ? null
          : () => ref.read(notificationActionsProvider).markRead(item.id),
      leading: Icon(
        item.isRead ? Icons.notifications_none : Icons.notifications_active,
        color: item.isRead ? muted : UiStatus.inCart.color(context),
      ),
      title: Text(
        item.displayTitle,
        style: TextStyle(fontWeight: item.isRead ? FontWeight.normal : FontWeight.w700),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.displayBody),
            const SizedBox(height: 4),
            Text(relativeTimeLabel(item.createdAt),
                style: theme.textTheme.bodySmall?.copyWith(color: muted)),
          ],
        ),
      ),
      trailing: item.isRead
          ? null
          : Container(
              key: Key('unread-dot-${item.id}'),
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: UiStatus.inCart.color(context),
                shape: BoxShape.circle,
              ),
            ),
    );
  }
}
