import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../common/status_screens.dart';
import '../../../router/app_stage.dart';
import '../../settings/presentation/language_toggle.dart';

/// Role choice: "I need a service" or "I provide services".
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  void _choose(BuildContext context, WidgetRef ref, UserRole role) {
    ref.read(settingsProvider.notifier).setPendingRole(role);
    context.push(Routes.signIn);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(FixitSpacing.lg),
          children: [
            const Align(alignment: Alignment.centerRight, child: LanguageToggle()),
            const SizedBox(height: FixitSpacing.lg),
            const FixitLogo(),
            const SizedBox(height: FixitSpacing.xl),
            Text(
              l10n.welcomeTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: FixitSpacing.lg),
            _RoleCard(
              icon: Icons.home_repair_service_outlined,
              title: l10n.roleCustomerTitle,
              body: l10n.roleCustomerBody,
              onTap: () => _choose(context, ref, UserRole.customer),
            ),
            const SizedBox(height: FixitSpacing.md),
            _RoleCard(
              icon: Icons.engineering_outlined,
              title: l10n.roleProTitle,
              body: l10n.roleProBody,
              onTap: () => _choose(context, ref, UserRole.professional),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(FixitSpacing.lg),
          child: Row(
            children: [
              Icon(icon, size: 40, color: theme.colorScheme.primary),
              const SizedBox(width: FixitSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: FixitSpacing.xs),
                    Text(
                      body,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
