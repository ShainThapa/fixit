import 'package:fixit_app/router/app_stage.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const user = AppUser(id: 'u1', email: 'a@b.np');
  Profile profile(UserRole role, {bool onboarded = true}) =>
      Profile(id: 'u1', role: role, onboardedAt: onboarded ? DateTime(2026) : null);

  AppStage stage({
    bool configured = true,
    bool seen = true,
    AsyncValue<AppUser?> auth = const AsyncData(user),
    AsyncValue<Profile?>? p,
  }) => resolveStage(
    configured: configured,
    onboardingSeen: seen,
    auth: auth,
    profile: p ?? AsyncData(profile(UserRole.customer)),
  );

  group('resolveStage', () {
    test('missing config wins over everything', () {
      expect(stage(configured: false), AppStage.misconfigured);
    });

    test('signed out: onboarding first, then welcome', () {
      expect(stage(seen: false, auth: const AsyncData(null)), AppStage.onboarding);
      expect(stage(auth: const AsyncData(null)), AppStage.signedOut);
    });

    test('a signed-in user skips onboarding slides', () {
      expect(stage(seen: false), AppStage.customer);
    });

    test('loading and errors', () {
      expect(stage(auth: const AsyncLoading()), AppStage.loading);
      expect(stage(p: const AsyncLoading()), AppStage.loading);
      expect(stage(auth: AsyncError(Exception(), StackTrace.empty)), AppStage.error);
      expect(stage(p: AsyncError(Exception(), StackTrace.empty)), AppStage.error);
      expect(stage(p: const AsyncData(null)), AppStage.error);
    });

    test('profile not set up yet', () {
      expect(
        stage(p: AsyncData(profile(UserRole.professional, onboarded: false))),
        AppStage.needsProfile,
      );
    });

    test('routes by role', () {
      expect(stage(p: AsyncData(profile(UserRole.customer))), AppStage.customer);
      expect(stage(p: AsyncData(profile(UserRole.professional))), AppStage.professional);
      expect(stage(p: AsyncData(profile(UserRole.admin))), AppStage.staff);
      expect(stage(p: AsyncData(profile(UserRole.superAdmin))), AppStage.staff);
    });
  });

  group('redirectFor', () {
    test('keeps users on allowed routes, including nested ones', () {
      expect(redirectFor(AppStage.signedOut, '/sign-in/verify'), isNull);
      expect(redirectFor(AppStage.customer, '/records'), isNull);
      expect(redirectFor(AppStage.professional, '/pro'), isNull);
    });

    test('sends users home when they are somewhere they should not be', () {
      expect(redirectFor(AppStage.signedOut, '/home'), Routes.welcome);
      expect(redirectFor(AppStage.customer, '/pro'), Routes.home);
      expect(redirectFor(AppStage.professional, '/home'), Routes.pro);
      expect(redirectFor(AppStage.staff, '/home'), Routes.staffOnly);
      expect(redirectFor(AppStage.needsProfile, '/home'), Routes.setup);
      expect(redirectFor(AppStage.customer, '/setup'), Routes.home);
    });

    test('does not confuse route prefixes', () {
      // '/homework' is not under '/home'.
      expect(redirectFor(AppStage.customer, '/homework'), Routes.home);
    });
  });
}
