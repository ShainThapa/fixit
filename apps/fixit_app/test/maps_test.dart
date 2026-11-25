import 'package:fixit_app/app.dart';
import 'package:fixit_app/common/maps.dart';
import 'package:fixit_app/features/profile/presentation/account_screens.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

/// Map features: pinning an address, choosing a pro on the map, and the
/// valley check.
void main() {
  setUp(() => FixitTheme.useGoogleFonts = false);

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  test('valley check', () {
    expect(inValley(valleyCentre), isTrue);
    expect(inValley(const GeoPoint(27.67, 85.43)), isTrue); // Bhaktapur
    expect(inValley(const GeoPoint(28.21, 83.98)), isFalse); // Pokhara
  });

  testWidgets('address form: pin the house on the map and save it', (tester) async {
    phone(tester);
    final account = FakeAccountRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accountRepositoryProvider.overrideWithValue(account),
          catalogueRepositoryProvider.overrideWithValue(FakeCatalogueRepository()),
        ],
        child: MaterialApp.router(
          theme: FixitTheme.light(),
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            initialLocation: '/form',
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const Scaffold(body: Text('addresses')),
                routes: [
                  GoRoute(
                    path: 'form',
                    builder: (_, _) => const AddressFormScreen(
                      address: Address(
                        id: 'a1',
                        district: District.kathmandu,
                        areaId: 1,
                        wardTole: 'Ward 10',
                        landmark: 'Opposite Everest Bank',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pin on map'), findsOneWidget);
    await tapText(tester, 'Pin on map');
    expect(find.text('Pin your location'), findsOneWidget);
    await tapText(tester, 'Confirm location');

    // Back on the form with a preview and the pin actions.
    expect(find.text('Move pin'), findsOneWidget);
    expect(find.text('Remove pin'), findsOneWidget);
    await tapText(tester, 'Save');
    final saved = account.savedAddresses.single;
    // The picker starts at the chosen area's centre (Baneshwor).
    expect(saved.lat, closeTo(27.6915, 0.0001));
    expect(saved.lng, closeTo(85.3420, 0.0001));
  });

  testWidgets('choose a pro on the map', (tester) async {
    phone(tester);
    final bookings = FakeBookingRepository();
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
          ...customerOverrides(bookings: bookings),
        ],
        child: const FixitApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tapText(tester, 'Plumbing');
    await tapText(tester, 'Leaking tap');
    await tapText(tester, 'leaking');
    await tapText(tester, 'Continue');
    await tapText(tester, 'As soon as possible');
    await tapText(tester, 'Continue');

    await tapText(tester, 'Map');
    expect(find.textContaining("base area, not their home"), findsOneWidget);
    await tester.tap(find.byTooltip('Ram Bahadur Thapa'));
    await tester.pumpAndSettle();
    expect(find.text('Ram Bahadur Thapa'), findsWidgets);
    await tapText(tester, 'Continue');
    await tapText(tester, 'Confirm booking');
    expect(bookings.requests.single.proId, fakePro.id);
  });
}
