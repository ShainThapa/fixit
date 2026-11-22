import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../common/status_screens.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/verify_code_screen.dart';
import '../features/home/presentation/customer_shell.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/home/presentation/placeholder_tab.dart';
import '../features/home/presentation/profile_tab.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/pro/presentation/pro_home_screen.dart';
import '../features/profile/presentation/profile_setup_screen.dart';
import '../features/staff/presentation/staff_only_screen.dart';
import 'app_stage.dart';

final appStageProvider = Provider<AppStage>((ref) {
  final settings = ref.watch(settingsProvider);
  return resolveStage(
    configured: ref.watch(supabaseConfiguredProvider),
    onboardingSeen: settings.onboardingSeen,
    auth: ref.watch(authStateProvider),
    profile: ref.watch(currentProfileProvider),
  );
});

final routerProvider = Provider<GoRouter>((ref) {
  // The router is created once; it re-runs `redirect` whenever the stage
  // changes (sign in/out, profile saved, ...).
  final stage = ValueNotifier<AppStage>(ref.read(appStageProvider));
  ref.listen(appStageProvider, (_, next) => stage.value = next);
  ref.onDispose(stage.dispose);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: stage,
    redirect: (context, state) => redirectFor(stage.value, state.matchedLocation),
    routes: [
      GoRoute(path: Routes.config, builder: (_, _) => const ConfigMissingScreen()),
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.error, builder: (_, _) => const StartupErrorScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomeScreen()),
      GoRoute(
        path: Routes.signIn,
        builder: (_, _) => const SignInScreen(),
        routes: [
          GoRoute(
            path: 'verify',
            builder: (_, state) =>
                VerifyCodeScreen(email: state.uri.queryParameters['email'] ?? ''),
          ),
        ],
      ),
      GoRoute(path: Routes.setup, builder: (_, _) => const ProfileSetupScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => CustomerShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.bookings,
                builder: (context, _) => PlaceholderTab(
                  title: context.l10n.navBookings,
                  icon: Icons.event_note_outlined,
                  phase: '2',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.records,
                builder: (context, _) => PlaceholderTab(
                  title: context.l10n.navRecords,
                  icon: Icons.verified_outlined,
                  phase: '3',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.store,
                builder: (context, _) => PlaceholderTab(
                  title: context.l10n.navStore,
                  icon: Icons.storefront_outlined,
                  phase: '5',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.profile, builder: (_, _) => const ProfileTab())],
          ),
        ],
      ),
      GoRoute(path: Routes.pro, builder: (_, _) => const ProHomeScreen()),
      GoRoute(path: Routes.staffOnly, builder: (_, _) => const StaffOnlyScreen()),
    ],
  );
});
