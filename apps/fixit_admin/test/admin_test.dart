import 'package:fixit_admin/src/admin_app.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      expect(
        resolveAdminStage(configured: true, auth: user, profile: p(UserRole.admin)),
        AdminStage.staff,
      );
      expect(
        resolveAdminStage(configured: true, auth: user, profile: p(UserRole.superAdmin)),
        AdminStage.staff,
      );
      expect(
        resolveAdminStage(configured: true, auth: user, profile: p(UserRole.customer)),
        AdminStage.notStaff,
      );
      expect(
        resolveAdminStage(configured: true, auth: user, profile: p(UserRole.professional)),
        AdminStage.notStaff,
      );
      expect(
        resolveAdminStage(
          configured: true,
          auth: user,
          profile: p(UserRole.admin, AccountStatus.suspended),
        ),
        AdminStage.notStaff,
      );
    });

    test('signed out and misconfigured', () {
      expect(
        resolveAdminStage(
          configured: true,
          auth: const AsyncData(null),
          profile: const AsyncData(null),
        ),
        AdminStage.signedOut,
      );
      expect(
        resolveAdminStage(configured: false, auth: user, profile: p(UserRole.admin)),
        AdminStage.misconfigured,
      );
    });
  });

  Future<void> pump(WidgetTester tester, {AppUser? user, UserRole role = UserRole.admin}) async {
    tester.view.physicalSize = const Size(1400, 900);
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
        ],
        child: const AdminApp(),
      ),
    );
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
}
