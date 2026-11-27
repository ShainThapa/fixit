import 'package:fixit_admin/src/admin_app.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixit_admin/src/data/admin_api.dart';
import 'package:fixit_admin/src/sections/system.dart';

import 'fake_admin_api.dart';

class _FakeAuth implements AuthRepository {
  AppUser? user;
  @override
  Stream<AppUser?> authStateChanges() => Stream.value(user);
  @override
  AppUser? get currentUser => user;
  @override
  Future<void> sendEmailOtp(String email, {UserRole? role}) async {}
  @override
  Future<void> verifyEmailOtp({required String email, required String code}) async {}
  @override
  Future<void> signInWithGoogle() async {}

  @override
  Future<bool> isGoogleEnabled() async => false;

  @override
  Future<bool> signUpWithPassword({required String email, required String password, UserRole? role}) async => true;
  @override
  Future<void> signInWithPassword({required String email, required String password}) async =>
      throw const AuthFailure('Invalid login credentials');
  @override
  Future<void> signOut() async {}
}

class _FakeProfiles implements ProfileRepository {
  _FakeProfiles(this.role);
  final UserRole role;
  @override
  Future<Profile?> fetchProfile(String userId) async =>
      Profile(id: userId, role: role, fullName: 'Kiran Neupane', onboardedAt: DateTime(2026));
  @override
  Future<Professional?> fetchProfessional(String userId) async => null;
  @override
  Future<List<Address>> fetchAddresses(String userId) async => const [];
  @override
  Future<void> completeOnboarding(OnboardingData data) async {}
  @override
  Future<void> updateLanguage(String userId, String languageCode) async {}
}

void main() {
  setUp(() => FixitTheme.useGoogleFonts = false);

  group('resolveAdminStage', () {
    const user = AsyncData<AppUser?>(AppUser(id: 'u'));
    AsyncValue<Profile?> p(UserRole r, [AccountStatus s = AccountStatus.active]) =>
        AsyncData(Profile(id: 'u', role: r, status: s));

    test('only active admins and super admins get in', () {
      expect(resolveAdminStage(configured: true, auth: user, profile: p(UserRole.admin)), AdminStage.staff);
      expect(resolveAdminStage(configured: true, auth: user, profile: p(UserRole.superAdmin)), AdminStage.staff);
      expect(resolveAdminStage(configured: true, auth: user, profile: p(UserRole.customer)), AdminStage.notStaff);
      expect(resolveAdminStage(configured: true, auth: user, profile: p(UserRole.professional)), AdminStage.notStaff);
      expect(
        resolveAdminStage(configured: true, auth: user, profile: p(UserRole.admin, AccountStatus.suspended)),
        AdminStage.notStaff,
      );
    });

    test('signed out and misconfigured', () {
      expect(
        resolveAdminStage(configured: true, auth: const AsyncData(null), profile: const AsyncData(null)),
        AdminStage.signedOut,
      );
      expect(resolveAdminStage(configured: false, auth: user, profile: p(UserRole.admin)), AdminStage.misconfigured);
    });
  });

  Future<FakeAdminApi> pump(WidgetTester tester, {AppUser? user, UserRole role = UserRole.admin}) async {
    final api = FakeAdminApi();
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          supabaseConfiguredProvider.overrideWithValue(true),
          authRepositoryProvider.overrideWithValue(_FakeAuth()..user = user),
          profileRepositoryProvider.overrideWithValue(_FakeProfiles(role)),
          adminApiProvider.overrideWithValue(api),
        ],
        child: const AdminApp(),
      ),
    );
    await tester.pumpAndSettle();
    return api;
  }

  Future<void> open(WidgetTester tester, String section) async {
    await tester.tap(find.text(section).first);
    await tester.pumpAndSettle();
  }

  testWidgets('login shows the error from a failed sign-in', (tester) async {
    await pump(tester);
    expect(find.text('Fixit Admin'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'x@fixit.test');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'wrong');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid login credentials'), findsOneWidget);
  });

  testWidgets('admin sees the sidebar; Settings is super-admin only', (tester) async {
    await pump(tester, user: const AppUser(id: 'a'));
    expect(find.text('Verification'), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('super admin also sees Settings', (tester) async {
    await pump(
      tester,
      user: const AppUser(id: 's'),
      role: UserRole.superAdmin,
    );
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('a customer account is turned away', (tester) async {
    await pump(
      tester,
      user: const AppUser(id: 'c'),
      role: UserRole.customer,
    );
    expect(find.text('This account is not a Fixit admin.'), findsOneWidget);
  });

  testWidgets('dashboard shows the 4 key metrics and the action-required items', (tester) async {
    await pump(tester, user: const AppUser(id: 'a'));
    expect(find.text('Total customers'), findsOneWidget);
    expect(find.text('Pending verifications'), findsOneWidget);
    expect(find.text('Professional KYC verification'), findsOneWidget);
    expect(find.text('Drain cleaner granules 500 g'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('verification: approve sends the ticked badges', (tester) async {
    final api = await pump(tester, user: const AppUser(id: 'a'));
    await open(tester, 'Verification');
    expect(find.text('Nabin Poudel'), findsWidgets);
    await tester.tap(find.widgetWithText(FilledButton, 'Approve'));
    await tester.pumpAndSettle();
    final call = api.calls.lastWhere((c) => c.$1 == 'admin_decide_verification');
    expect(call.$2['p_decision'], 'approved');
    expect(call.$2['p_badges'], containsAll(['id_verified', 'trade_certified']));
  });

  testWidgets('customers: search the table and suspend with a justification', (tester) async {
    final api = await pump(tester, user: const AppUser(id: 'a'));
    await open(tester, 'Customers');
    await tester.enterText(find.widgetWithText(TextField, 'Search').first, 'nobody');
    await tester.pumpAndSettle();
    expect(find.text('Nothing here'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Search').first, 'aasha');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aasha Sharma').first);
    await tester.pumpAndSettle();
    expect(find.text('TOTAL SPEND'), findsOneWidget);
    await tester.ensureVisible(find.text('Flag & suspend account'));
    await tester.tap(find.text('Flag & suspend account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Abusive to professionals');
    await tester.tap(find.widgetWithText(FilledButton, 'Suspend'));
    await tester.pumpAndSettle();
    final call = api.calls.lastWhere((c) => c.$1 == 'admin_set_account_status');
    expect(call.$2, {'p_user': 'c-1', 'p_status': 'suspended', 'p_reason': 'Abusive to professionals'});
  });

  testWidgets('every section opens without errors', (tester) async {
    await pump(
      tester,
      user: const AppUser(id: 's'),
      role: UserRole.superAdmin,
    );
    for (final s in [
      'Verification',
      'Dispatch',
      'Bookings',
      'Professionals',
      'Customers',
      'Claims & disputes',
      'Catalogue',
      'Store',
      'Rewards & promos',
      'Payouts',
      'Content',
      'User study',
      'Audit log',
      'Settings',
      'Dashboard',
    ]) {
      await open(tester, s);
      expect(tester.takeException(), isNull, reason: s);
    }
  });

  test('SUS scoring follows the standard formula', () {
    expect(susScore([5, 1, 5, 1, 5, 1, 5, 1, 5, 1]), 100);
    expect(susScore([1, 5, 1, 5, 1, 5, 1, 5, 1, 5]), 0);
    expect(susScore([4, 2, 5, 1, 4, 2, 5, 1, 4, 2]), 85);
    expect(median([70, 85, 90]), 85);
    expect(median([60, 80]), 70);
  });
}
