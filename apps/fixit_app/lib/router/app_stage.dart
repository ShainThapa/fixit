import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the user is in the app's lifecycle. The router turns this into a
/// redirect, so every screen can assume the user is allowed to be there.
enum AppStage {
  misconfigured,
  loading,
  error,
  onboarding,
  signedOut,
  needsProfile,
  customer,
  professional,
  staff,
}

/// Pure function (no Flutter, no Supabase) so it is easy to unit test.
AppStage resolveStage({
  required bool configured,
  required bool onboardingSeen,
  required AsyncValue<AppUser?> auth,
  required AsyncValue<Profile?> profile,
}) {
  if (!configured) return AppStage.misconfigured;
  if (auth.hasError) return AppStage.error;
  if (!auth.hasValue) return AppStage.loading;

  final user = auth.value;
  if (user == null) {
    return onboardingSeen ? AppStage.signedOut : AppStage.onboarding;
  }

  if (profile.hasError) return AppStage.error;
  if (!profile.hasValue || profile.isLoading) return AppStage.loading;
  final p = profile.value;
  // The profile row is created by a database trigger at sign-up; if it is
  // missing something is wrong, so show the error screen with a retry.
  if (p == null) return AppStage.error;
  if (!p.isOnboarded) return AppStage.needsProfile;

  return switch (p.role) {
    UserRole.customer => AppStage.customer,
    UserRole.professional => AppStage.professional,
    UserRole.admin || UserRole.superAdmin => AppStage.staff,
  };
}

abstract final class Routes {
  static const config = '/config';
  static const splash = '/splash';
  static const error = '/error';
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const signIn = '/sign-in';
  static const verify = '/sign-in/verify';
  static const setup = '/setup';
  static const home = '/home';
  static const bookings = '/bookings';
  static const records = '/records';
  static const store = '/store';
  static const profile = '/profile';
  static const pro = '/pro';
  static const staffOnly = '/staff-only';
}

/// Returns where to send the user, or null to stay on [location].
String? redirectFor(AppStage stage, String location) {
  bool at(List<String> allowed) => allowed.any((p) => location == p || location.startsWith('$p/'));

  final (allowed, home) = switch (stage) {
    AppStage.misconfigured => ([Routes.config], Routes.config),
    AppStage.loading => ([Routes.splash], Routes.splash),
    AppStage.error => ([Routes.error], Routes.error),
    AppStage.onboarding => ([Routes.onboarding], Routes.onboarding),
    AppStage.signedOut => ([Routes.welcome, Routes.signIn], Routes.welcome),
    AppStage.needsProfile => ([Routes.setup], Routes.setup),
    AppStage.customer => (
      [Routes.home, Routes.bookings, Routes.records, Routes.store, Routes.profile],
      Routes.home,
    ),
    AppStage.professional => ([Routes.pro], Routes.pro),
    AppStage.staff => ([Routes.staffOnly], Routes.staffOnly),
  };
  return at(allowed) ? null : home;
}
