import 'package:fixit_app/app.dart';
import 'package:fixit_app/common/maps.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

void main() {
  setUp(() => FixitTheme.useGoogleFonts = false);

  Future<(FakeAuthRepository, FakeProfileRepository)> pumpApp(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
    FakeProfileRepository? profiles,
    Size physicalSize = const Size(1080, 2400),
    bool googleEnabled = false,
  }) async {
    // A tall phone so long forms fit without scrolling in most steps.
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(prefs);
    final sp = await SharedPreferences.getInstance();
    final auth = FakeAuthRepository()..googleEnabled = googleEnabled;
    final profileRepo = profiles ?? FakeProfileRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sp),
          supabaseConfiguredProvider.overrideWithValue(true),
          authRepositoryProvider.overrideWithValue(auth),
          profileRepositoryProvider.overrideWithValue(profileRepo),
          catalogueRepositoryProvider.overrideWithValue(FakeCatalogueRepository()),
          // No GPS in tests: location is "unavailable", as when permission is refused.
          locateDeviceProvider.overrideWithValue(() async => null),
          ...customerOverrides(),
        ],
        child: const FixitApp(),
      ),
    );
    await tester.pumpAndSettle();
    return (auth, profileRepo);
  }

  /// Selects a role card, then confirms with Continue.
  Future<void> chooseRole(WidgetTester tester, String role) async {
    await tester.tap(find.text(role));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
  }

  testWidgets('new customer: onboarding → role → create account → profile → home', (tester) async {
    final (auth, profiles) = await pumpApp(tester);

    // 1. Onboarding slides, skippable.
    expect(find.text('Find a verified pro'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // 2. Role choice.
    expect(find.text('How will you use Fixit?'), findsOneWidget);
    await chooseRole(tester, 'I need a service');

    // 3. Create an account with email + password, with validation.
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    final submit = find.byKey(const ValueKey('authSubmit'));
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('email')), 'aasha@example.com');
    await tester.enterText(find.byKey(const ValueKey('password')), '123');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Use at least 6 characters'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('password')), 'aasha-pass-1');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(auth.signUps.single.email, 'aasha@example.com');
    expect(auth.signUps.single.role, UserRole.customer, reason: 'role sent as sign-up metadata');

    // 4. Signed in straight away -> router moves to profile setup by itself.
    expect(find.text('Set up your profile'), findsOneWidget);

    // 5. Profile setup validates phone and the required landmark.
    final save = find.text('Save and continue');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Enter a Nepal mobile number starting with 97 or 98'), findsOneWidget);

    Future<void> enter(String key, String text) async {
      final field = find.byKey(ValueKey(key));
      await tester.scrollUntilVisible(field, 100, scrollable: find.byType(Scrollable).first);
      await tester.enterText(field, text);
    }

    await enter('fullName', 'Aasha Sharma');
    await enter('phone', '984-123-4567');
    // Type a place; picking a suggestion fills in its service area.
    await enter('place', 'Banesh');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Baneshwor').last);
    await tester.pumpAndSettle();
    await enter('wardTole', 'Ward 10, Shantinagar');
    await enter('landmark', 'Opposite Everest Bank');

    // Optional map pin. Location is unavailable here (as when permission is
    // refused), so the picker opens on the chosen area instead.
    final pin = find.text('Pin on map');
    await tester.ensureVisible(pin);
    await tester.pumpAndSettle();
    await tester.tap(pin);
    await tester.pumpAndSettle();
    expect(find.text('Pin your location'), findsOneWidget);
    await tester.tap(find.text('Confirm location'));
    await tester.pumpAndSettle();
    expect(find.text('Move pin'), findsOneWidget);

    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    final saved = profiles.saved!;
    expect(saved.role, UserRole.customer);
    expect(saved.phone, '+9779841234567', reason: 'stored in E.164');
    expect(saved.address.areaId, 1);
    expect(saved.address.landmark, 'Opposite Everest Bank');
    expect(saved.address.lat, closeTo(27.6915, 0.0001), reason: 'pin saved with the address');
    expect(saved.address.lng, closeTo(85.3420, 0.0001));

    // 6. Customer home with categories from the catalogue + bottom nav.
    expect(find.text('Namaste, Aasha'), findsOneWidget);
    expect(find.text('Plumbing'), findsOneWidget);
    expect(find.textContaining('Baneshwor'), findsOneWidget);
    expect(find.byKey(const ValueKey('customerDock')), findsOneWidget);
  });

  testWidgets('language switch on the welcome screen shows Nepali', (tester) async {
    await pumpApp(tester, prefs: {'settings.onboardingSeen': true});
    await tester.tap(find.text('नेपाली'));
    await tester.pumpAndSettle();
    expect(find.text('मलाई सेवा चाहियो'), findsOneWidget);
  });

  testWidgets('demo password login takes an onboarded pro to the dashboard', (tester) async {
    await pumpApp(
      tester,
      prefs: {'settings.onboardingSeen': true},
      profiles: FakeProfileRepository(role: UserRole.professional, onboarded: true),
    );
    await chooseRole(tester, 'I provide services');

    await tester.enterText(find.byKey(const ValueKey('email')), 'demo.pro@fixit.test');
    await tester.enterText(find.byKey(const ValueKey('password')), 'FixitDemo2026!');
    await tester.tap(find.byKey(const ValueKey('authSubmit')));
    await tester.pumpAndSettle();

    expect(find.text('Fixit Pro'), findsOneWidget);
    expect(find.byKey(const ValueKey('proDock')), findsOneWidget);

    // Signing out (Profile tab) returns to the welcome screen.
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    final signOut = find.widgetWithText(OutlinedButton, 'Sign out');
    await tester.scrollUntilVisible(signOut, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(signOut);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('How will you use Fixit?'), findsOneWidget);
  });

  testWidgets('admin accounts are sent to the admin console notice', (tester) async {
    await pumpApp(
      tester,
      prefs: {'settings.onboardingSeen': true},
      profiles: FakeProfileRepository(role: UserRole.admin, onboarded: true),
    );
    await chooseRole(tester, 'I need a service');
    await tester.enterText(find.byKey(const ValueKey('email')), 'demo.admin@fixit.test');
    await tester.enterText(find.byKey(const ValueKey('password')), 'FixitDemo2026!');
    await tester.tap(find.byKey(const ValueKey('authSubmit')));
    await tester.pumpAndSettle();

    expect(find.text('Use the admin console'), findsOneWidget);
  });

  Future<void> demoSignIn(WidgetTester tester, {String password = 'FixitDemo2026!'}) async {
    // On small phones at large text these sit below the fold (not built yet).
    Future<void> reveal(Finder f) => tester.scrollUntilVisible(f, 100, scrollable: find.byType(Scrollable).first);
    Future<void> tap(Finder f) async {
      await reveal(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.text('I need a service'));
    // Continue sits in the fixed bottom dock, outside the scrolling list.
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    final email = find.byKey(const ValueKey('email'));
    await reveal(email);
    await tester.enterText(email, 'demo.customer@fixit.test');
    final passwordField = find.byKey(const ValueKey('password'));
    await reveal(passwordField);
    await tester.enterText(passwordField, password);
    await tap(find.byKey(const ValueKey('authSubmit')));
  }

  testWidgets('Google sign-in only shows when the server has it switched on', (tester) async {
    await pumpApp(tester, prefs: {'settings.onboardingSeen': true});
    await tester.tap(find.text('I need a service'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsNothing, reason: 'local backend: Google is off');
  });

  testWidgets('Google sign-in shows when the server enables it', (tester) async {
    await pumpApp(tester, prefs: {'settings.onboardingSeen': true}, googleEnabled: true);
    await tester.tap(find.text('I need a service'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('an unreachable server shows the offline message, not the raw error', (tester) async {
    await pumpApp(tester, prefs: {'settings.onboardingSeen': true});
    await demoSignIn(tester, password: 'offline');
    expect(find.text("You're offline. Check your connection and try again."), findsOneWidget);
    expect(find.textContaining('raw socket error'), findsNothing);
  });

  testWidgets('a wrong password gets a friendly message', (tester) async {
    await pumpApp(tester, prefs: {'settings.onboardingSeen': true});
    await demoSignIn(tester, password: 'not-my-password');
    expect(find.text('Wrong email or password. New here? Tap Create account.'), findsOneWidget);
  });

  testWidgets('demo login asks for the password when it is empty', (tester) async {
    await pumpApp(tester, prefs: {'settings.onboardingSeen': true});
    await demoSignIn(tester, password: '');
    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('a category tile opens its services with NPR price ranges', (tester) async {
    await pumpApp(tester, prefs: {'settings.onboardingSeen': true}, profiles: FakeProfileRepository(onboarded: true));
    await demoSignIn(tester);
    await tester.tap(find.text('Plumbing'));
    await tester.pumpAndSettle();
    expect(find.text('What do you need in Plumbing?'), findsOneWidget);
    expect(find.text('Leaking tap'), findsOneWidget);
    expect(find.text('रु 500 – 1,200'), findsOneWidget);
  });

  testWidgets('onboarding and home fit at 200% text on a small phone', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // 360 x 640 dp.
    await pumpApp(tester, physicalSize: const Size(900, 1600), profiles: FakeProfileRepository(onboarded: true));
    expect(tester.takeException(), isNull, reason: 'onboarding slide overflowed');

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await demoSignIn(tester);
    await tester.scrollUntilVisible(find.text('Plumbing'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Plumbing'), findsOneWidget);
    // Scroll the whole home screen; nothing may overflow at 200%.
    for (var i = 0; i < 12; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'home overflowed');
    }
  });
}
