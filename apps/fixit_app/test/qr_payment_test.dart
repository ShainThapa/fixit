import 'package:fixit_app/features/store/mock_payment.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() => FixitTheme.useGoogleFonts = false);

  /// Opens the QR sheet for [method] and returns a getter for the result.
  Future<({PaymentOutcome outcome, String? reference})? Function()> openSheet(
    WidgetTester tester,
    PaymentMethod method,
  ) async {
    ({PaymentOutcome outcome, String? reference})? result;
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: FixitTheme.light(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => result = await const QrPaymentProvider().pay(
                context,
                method: method,
                amount: 1500,
                description: 'Store order',
              ),
              child: const Text('Pay'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Pay'));
    await tester.pumpAndSettle();
    return () => result;
  }

  Finder qrImage(String asset) => find.byWidgetPredicate(
    (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == asset,
  );

  testWidgets('shows the chosen wallet QR and can switch to the other one', (tester) async {
    final result = await openSheet(tester, PaymentMethod.esewa);
    expect(qrImage('assets/payments/esewa_qr.png'), findsOneWidget);
    expect(find.bySemanticsLabel('eSewa QR code'), findsOneWidget);

    await tester.tap(find.text('Khalti'));
    await tester.pumpAndSettle();
    expect(qrImage('assets/payments/khalti_qr.png'), findsOneWidget);
    expect(qrImage('assets/payments/esewa_qr.png'), findsNothing);

    await tester.tap(find.text("I've paid"));
    await tester.pumpAndSettle();
    expect(result()!.outcome, PaymentOutcome.succeeded);
    expect(
      result()!.reference,
      startsWith('QR-KHALTI-'),
      reason: 'records the wallet actually used',
    );
  });

  testWidgets('cancel returns cancelled with no reference', (tester) async {
    final result = await openSheet(tester, PaymentMethod.khalti);
    expect(qrImage('assets/payments/khalti_qr.png'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result()!.outcome, PaymentOutcome.cancelled);
    expect(result()!.reference, isNull);
  });
}
