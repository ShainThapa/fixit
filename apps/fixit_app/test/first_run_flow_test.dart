import 'package:fixit_app/app.dart';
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
  }) async {
    // A tall phone so long forms fit without scrolling in most steps.
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(prefs);
    final sp = await SharedPreferences.getInstance();
    final auth = FakeAuthRepository();
    final profileRepo = profiles ?? FakeProfileRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sp),
          supabaseConfiguredProvider.overrideWithValue(true),
          authRepositoryProvider.overrideWithValue(auth),
          profileRepositoryProvider.overrideWithValue(profileRepo),
          catalogueRepositoryProvider.overrideWithValue(FakeCatalogueRepository()),
        ],
        child: const FixitApp(),
      ),
    );
    await tester.pumpAndSettle();
    return (auth, profileRepo);
  }

  testWidgets('new customer: onboarding → role → email code → profile → home', (tester) async {
    final (auth, profiles) = await pumpApp(tester);

    // 1. Onboarding slides, skippable.
    expect(find.text('Find a verified pro'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // 2. Role choice.
    expect(find.text('How will you use Fixit?'), findsOneWidget);
    await tester.tap(find.text('I need a service'));
    await tester.pumpAndSettle();

    // 3. Email sign-in with validation.
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'aasha@example.com');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    expect(auth.sentCodes.single.email, 'aasha@example.com');
    expect(auth.sentCodes.single.role, UserRole.customer, reason: 'role sent as sign-up metadata');

    // 4. Verify code -> router moves to profile setup by itself.
    expect(find.textContaining('aasha@example.com'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '123456');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text('Set up your profile'), findsOneWidget);

    // 5. Profile setup validates phone and the required landmark.
    final save = find.text('Save and continue');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Enter a Nepal mobile number starting with 97 or 98'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Full name'), 'Aasha Sharma');
    await tester.enterText(find.widgetWithText(TextFormField, 'Mobile number'), '984-123-4567');
    await tester.tap(find.widgetWithText(DropdownButtonFormField<int>, 'Area'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Baneshwor').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ward / tole'),
      'Ward 10, Shantinagar',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Landmark *'),
      'Opposite Everest Bank',
    );
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    final saved = profiles.saved!;
    expect(saved.role, UserRole.customer);
    expect(saved.phone, '+9779841234567', reason: 'stored in E.164');
    expect(saved.address.areaId, 1);
    expect(saved.address.landmark, 'Opposite Everest Bank');

    // 6. Customer home with categories from the catalogue + bottom nav.
    expect(find.text('Namaste, Aasha'), findsOneWidget);
    expect(find.text('Plumbing'), findsOneWidget);
    expect(find.textContaining('Baneshwor'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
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
    await tester.tap(find.text('I provide services'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'demo.pro@fixit.test');
    await tester.tap(find.text('Demo account (testing only)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'FixitDemo2026!');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.textContaining('Not submitted yet'), findsOneWidget);

    // Signing out returns to the welcome screen.
    final signOut = find.text('Sign out');
    await tester.ensureVisible(signOut);
    await tester.tap(signOut);
    await tester.pumpAndSettle();
    expect(find.text('How will you use Fixit?'), findsOneWidget);
  });

  testWidgets('admin accounts are sent to the admin console notice', (tester) async {
    await pumpApp(
      tester,
      prefs: {'settings.onboardingSeen': true},
      profiles: FakeProfileRepository(role: UserRole.admin, onboarded: true),
    );
    await tester.tap(find.text('I need a service'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'demo.admin@fixit.test');
    await tester.tap(find.text('Demo account (testing only)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'FixitDemo2026!');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Use the admin console'), findsOneWidget);
  });

  Future<void> demoSignIn(WidgetTester tester, {String password = 'FixitDemo2026!'}) async {
    // On small phones at large text these sit below the fold (not built yet).
    Future<void> reveal(Finder f) =>
        tester.scrollUntilVisible(f, 100, scrollable: find.byType(Scrollable).first);
    Future<void> tap(Finder f) async {
      await reveal(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.text('I need a service'));
    await tester.enterText(find.byType(TextFormField).first, 'demo.customer@fixit.test');
    await tap(find.text('Demo account (testing only)'));
    final passwordField = find.widgetWithText(TextFormField, 'Password');
    await reveal(passwordField);
    await tester.enterText(passwordField, password);
    await tap(find.widgetWithText(OutlinedButton, 'Sign in'));
  }

  testWidgets('demo login asks for the password when it is empty', (tester) async {
    await pumpApp(tester, prefs: {'settings.onboardingSeen': true});
    await demoSignIn(tester, password: '');
    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('category tiles say booking is coming instead of doing nothing', (tester) async {
    await pumpApp(
      tester,
      prefs: {'settings.onboardingSeen': true},
      profiles: FakeProfileRepository(onboarded: true),
    );
    await demoSignIn(tester);
    await tester.tap(find.text('Plumbing'));
    await tester.pump();
    expect(find.text('Coming in phase 2'), findsOneWidget);
  });

  testWidgets('onboarding and home fit at 200% text on a small phone', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // 360 x 640 dp.
    await pumpApp(
      tester,
      physicalSize: const Size(900, 1600),
      profiles: FakeProfileRepository(onboarded: true),
    );
    expect(tester.takeException(), isNull, reason: 'onboarding slide overflowed');

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await demoSignIn(tester);
    expect(find.text('Plumbing'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'home overflowed');
  });
}
