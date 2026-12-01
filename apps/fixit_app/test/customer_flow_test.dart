import 'package:fixit_app/app.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

/// Signed-in customer journeys against in-memory fakes.
void main() {
  setUp(() => FixitTheme.useGoogleFonts = false);

  Future<void> pumpCustomer(
    WidgetTester tester, {
    FakeBookingRepository? bookings,
    FakeRecordRepository? records,
    FakeStoreRepository? store,
    FakeRewardsRepository? rewards,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'settings.onboardingSeen': true});
    final sp = await SharedPreferences.getInstance();
    final auth = FakeAuthRepository();
    await auth.signInWithPassword(email: 'demo.customer@fixit.test', password: 'FixitDemo2026!');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sp),
          supabaseConfiguredProvider.overrideWithValue(true),
          authRepositoryProvider.overrideWithValue(auth),
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository(onboarded: true)),
          catalogueRepositoryProvider.overrideWithValue(FakeCatalogueRepository()),
          ...customerOverrides(bookings: bookings, records: records, store: store, rewards: rewards),
        ],
        child: const FixitApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> startLeakingTap(WidgetTester tester) async {
    await tapText(tester, 'Plumbing');
    await tapText(tester, 'Leaking tap');
    expect(find.text('Describe the problem'), findsOneWidget);
    await tapText(tester, 'leaking');
    await tapText(tester, 'Continue');
    expect(find.text('Pick a time'), findsOneWidget);
    await tapText(tester, 'As soon as possible');
    await tapText(tester, 'Continue');
  }

  testWidgets('new customer redeems the welcome gift and books a free service', (tester) async {
    final bookings = FakeBookingRepository();
    final rewards = FakeRewardsRepository(welcomeEligible: true);
    await pumpCustomer(tester, bookings: bookings, rewards: rewards);

    expect(find.text('Welcome gift: रु 1,000 free service'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Redeem').first);
    await tester.pumpAndSettle();
    expect(rewards.welcomeClaimed, isTrue);
    expect(find.text('Your रु 1,000 free-service voucher is ready'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // let the "voucher added" message go
    await tester.pumpAndSettle();

    // At checkout the voucher covers the job; the customer pays nothing.
    await startLeakingTap(tester);
    await tapText(tester, 'Continue');
    await tapText(tester, 'Free service up to रु 1,000');
    expect(find.text('− रु 1,000'), findsOneWidget);
    expect(find.text('रु 0 – 500'), findsOneWidget, reason: '500–1,200 estimate + 300 urgent fee − 1,000');
    await tapText(tester, 'Confirm booking');
    expect(bookings.requests.single.voucherId, 'welcome-1');
  });

  testWidgets('customer can pick the Fixit Team even when independent pros are free', (tester) async {
    final bookings = FakeBookingRepository();
    await pumpCustomer(tester, bookings: bookings);

    await startLeakingTap(tester);
    expect(find.text('Ram Bahadur Thapa'), findsOneWidget, reason: 'independent pros are available');
    await tapText(tester, 'Fixit Team (our own staff)');
    await tapText(tester, 'Continue');
    expect(find.text('Employed and trained by Fixit'), findsWidgets);
    await tapText(tester, 'Confirm booking');

    final request = bookings.requests.single;
    expect(request.useFixitTeam, isTrue);
    expect(request.proId, isNull);
  });

  testWidgets('book a plumber: service → problem → ASAP → chosen pro → confirm', (tester) async {
    final bookings = FakeBookingRepository();
    await pumpCustomer(tester, bookings: bookings);

    await startLeakingTap(tester);
    expect(find.text('Choose a professional'), findsOneWidget);
    expect(find.text('Let Fixit choose the best match'), findsOneWidget);
    await tapText(tester, 'Ram Bahadur Thapa');
    await tapText(tester, 'Continue');

    expect(find.text('Review and confirm'), findsOneWidget);
    // ASAP costs extra, and the total includes it.
    expect(find.text('Urgent fee'), findsOneWidget);
    expect(find.text('+ रु 300'), findsOneWidget);
    final policy = find.textContaining('Free cancellation until a professional accepts');
    await tester.scrollUntilVisible(policy, 200, scrollable: find.byType(Scrollable).first);
    expect(policy, findsOneWidget);
    await tapText(tester, 'Confirm booking');

    final request = bookings.requests.single;
    expect(request.serviceId, fakeLeakingTap.id);
    expect(request.asap, isTrue);
    expect(request.proId, fakePro.id);
    expect(request.chips, ['leaking']);
    expect(request.addressId, 'a1');
    expect(find.text('Booking confirmed!'), findsOneWidget);
    expect(find.text('Booking ID BK-000101'), findsOneWidget);
  });

  testWidgets('no independent pro free: Fixit Team card instead of a dead end', (tester) async {
    final bookings = FakeBookingRepository(noPros: true);
    await pumpCustomer(tester, bookings: bookings);

    await startLeakingTap(tester);
    expect(find.text('Fixit Team will handle it'), findsOneWidget);
    expect(find.textContaining('No independent professional is free right now'), findsOneWidget);
    await tapText(tester, 'Accept Fixit Team');
    expect(find.text('Review and confirm'), findsOneWidget);
    await tapText(tester, 'Confirm booking');

    expect(bookings.requests.single.useFixitTeam, isTrue);
    expect(find.text('Employed and trained by Fixit'), findsWidgets);
  });

  testWidgets('store: add to cart, use points, place a cash order', (tester) async {
    final store = FakeStoreRepository();
    await pumpCustomer(tester, store: store);

    await tester.tap(find.byTooltip('Store'));
    await tester.pumpAndSettle();
    expect(find.text('Chrome bib tap'), findsOneWidget);
    await tester.tap(find.byTooltip('Add to cart').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'View cart');

    expect(find.text('Cart'), findsWidgets);
    await tapText(tester, 'Use my points (250 available)');
    await tapText(tester, 'Cash on delivery');
    // 650 + 100 delivery − 130 points (20% cap) = 620
    expect(find.text('Place order (रु 620)'), findsOneWidget);
    await tapText(tester, 'Place order (रु 620)');

    final order = store.orders.single;
    expect(order.lines.single.product.id, fakeTap.id);
    expect(order.payment, PaymentMethod.cash);
    expect(order.points, 130);
    expect(find.text('Order placed'), findsOneWidget);
  });

  testWidgets('records: claim an active warranty from the record', (tester) async {
    final now = DateTime.now();
    final record = ServiceRecord(
      id: 'r-1',
      bookingId: 'b-9',
      bookingRef: 'BK-000009',
      invoiceNo: 'FX-2026-000010',
      serviceId: 11,
      serviceName: 'Pipe burst',
      categoryId: 1,
      categoryIcon: 'plumbing',
      categoryName: 'Plumbing',
      pro: fakePro,
      completedAt: now.subtract(const Duration(days: 20)),
      warrantyExpiresAt: now.add(const Duration(days: 40)),
      warrantyDays: 60,
      labourCharge: 1800,
      total: 1800,
    );
    final records = FakeRecordRepository(records: [record]);
    await pumpCustomer(tester, records: records);

    await tester.tap(find.byTooltip('Bookings'));
    await tester.pumpAndSettle();
    await tapText(tester, 'All records');
    expect(find.text('Pipe burst'), findsOneWidget);
    expect(find.text('Warranty active · 40 days left'), findsOneWidget);
    await tapText(tester, 'Pipe burst');
    await tapText(tester, 'Claim warranty');

    await tester.enterText(find.byType(TextField).first, 'The joint is leaking again');
    await tester.pumpAndSettle();
    await tapText(tester, 'Submit claim');

    expect(records.claims.single.recordId, 'r-1');
    expect(records.claims.single.description, 'The joint is leaking again');
    expect(find.text('Claim sent'), findsOneWidget);
  });

  testWidgets('dock follows the Figma order and every tab opens', (tester) async {
    await pumpCustomer(tester);
    for (final (tab, title) in [
      ('Store', 'Shop Essentials'),
      ('Bookings', 'My Bookings'),
      ('Rewards', 'Fixit Rewards'),
      ('Profile', 'My Profile'),
    ]) {
      await tester.tap(find.byTooltip(tab));
      await tester.pumpAndSettle();
      expect(find.text(title), findsWidgets, reason: '$tab tab');
      expect(tester.takeException(), isNull);
    }
  });
}
