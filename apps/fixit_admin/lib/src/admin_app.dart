import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'admin_shell.dart';
import 'login_screen.dart';

enum AdminStage { misconfigured, loading, error, signedOut, notStaff, staff }

/// Pure, testable: which screen the console shows.
AdminStage resolveAdminStage({
  required bool configured,
  required AsyncValue<AppUser?> auth,
  required AsyncValue<Profile?> profile,
}) {
  if (!configured) return AdminStage.misconfigured;
  if (auth.hasError) return AdminStage.error;
  if (!auth.hasValue) return AdminStage.loading;
  if (auth.value == null) return AdminStage.signedOut;
  if (profile.hasError) return AdminStage.error;
  if (!profile.hasValue || profile.isLoading) return AdminStage.loading;
  final p = profile.value;
  // Role is checked again by RLS on every query; this is only for the UI.
  if (p == null || !p.role.isStaff || p.status != AccountStatus.active) {
    return AdminStage.notStaff;
  }
  return AdminStage.staff;
}

final adminStageProvider = Provider<AdminStage>(
  (ref) => resolveAdminStage(
    configured: ref.watch(supabaseConfiguredProvider),
    auth: ref.watch(authStateProvider),
    profile: ref.watch(currentProfileProvider),
  ),
);

class AdminApp extends ConsumerWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = ref.watch(adminStageProvider);

    return MaterialApp(
      title: 'Fixit Admin',
      debugShowCheckedModeBanner: false,
      theme: FixitTheme.light(),
      darkTheme: FixitTheme.dark(),
      // Always light: the console's panels and tables are designed on white
      // (Figma). Following a dark system theme made the text unreadable.
      themeMode: ThemeMode.light,
      // The console is English-only; AppLocalizations is still registered
      // because shared widgets read it.
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      home: switch (stage) {
        AdminStage.misconfigured => const _Message(
          icon: Icons.settings_suggest_outlined,
          text:
              'No Supabase settings in this build.\n'
              'Run: flutter run -d chrome --dart-define-from-file=../../.env',
        ),
        AdminStage.loading => const Scaffold(body: Center(child: CircularProgressIndicator())),
        AdminStage.error => _Message(
          icon: Icons.cloud_off_outlined,
          text: 'Could not load your account. Check the connection and retry.',
          action: FilledButton(onPressed: () => ref.invalidate(currentProfileProvider), child: const Text('Retry')),
        ),
        AdminStage.signedOut => const AdminLoginScreen(),
        AdminStage.notStaff => _Message(
          icon: Icons.lock_outline,
          text: 'This account is not a Fixit admin.',
          action: OutlinedButton(
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            child: const Text('Sign out'),
          ),
        ),
        AdminStage.staff => const AdminShell(),
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});
  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(FixitSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: FixitSpacing.md),
              Text(text, textAlign: TextAlign.center),
              if (action != null) ...[const SizedBox(height: FixitSpacing.lg), action!],
            ],
          ),
        ),
      ),
    );
  }
}
