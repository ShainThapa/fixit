import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';

/// Result of an online payment attempt.
enum PaymentOutcome { succeeded, failed, cancelled }

/// The seam where real eSewa / Khalti SDKs plug in later. The app uses
/// [QrPaymentProvider]; [MockPaymentProvider] is kept for demos and tests.
abstract interface class PaymentProvider {
  Future<({PaymentOutcome outcome, String? reference})> pay(
    BuildContext context, {
    required PaymentMethod method,
    required int amount,
    required String description,
  });
}

/// Shows a clearly-labelled demo sheet where the tester decides whether the
/// payment succeeds or fails.
class MockPaymentProvider implements PaymentProvider {
  const MockPaymentProvider();

  @override
  Future<({PaymentOutcome outcome, String? reference})> pay(
    BuildContext context, {
    required PaymentMethod method,
    required int amount,
    required String description,
  }) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final outcome = await showModalBottomSheet<PaymentOutcome>(
      context: context,
      useRootNavigator: true,
      isDismissible: false,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: _brand(method).withValues(alpha: 0.12),
                child: Icon(Icons.account_balance_wallet_outlined, color: _brand(method)),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.payWith(paymentLabel(context, method)),
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(context.npr(amount), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(description, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: FixitPalette.of(context).warningContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(l10n.demoPaymentNote, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, PaymentOutcome.succeeded),
                  child: Text(l10n.demoPaySuccess),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, PaymentOutcome.failed),
                  child: Text(l10n.demoPayFail),
                ),
              ),
              TextButton(onPressed: () => Navigator.pop(context, PaymentOutcome.cancelled), child: Text(l10n.cancel)),
            ],
          ),
        ),
      ),
    );
    final result = outcome ?? PaymentOutcome.cancelled;
    return (
      outcome: result,
      reference: result == PaymentOutcome.succeeded
          ? 'MOCK-${method.name.toUpperCase()}-${DateTime.now().millisecondsSinceEpoch}'
          : null,
    );
  }

  static Color _brand(PaymentMethod m) => switch (m) {
    PaymentMethod.esewa => const Color(0xFF41A124),
    PaymentMethod.khalti => const Color(0xFF5C2D91),
    PaymentMethod.cash => FixitColors.primary,
  };
}

/// Fixit's own eSewa and Khalti QR codes (static: the payer types the amount).
String paymentQrAsset(PaymentMethod m) => switch (m) {
  PaymentMethod.esewa => 'assets/payments/esewa_qr.png',
  PaymentMethod.khalti => 'assets/payments/khalti_qr.png',
  PaymentMethod.cash => throw ArgumentError('Cash has no QR code'),
};

/// Pays by scanning Fixit's eSewa or Khalti QR code. The QR codes are static,
/// so the app can't see the payment: the customer confirms with "I've paid"
/// and the reference records which wallet they used, for Fixit to reconcile.
class QrPaymentProvider implements PaymentProvider {
  const QrPaymentProvider();

  @override
  Future<({PaymentOutcome outcome, String? reference})> pay(
    BuildContext context, {
    required PaymentMethod method,
    required int amount,
    required String description,
  }) async {
    final paidWith = await showModalBottomSheet<PaymentMethod>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _QrPaySheet(initial: method, amount: amount, description: description),
    );
    if (paidWith == null) return (outcome: PaymentOutcome.cancelled, reference: null);
    return (
      outcome: PaymentOutcome.succeeded,
      reference: 'QR-${paidWith.name.toUpperCase()}-${DateTime.now().millisecondsSinceEpoch}',
    );
  }
}

/// Both wallets' QR codes behind an eSewa / Khalti switch, starting on the
/// wallet the customer picked. Returns the wallet used, or null if cancelled.
class _QrPaySheet extends StatefulWidget {
  const _QrPaySheet({required this.initial, required this.amount, required this.description});
  final PaymentMethod initial;
  final int amount;
  final String description;

  @override
  State<_QrPaySheet> createState() => _QrPaySheetState();
}

class _QrPaySheetState extends State<_QrPaySheet> {
  late PaymentMethod _method = widget.initial == PaymentMethod.cash ? PaymentMethod.esewa : widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final label = paymentLabel(context, _method);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.qrPayTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              context.npr(widget.amount),
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(widget.description, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            SegmentedButton<PaymentMethod>(
              showSelectedIcon: false,
              segments: [
                for (final m in [PaymentMethod.esewa, PaymentMethod.khalti])
                  ButtonSegment(value: m, label: Text(paymentLabel(context, m))),
              ],
              selected: {_method},
              onSelectionChanged: (s) => setState(() => _method = s.first),
            ),
            const SizedBox(height: 12),
            PaymentQrCode(method: _method),
            const SizedBox(height: 12),
            Text(l10n.qrPaySteps(label), textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(l10n.qrPayExact, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: () => Navigator.pop(context, _method), child: Text(l10n.qrPaid)),
            ),
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ],
        ),
      ),
    );
  }
}

/// One wallet's QR code on a white card (QR scanners need the light quiet
/// zone, also in dark mode).
class PaymentQrCode extends StatelessWidget {
  const PaymentQrCode({super.key, required this.method, this.size = 240});
  final PaymentMethod method;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: FixitColors.outlineSoft),
      ),
      child: Image.asset(
        paymentQrAsset(method),
        width: size,
        height: size,
        filterQuality: FilterQuality.none, // keep module edges sharp
        semanticLabel: context.l10n.qrCodeLabel(paymentLabel(context, method)),
      ),
    );
  }
}

final paymentProviderProvider = Provider<PaymentProvider>((ref) => const QrPaymentProvider());

String paymentLabel(BuildContext context, PaymentMethod m) => switch (m) {
  PaymentMethod.cash => context.l10n.payCash,
  PaymentMethod.esewa => context.l10n.payEsewa,
  PaymentMethod.khalti => context.l10n.payKhalti,
};

IconData paymentIcon(PaymentMethod m) => switch (m) {
  PaymentMethod.cash => Icons.payments_outlined,
  PaymentMethod.esewa => Icons.account_balance_wallet_outlined,
  PaymentMethod.khalti => Icons.wallet_outlined,
};

/// Three selectable payment tiles (Figma: "FixIt Pay / Cash on Del. / Card").
class PaymentMethodPicker extends StatelessWidget {
  const PaymentMethodPicker({super.key, required this.value, required this.onChanged, this.cashLabel});
  final PaymentMethod value;
  final ValueChanged<PaymentMethod> onChanged;
  final String? cashLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        for (final m in PaymentMethod.values) ...[
          if (m != PaymentMethod.values.first) const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              selected: m == value,
              inMutuallyExclusiveGroup: true,
              button: true,
              child: Material(
                color: m == value ? FixitColors.mint.withValues(alpha: 0.2) : theme.colorScheme.surfaceContainerLowest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: m == value ? theme.colorScheme.primary : FixitColors.outlineSoft,
                    width: m == value ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onChanged(m),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 64),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(paymentIcon(m), size: 20, color: m == value ? theme.colorScheme.primary : null),
                          const SizedBox(height: 4),
                          Text(
                            m == PaymentMethod.cash && cashLabel != null ? cashLabel! : paymentLabel(context, m),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
