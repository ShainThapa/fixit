import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/fixit_ui.dart';
import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../cart_controller.dart';
import '../mock_payment.dart';

/// Cart and checkout: lines, promo code, voucher, reward points, delivery
/// address, "bring with my booking", payment method, totals, place order.
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _promoField = TextEditingController();
  PromoCode? _promo;
  String? _voucherId;
  bool _usePoints = false;
  String? _addressId;
  String? _bookingId;
  PaymentMethod? _payment;
  bool _busy = false;

  @override
  void dispose() {
    _promoField.dispose();
    super.dispose();
  }

  Future<void> _applyPromo() async {
    final code = _promoField.text.trim();
    if (code.isEmpty) return;
    final promo = await guarded(context, () => ref.read(storeRepositoryProvider).findPromo(code));
    if (!mounted) return;
    if (promo == null) {
      showSnack(context, context.l10n.promoInvalid);
      return;
    }
    setState(() => _promo = promo);
    showSnack(context, context.l10n.promoApplied(promo.code));
  }

  Future<void> _placeOrder({
    required List<CartLine> lines,
    required int total,
    required int points,
    required PaymentMethod payment,
    required String? addressId,
  }) async {
    final l10n = context.l10n;
    String? ref0;
    if (payment != PaymentMethod.cash) {
      final result = await ref
          .read(paymentProviderProvider)
          .pay(context, method: payment, amount: total, description: l10n.storeOrder);
      if (!mounted) return;
      if (result.outcome == PaymentOutcome.failed) {
        showSnack(context, l10n.paymentFailed);
        return;
      }
      if (result.outcome == PaymentOutcome.cancelled) return;
      ref0 = result.reference;
    }
    setState(() => _busy = true);
    final placed = await guarded(
      context,
      () => ref
          .read(storeRepositoryProvider)
          .placeOrder(
            lines: lines,
            payment: payment,
            points: points,
            promoCode: _promo?.code,
            voucherId: _voucherId,
            addressId: addressId,
            bookingId: _bookingId,
            paymentRef: ref0,
          ),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (placed == null) return;
    ref.read(cartProvider.notifier).clear();
    ref
      ..invalidate(productsProvider)
      ..invalidate(myOrdersProvider)
      ..invalidate(rewardsSummaryProvider)
      ..invalidate(myVouchersProvider);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: FixitColors.primary, size: 48),
        title: Text(l10n.orderPlaced),
        content: Text(l10n.orderPlacedBody(placed.ref, context.npr(placed.total))),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.ok))],
      ),
    );
    if (mounted) context.pushReplacement(Routes.order(placed.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final lines = ref.watch(cartLinesProvider);
    final subtotal = ref.watch(cartSubtotalProvider);
    final delivery = ref.watch(deliveryRulesProvider).value ?? (fee: 100, freeAbove: 2000);
    final balance = ref.watch(rewardsSummaryProvider).value?.balance ?? 0;
    final now = DateTime.now();
    final vouchers = (ref.watch(myVouchersProvider).value ?? const <Voucher>[])
        .where((v) => v.usable(now) && v.kind == 'store')
        .toList();
    final addresses = ref.watch(myAddressesProvider).value ?? const <Address>[];
    final address =
        addresses.where((a) => a.id == _addressId).firstOrNull ??
        addresses.where((a) => a.isDefault).firstOrNull ??
        addresses.firstOrNull;
    final upcoming = (ref.watch(myBookingsProvider).value ?? const <Booking>[])
        .where((b) => b.tab == BookingTab.upcoming || b.tab == BookingTab.active)
        .toList();
    final payment = _payment ?? ref.watch(accountDetailsProvider).value?.preferredPayment ?? PaymentMethod.cash;

    // Same maths as place_order() in SQL; the server's total is final.
    final voucher = vouchers.where((v) => v.id == _voucherId).firstOrNull;
    var discount = (_promo?.discountFor(subtotal) ?? 0) + (voucher?.value ?? 0);
    if (discount > subtotal) discount = subtotal;
    final maxPoints = (subtotal - discount) ~/ 5;
    final points = _usePoints ? (balance < maxPoints ? balance : maxPoints) : 0;
    final fee = subtotal >= delivery.freeAbove ? 0 : delivery.fee;
    final total = subtotal - discount - points + fee;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: l10n.cart,
              subtitle: lines.isEmpty ? null : l10n.itemsCount(ref.watch(cartCountProvider)),
            ),
            Expanded(
              child: lines.isEmpty
                  ? EmptyState(
                      icon: Icons.shopping_cart_outlined,
                      title: l10n.cartEmpty,
                      body: l10n.cartEmptyBody,
                      action: l10n.browseStore,
                      onAction: () => context.go(Routes.store),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      children: [
                        for (final line in lines)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: FixitCard(
                              color: FixitPalette.of(context).panel,
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                children: [
                                  SizedBox(width: 56, child: ProductImage(product: line.product, height: 56)),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          localized(line.product.name, line.product.nameNe, context.lang),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                        ),
                                        Text(
                                          context.npr(line.total),
                                          style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                                        ),
                                        const SizedBox(height: 4),
                                        QtyStepper(
                                          value: line.qty,
                                          max: line.product.stock < 50 ? line.product.stock : 50,
                                          onChanged: (v) => ref.read(cartProvider.notifier).setQty(line.product.id, v),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: l10n.remove,
                                    onPressed: () => ref.read(cartProvider.notifier).remove(line.product.id),
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        // Promo code
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _promoField,
                                textCapitalization: TextCapitalization.characters,
                                decoration: InputDecoration(
                                  hintText: l10n.promoCode,
                                  prefixIcon: const Icon(Icons.local_offer_outlined, size: 20),
                                  suffixIcon: _promo == null
                                      ? null
                                      : IconButton(
                                          tooltip: l10n.remove,
                                          onPressed: () => setState(() {
                                            _promo = null;
                                            _promoField.clear();
                                          }),
                                          icon: const Icon(Icons.close),
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 52,
                              child: OutlinedButton(onPressed: _applyPromo, child: Text(l10n.apply)),
                            ),
                          ],
                        ),
                        if (vouchers.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String?>(
                            initialValue: _voucherId,
                            decoration: InputDecoration(labelText: l10n.voucher),
                            items: [
                              DropdownMenuItem(value: null, child: Text(l10n.noVoucher)),
                              for (final v in vouchers)
                                DropdownMenuItem(
                                  value: v.id,
                                  child: Text('${l10n.voucherOff(context.npr(v.value))} · ${v.code}'),
                                ),
                            ],
                            onChanged: (v) => setState(() => _voucherId = v),
                          ),
                        ],
                        if (balance > 0) ...[
                          const SizedBox(height: 8),
                          FixitCard(
                            padding: EdgeInsets.zero,
                            child: SwitchListTile(
                              value: _usePoints,
                              onChanged: (v) => setState(() => _usePoints = v),
                              secondary: const Icon(Icons.stars_outlined, color: FixitColors.primary),
                              title: Text(l10n.usePoints(context.digits(balance))),
                              subtitle: Text(l10n.usePointsBody),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        // Delivery address
                        FixitCard(
                          color: FixitPalette.of(context).panel,
                          onTap: addresses.length > 1
                              ? () async {
                                  final picked = await showModalBottomSheet<String>(
                                    context: context,
                                    useRootNavigator: true,
                                    showDragHandle: true,
                                    builder: (context) => SafeArea(
                                      child: ListView(
                                        shrinkWrap: true,
                                        children: [
                                          for (final a in addresses)
                                            ListTile(
                                              leading: const Icon(Icons.place_outlined),
                                              title: Text(a.label),
                                              subtitle: Text('${a.wardTole} · ${a.landmark}'),
                                              onTap: () => Navigator.pop(context, a.id),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                  if (picked != null) setState(() => _addressId = picked);
                                }
                              : null,
                          child: Row(
                            children: [
                              const Icon(Icons.location_on_outlined, color: FixitColors.primary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l10n.deliveryAddress, style: theme.textTheme.labelSmall),
                                    Text(
                                      address == null
                                          ? l10n.addAddressFirst
                                          : '${address.wardTole} · ${address.landmark}',
                                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ),
                              if (addresses.length > 1)
                                Text(
                                  l10n.change,
                                  style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                                ),
                            ],
                          ),
                        ),
                        if (upcoming.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String?>(
                            initialValue: _bookingId,
                            isExpanded: true,
                            decoration: InputDecoration(labelText: l10n.addToMyJob, helperText: l10n.addToMyJobHelp),
                            items: [
                              DropdownMenuItem(value: null, child: Text(l10n.deliverToDoor)),
                              for (final b in upcoming)
                                DropdownMenuItem(
                                  value: b.id,
                                  child: Text(
                                    '${b.ref} · ${localized(b.serviceName, b.serviceNameNe, context.lang)}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (v) => setState(() => _bookingId = v),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Text(
                          l10n.paymentMethod,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        PaymentMethodPicker(
                          value: payment,
                          cashLabel: l10n.cashOnDelivery,
                          onChanged: (m) => setState(() => _payment = m),
                        ),
                        const SizedBox(height: 16),
                        FixitCard(
                          child: Column(
                            children: [
                              SummaryRow(label: l10n.subtotal, value: context.npr(subtotal)),
                              SummaryRow(label: l10n.deliveryFee, value: fee == 0 ? l10n.free : context.npr(fee)),
                              if (discount > 0)
                                SummaryRow(
                                  label: l10n.discount,
                                  value: '− ${context.npr(discount)}',
                                  valueColor: FixitColors.primary,
                                ),
                              if (points > 0)
                                SummaryRow(
                                  label: l10n.pointsDiscount(context.digits(points)),
                                  value: '− ${context.npr(points)}',
                                  valueColor: FixitColors.primary,
                                ),
                              const Divider(height: 16),
                              SummaryRow(
                                label: l10n.total,
                                value: context.npr(total),
                                bold: true,
                                valueColor: FixitColors.primary,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.verified_user_outlined, size: 16, color: theme.colorScheme.onSurfaceVariant),
                            const SizedBox(width: 6),
                            Flexible(child: Text(l10n.genuineGuarantee, style: theme.textTheme.bodySmall)),
                          ],
                        ),
                      ],
                    ),
            ),
            if (lines.isNotEmpty)
              BottomDock(
                child: ActionButton(
                  label: l10n.placeOrder(context.npr(total)),
                  busy: _busy,
                  onPressed: address == null
                      ? null
                      : () => _placeOrder(
                          lines: lines,
                          total: total,
                          points: points,
                          payment: payment,
                          addressId: address.id,
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
