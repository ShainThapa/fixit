import 'package:fixit_app/app.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

/// Signed-in professional journeys against in-memory fakes.
void main() {
  setUp(() => FixitTheme.useGoogleFonts = false);

  Future<void> pumpPro(WidgetTester tester, FakeProRepository pro) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'settings.onboardingSeen': true});
    final sp = await SharedPreferences.getInstance();
    final auth = FakeAuthRepository();
    await auth.signInWithPassword(email: 'demo.pro@fixit.test', password: 'FixitDemo2026!');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sp),
          supabaseConfiguredProvider.overrideWithValue(true),
          authRepositoryProvider.overrideWithValue(auth),
          profileRepositoryProvider.overrideWithValue(
            FakeProfileRepository(role: UserRole.professional, onboarded: true),
          ),
          catalogueRepositoryProvider.overrideWithValue(FakeCatalogueRepository()),
          ...customerOverrides(pro: pro),
        ],
        child: const FixitApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    expect(find.text(text), findsWidgets, reason: 'looking for "$text"');
    final f = find.text(text).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String tooltip) async {
    await tester.tap(find.byTooltip(tooltip).first);
    await tester.pumpAndSettle();
  }

  testWidgets('accept a request: confirm sheet → appointment confirmed', (tester) async {
    final pro = FakeProRepository();
    await pumpPro(tester, pro);

    await openTab(tester, 'Requests');
    expect(find.text('Customer requests'), findsOneWidget);
    expect(find.text('Motor / pump repair'), findsOneWidget);
    expect(find.text('रु 1,020 – 3,400'), findsOneWidget, reason: 'payout after commission');
    await tapText(tester, 'Accept');

    expect(find.text('Confirm booking acceptance'), findsOneWidget);
    final confirm = find.widgetWithText(FilledButton, 'Confirm booking');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull, reason: 'needs the commitment tick');
    await tester.scrollUntilVisible(find.byType(Checkbox), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(pro.responses.single.accept, isTrue);
    expect(find.text('Appointment confirmed!'), findsOneWidget);
  });

  testWidgets('reject a request with a reason', (tester) async {
    final pro = FakeProRepository();
    await pumpPro(tester, pro);
    await openTab(tester, 'Requests');
    await tapText(tester, 'Reject');
    await tapText(tester, 'Too far');
    await tapText(tester, 'Reject request');
    expect(pro.responses.single.accept, isFalse);
    expect(pro.responses.single.reason, RejectReason.tooFar);
  });

  testWidgets('job steps: start travel → arrived → start work → completion form', (tester) async {
    final pro = FakeProRepository(
      requests: [],
      jobs: [fakeProJob(status: BookingStatus.accepted, offer: OfferStatus.accepted)],
    );
    await pumpPro(tester, pro);

    await openTab(tester, 'Bookings');
    await tapText(tester, 'Motor / pump repair');
    await tapText(tester, 'Start travel · On my way');
    await tapText(tester, "I've arrived");
    await tapText(tester, 'Start work');
    expect(pro.statuses, ['on_the_way', 'arrived', 'in_progress']);

    await tapText(tester, 'Complete job');
    expect(find.text('Scope of work'), findsOneWidget);
    await tapText(tester, 'no pressure');
    await tester.enterText(find.byKey(const ValueKey('labour')), '1500');
    await tester.pumpAndSettle();
    // No "after" photo yet: the form refuses to submit.
    await tapText(tester, 'Complete job & create invoice');
    expect(find.text('Add at least one "after" photo'), findsOneWidget);
    expect(pro.completions, isEmpty);
  });

  testWidgets('availability: turn Saturday on and save', (tester) async {
    final pro = FakeProRepository();
    await pumpPro(tester, pro);
    await tapText(tester, 'Availability');
    expect(find.text('Weekly hours'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Saturday'), 200, scrollable: find.byType(Scrollable).first);
    final saturday = find.ancestor(of: find.text('Saturday'), matching: find.byType(Row)).first;
    await tester.ensureVisible(saturday);
    await tester.tap(find.descendant(of: saturday, matching: find.byType(Switch)));
    await tester.pumpAndSettle();
    await tapText(tester, 'Save availability');
    expect(pro.savedRanges!.where((r) => r.weekday == 6), hasLength(1));
    expect(pro.savedRanges, hasLength(7));
  });

  testWidgets('verification: trades + areas, documents, submit', (tester) async {
    final pro = FakeProRepository(verification: VerificationStatus.draft, requests: []);
    await pumpPro(tester, pro);
    expect(find.textContaining('Not submitted yet'), findsOneWidget);
    await tapText(tester, 'Get verified');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Plumbing');
    // Places are typed: a suggestion adds the place with its service area.
    final place = find.byKey(const ValueKey('proPlace'));
    await tester.ensureVisible(place);
    await tester.enterText(place, 'Shanti');
    await tester.pumpAndSettle();
    await tapText(tester, 'Shantinagar');
    await tapText(tester, 'Continue');
    expect(pro.cats, {1});
    expect(pro.areas, {1});
    expect(pro.places, const [ProPlace(name: 'Shantinagar', areaId: 1)]);
    expect(find.text('Upload documents'), findsWidgets);
    // Uploading needs the camera/gallery; simulate the three required files.
    for (final t in DocumentType.values.where((t) => t.required)) {
      pro.docs[t.code] = 'p';
    }
    // Step back and forward: saving the trades step re-reads the documents.
    await tester.tap(find.byTooltip('Back').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Continue');
    await tapText(tester, 'Submit for review');
    expect(pro.submitted, isTrue);
  });

  testWidgets('Fixit Team member: assigned jobs and work log, no offers', (tester) async {
    final pro = FakeProRepository(
      team: true,
      requests: [],
      jobs: [fakeProJob(status: BookingStatus.accepted, offer: null)],
    );
    await pumpPro(tester, pro);
    expect(find.byTooltip('Assigned'), findsOneWidget);
    expect(find.byTooltip('Work log'), findsOneWidget);
    await openTab(tester, 'Assigned');
    expect(find.text('Assigned jobs'), findsOneWidget);
    await openTab(tester, 'Work log');
    expect(find.text('Work log'), findsWidgets);
  });

  testWidgets('every pro tab opens without errors', (tester) async {
    await pumpPro(tester, FakeProRepository());
    for (final tab in ['Requests', 'Bookings', 'Earnings', 'Profile', 'Home']) {
      await openTab(tester, tab);
      expect(tester.takeException(), isNull, reason: tab);
    }
  });

  testWidgets('verified pro: pick specific services, and areas change only via admin request', (tester) async {
    final pro = FakeProRepository()
      ..cats = {1}
      ..areas = {1};
    await pumpPro(tester, pro);
    await openTab(tester, 'Profile');
    await tapText(tester, 'Pro profile');

    // Specific services inside the Plumbing trade.
    await tapText(tester, 'Leaking tap');

    // Areas are read-only for a verified pro; changes go to an admin.
    expect(find.text("You're verified, so area changes need admin approval."), findsOneWidget);
    expect(find.byType(FilterChip).evaluate().where((e) => (e.widget as FilterChip).label is Text &&
        ((e.widget as FilterChip).label as Text).data == 'Thamel'), isEmpty);
    await tapText(tester, 'Request area change');
    // The current area shows as a place; add a known place and a new one.
    expect(find.text('Baneshwor'), findsWidgets);
    await tester.enterText(find.byKey(const ValueKey('proPlace')), 'Tham');
    await tester.pumpAndSettle();
    await tapText(tester, 'Thamel');
    await tester.enterText(find.byKey(const ValueKey('proPlace')), 'Naya Basti');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('proPlaceNearest')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Baneshwor, Kathmandu').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Add place');
    await tapText(tester, 'Send request');
    expect(pro.areaRequest?.places, const [
      ProPlace(name: 'Baneshwor', areaId: 1),
      ProPlace(name: 'Thamel', areaId: 2),
      ProPlace(name: 'Naya Basti', areaId: 1),
    ]);
    expect(pro.areas, {1}, reason: 'nothing changes until an admin approves');

    // Back on the profile (once the "request sent" message has gone, as it
    // covers the button): saving keeps the picked service.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapText(tester, 'Save');
    expect(pro.services, {11});
    expect(pro.areas, {1});
  });

  testWidgets('independent pro sees progress to the 30-job bonus, then that it is earned', (tester) async {
    final pro = FakeProRepository();
    await pumpPro(tester, pro);
    await tester.scrollUntilVisible(find.textContaining('bonus at 30 jobs'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('रु 3,000 bonus at 30 jobs'), findsOneWidget);
    expect(find.text('30 of 30 jobs done'), findsOneWidget, reason: 'the fake pro has 214 jobs');
  });

  testWidgets('pro with the bonus awarded sees it earned', (tester) async {
    final pro = FakeProRepository()..awardedBonuses = [3000];
    await pumpPro(tester, pro);
    await tester.scrollUntilVisible(find.text('Bonus earned: रु 3,000'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text("Well done! It's added to your next payout."), findsOneWidget);
  });
}
