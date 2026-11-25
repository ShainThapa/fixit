import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../common/status_screens.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/verify_code_screen.dart';
import '../features/home/presentation/customer_shell.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/booking/presentation/booking_finish.dart';
import '../features/booking/presentation/booking_steps.dart';
import '../features/bookings/presentation/booking_detail_screen.dart';
import '../features/bookings/presentation/bookings_screen.dart';
import '../features/bookings/presentation/job_screens.dart';
import '../features/home/presentation/profile_tab.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/profile/presentation/account_screens.dart';
import '../features/records/presentation/records_screens.dart';
import '../features/rewards/presentation/rewards_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/store/presentation/cart_screen.dart';
import '../features/store/presentation/orders_screen.dart';
import '../features/store/presentation/product_screen.dart';
import '../features/store/presentation/shop_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/pro/presentation/availability_screen.dart';
import '../features/pro/presentation/earnings_claims.dart';
import '../features/pro/presentation/job_screens.dart';
import '../features/pro/presentation/pro_home_screen.dart';
import '../features/pro/presentation/pro_profile_screens.dart';
import '../features/pro/presentation/pro_shell.dart';
import '../features/pro/presentation/requests_screen.dart';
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
            builder: (_, state) => VerifyCodeScreen(email: state.uri.queryParameters['email'] ?? ''),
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
            routes: [GoRoute(path: Routes.store, builder: (_, _) => const ShopScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.bookings, builder: (_, _) => const BookingsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.rewards, builder: (_, _) => const RewardsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.profile, builder: (_, _) => const ProfileTab())],
          ),
        ],
      ),
      // Booking flow (5 steps + confirmation).
      GoRoute(
        path: '/book/c/:categoryId',
        builder: (_, s) => ServicePickerScreen(categoryId: int.parse(s.pathParameters['categoryId']!)),
      ),
      GoRoute(path: Routes.bookDescribe, builder: (_, _) => const DescribeProblemScreen()),
      GoRoute(path: Routes.bookTime, builder: (_, _) => const PickTimeScreen()),
      GoRoute(path: Routes.bookPro, builder: (_, _) => const ChooseProScreen()),
      GoRoute(path: Routes.bookConfirm, builder: (_, _) => const ConfirmBookingScreen()),
      GoRoute(
        path: Routes.bookDone,
        builder: (_, s) => BookingDoneScreen(created: s.extra as BookingCreated?),
      ),
      GoRoute(
        path: '/professional/:id',
        builder: (_, s) => ProProfileScreen(proId: s.pathParameters['id']!, selectable: s.extra == true),
      ),
      // Bookings.
      GoRoute(
        path: '/booking/:id',
        builder: (_, s) => BookingDetailScreen(bookingId: s.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'track',
            builder: (_, s) => TrackingScreen(bookingId: s.pathParameters['id']!),
          ),
          GoRoute(
            path: 'chat',
            builder: (_, s) => ChatScreen(bookingId: s.pathParameters['id']!),
          ),
          GoRoute(
            path: 'review',
            builder: (_, s) => ReviewScreen(bookingId: s.pathParameters['id']!),
          ),
        ],
      ),
      // Records and warranty.
      GoRoute(
        path: Routes.records,
        builder: (_, _) => const RecordsScreen(),
        routes: [GoRoute(path: 'history', builder: (_, _) => const HouseholdHistoryScreen())],
      ),
      GoRoute(
        path: '/record/:id',
        builder: (_, s) => RecordDetailScreen(recordId: s.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'claim',
            builder: (_, s) => ClaimScreen(recordId: s.pathParameters['id']!),
          ),
        ],
      ),
      // Store.
      GoRoute(
        path: '/product/:id',
        builder: (_, s) => ProductScreen(productId: s.pathParameters['id']!),
      ),
      GoRoute(path: Routes.cart, builder: (_, _) => const CartScreen()),
      GoRoute(
        path: Routes.orders,
        builder: (_, _) => const OrdersScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) => OrderDetailScreen(orderId: s.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(path: Routes.notifications, builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: Routes.search, builder: (_, _) => const SearchScreen()),
      // Account.
      GoRoute(path: Routes.editProfile, builder: (_, _) => const EditProfileScreen()),
      GoRoute(path: Routes.addresses, builder: (_, _) => const AddressesScreen()),
      GoRoute(
        path: Routes.addressForm,
        builder: (_, s) => AddressFormScreen(address: s.extra as Address?),
      ),
      GoRoute(path: Routes.paymentMethods, builder: (_, _) => const PaymentMethodsScreen()),
      GoRoute(path: Routes.appSettings, builder: (_, _) => const AppSettingsScreen()),
      GoRoute(path: Routes.help, builder: (_, _) => const HelpScreen()),
      GoRoute(path: Routes.legal, builder: (_, _) => const LegalScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => ProShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.pro, builder: (_, _) => const ProHomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.proRequests, builder: (_, _) => const RequestsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.proJobs, builder: (_, _) => const ProScheduleScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.proEarnings, builder: (_, _) => const EarningsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.proMe, builder: (_, _) => const ProProfileTab())],
          ),
        ],
      ),
      GoRoute(
        path: '/pro/job/:id',
        builder: (_, s) => ProJobScreen(bookingId: s.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'complete',
            builder: (_, s) => CompleteJobScreen(bookingId: s.pathParameters['id']!),
          ),
          GoRoute(
            path: 'chat',
            builder: (_, s) => ChatScreen(bookingId: s.pathParameters['id']!, forPro: true),
          ),
        ],
      ),
      GoRoute(
        path: '/pro/accepted/:id',
        builder: (_, s) => AcceptedScreen(bookingId: s.pathParameters['id']!),
      ),
      GoRoute(path: Routes.proClaims, builder: (_, _) => const ProClaimsScreen()),
      GoRoute(path: Routes.proAvailability, builder: (_, _) => const AvailabilityScreen()),
      GoRoute(path: Routes.proVerify, builder: (_, _) => const VerificationScreen()),
      GoRoute(path: Routes.proSetup, builder: (_, _) => const ProSetupScreen()),
      GoRoute(path: Routes.staffOnly, builder: (_, _) => const StaffOnlyScreen()),
    ],
  );
});
