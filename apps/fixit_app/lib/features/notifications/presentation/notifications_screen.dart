import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';

IconData _iconFor(String kind) {
  if (kind.startsWith('order')) return Icons.local_shipping_outlined;
  if (kind.startsWith('warranty')) return Icons.shield_outlined;
  if (kind.startsWith('promo')) return Icons.local_offer_outlined;
  if (kind.contains('cancel')) return Icons.cancel_outlined;
  if (kind.contains('fixit_team')) return Icons.shield;
  return Icons.event_note_outlined;
}

/// In-app notification centre (Realtime). Tapping opens the related item.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final list = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    final repo = ref.read(notificationRepositoryProvider);

    void open(AppNotification n) {
      if (n.unread) repo.markRead(n.id).ignore();
      final booking = n.data['booking_id'] as String?;
      final order = n.data['order_id'] as String?;
      final record = n.data['record_id'] as String?;
      final pro = ref.read(currentProfileProvider).value?.role == UserRole.professional;
      if (pro) {
        if (n.kind == 'warranty_claim') {
          context.push(Routes.proClaims);
        } else if (booking != null) {
          context.push(Routes.proJob(booking));
        }
        return;
      }
      if (booking != null) {
        context.push(Routes.booking(booking));
      } else if (order != null) {
        context.push(Routes.order(order));
      } else if (record != null) {
        context.push(Routes.record(record));
      } else if (n.kind.startsWith('warranty')) {
        context.push(Routes.records);
      } else if (n.kind.startsWith('promo')) {
        context.go(Routes.store);
      }
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: l10n.notifications,
              actions: [
                if (unread > 0) TextButton(onPressed: () => repo.markAllRead().ignore(), child: Text(l10n.markAllRead)),
              ],
            ),
            Expanded(
              child: switch (list) {
                AsyncData(:final value) when value.isEmpty => EmptyState(
                  icon: Icons.notifications_none,
                  title: l10n.noNotifications,
                ),
                AsyncData(:final value) => ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: value.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final n = value[i];
                    return FixitCard(
                      onTap: () => open(n),
                      color: n.unread ? FixitColors.mint.withValues(alpha: 0.12) : null,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconTile(icon: _iconFor(n.kind), size: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  n.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: n.unread ? FontWeight.w800 : FontWeight.w600,
                                  ),
                                ),
                                Text(n.body, style: theme.textTheme.bodySmall),
                                const SizedBox(height: 4),
                                Text(
                                  '${context.dayLabel(n.createdAt)}, ${context.time(n.createdAt)}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (n.unread)
                            Semantics(
                              label: l10n.unread,
                              child: Container(
                                width: 10,
                                height: 10,
                                margin: const EdgeInsets.only(top: 4),
                                decoration: const BoxDecoration(color: FixitColors.primary, shape: BoxShape.circle),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                AsyncError(:final error) => ErrorRetry(
                  error: error,
                  onRetry: () => ref.invalidate(notificationsProvider),
                ),
                _ => const Padding(padding: EdgeInsets.all(16), child: SkeletonList()),
              },
            ),
          ],
        ),
      ),
    );
  }
}
