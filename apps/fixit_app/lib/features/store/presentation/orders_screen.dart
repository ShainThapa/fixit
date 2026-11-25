import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../mock_payment.dart';

String orderStatusLabel(BuildContext context, OrderStatus s) => switch (s) {
  OrderStatus.placed => context.l10n.orderPlacedStatus,
  OrderStatus.packed => context.l10n.orderPacked,
  OrderStatus.outForDelivery => context.l10n.orderOutForDelivery,
  OrderStatus.delivered => context.l10n.orderDelivered,
  OrderStatus.cancelled => context.l10n.orderCancelled,
};

Widget orderStatusPill(BuildContext context, OrderStatus s) => switch (s) {
  OrderStatus.delivered => StatusPill(label: orderStatusLabel(context, s), icon: Icons.check_circle),
  OrderStatus.cancelled => StatusPill(
    label: orderStatusLabel(context, s),
    foreground: FixitColors.error,
    icon: Icons.cancel_outlined,
  ),
  _ => StatusPill(
    label: orderStatusLabel(context, s),
    foreground: FixitColors.onMint,
    background: FixitColors.mint.withValues(alpha: 0.6),
    dot: true,
  ),
};

/// "My Orders": every store order with its delivery status.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final orders = ref.watch(myOrdersProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.myOrders, subtitle: l10n.myOrdersBody),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(myOrdersProvider.future),
                child: switch (orders) {
                  AsyncData(:final value) when value.isEmpty => ListView(
                    children: [
                      EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: l10n.noOrders,
                        action: l10n.browseStore,
                        onAction: () => context.go(Routes.store),
                      ),
                    ],
                  ),
                  AsyncData(:final value) => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: value.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final o = value[i];
                      return FixitCard(
                        onTap: () => context.push(Routes.order(o.id)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    o.ref,
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                orderStatusPill(context, o.status),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              o.items.map((i) => '${i.qty}× ${i.name}').join(', '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(child: Text(context.longDate(o.createdAt), style: theme.textTheme.labelSmall)),
                                Text(
                                  context.npr(o.total),
                                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  AsyncError(:final error) => ListView(
                    children: [ErrorRetry(error: error, onRetry: () => ref.invalidate(myOrdersProvider))],
                  ),
                  _ => const Padding(padding: EdgeInsets.all(16), child: SkeletonList()),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Order detail: tracking (placed → packed → out for delivery → delivered),
/// items, totals, cancel while still "placed".
class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final orders = ref.watch(myOrdersProvider);
    final order = orders.value?.where((o) => o.id == orderId).firstOrNull;
    const steps = [OrderStatus.placed, OrderStatus.packed, OrderStatus.outForDelivery, OrderStatus.delivered];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: order?.ref ?? l10n.order),
            Expanded(
              child: order == null
                  ? (orders.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : EmptyState(icon: Icons.receipt_long_outlined, title: l10n.orderNotFound))
                  : RefreshIndicator(
                      onRefresh: () => ref.refresh(myOrdersProvider.future),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        children: [
                          FixitCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        l10n.trackOrder,
                                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                    orderStatusPill(context, order.status),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                if (order.status == OrderStatus.cancelled)
                                  Text(l10n.orderCancelledBody)
                                else
                                  for (var i = 0; i < steps.length; i++)
                                    _TrackStep(
                                      label: orderStatusLabel(context, steps[i]),
                                      done: steps.indexOf(order.status) >= i,
                                      current: steps.indexOf(order.status) == i,
                                      last: i == steps.length - 1,
                                    ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          FixitCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final item in order.items)
                                  SummaryRow(
                                    label: '${context.digits(item.qty)} × ${item.name}',
                                    value: context.npr(item.qty * item.unitPrice),
                                  ),
                                const Divider(height: 16),
                                SummaryRow(label: l10n.subtotal, value: context.npr(order.subtotal)),
                                SummaryRow(
                                  label: l10n.deliveryFee,
                                  value: order.deliveryFee == 0 ? l10n.free : context.npr(order.deliveryFee),
                                ),
                                if (order.discount > 0)
                                  SummaryRow(label: l10n.discount, value: '− ${context.npr(order.discount)}'),
                                if (order.pointsRedeemed > 0)
                                  SummaryRow(
                                    label: l10n.pointsDiscount(context.digits(order.pointsRedeemed)),
                                    value: '− ${context.npr(order.pointsRedeemed)}',
                                  ),
                                SummaryRow(label: l10n.total, value: context.npr(order.total), bold: true),
                                const SizedBox(height: 8),
                                SummaryRow(label: l10n.paymentMethod, value: paymentLabel(context, order.payment)),
                                SummaryRow(label: l10n.orderedOn, value: context.longDate(order.createdAt)),
                                if (order.bookingRef != null)
                                  SummaryRow(label: l10n.bringWithJob, value: order.bookingRef!),
                                if (order.addressLine != null) ...[
                                  const SizedBox(height: 6),
                                  Text(l10n.deliveryAddress, style: theme.textTheme.labelSmall),
                                  Text(order.addressLine!),
                                ],
                              ],
                            ),
                          ),
                          if (order.status == OrderStatus.placed) ...[
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(foregroundColor: FixitColors.error),
                              onPressed: () async {
                                final ok = await confirmDialog(context, l10n.cancelOrderQ, l10n.cancelOrderBody);
                                if (!ok || !context.mounted) return;
                                final done = await guarded(context, () async {
                                  await ref.read(storeRepositoryProvider).cancelOrder(order.id);
                                  return true;
                                });
                                if (done == true) {
                                  ref
                                    ..invalidate(myOrdersProvider)
                                    ..invalidate(productsProvider)
                                    ..invalidate(rewardsSummaryProvider);
                                  if (context.mounted) showSnack(context, l10n.orderCancelled);
                                }
                              },
                              icon: const Icon(Icons.cancel_outlined),
                              label: Text(l10n.cancelOrder),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackStep extends StatelessWidget {
  const _TrackStep({required this.label, required this.done, required this.current, required this.last});
  final String label;
  final bool done;
  final bool current;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final grey = FixitColors.outline;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Icon(done ? Icons.check_circle : Icons.radio_button_unchecked, size: 20, color: done ? primary : grey),
                if (!last) Expanded(child: Container(width: 2, color: done ? primary : grey.withValues(alpha: 0.5))),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                label,
                style: TextStyle(fontWeight: current ? FontWeight.w700 : FontWeight.w500, color: done ? null : grey),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
