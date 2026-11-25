import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../common/fixit_ui.dart';
import '../../../router/app_stage.dart';
import '../../settings/presentation/language_toggle.dart';

/// Role choice: "I need a service" or "I provide services", then Continue.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  late UserRole _role = switch (ref.read(settingsProvider).pendingRole) {
    UserRole.professional => UserRole.professional,
    _ => UserRole.customer,
  };

  void _continue() {
    ref.read(settingsProvider.notifier).setPendingRole(_role);
    context.push(Routes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      body: FixitBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              const FixitTopBar(showBack: false),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    Text(
                      l10n.welcomeTitle,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 28,
                        height: 36 / 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.7,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.welcomeSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: FixitSpacing.lg),
                    _RoleCard(
                      icon: Icons.home_repair_service_outlined,
                      title: l10n.roleCustomerTitle,
                      body: l10n.roleCustomerBody,
                      selected: _role == UserRole.customer,
                      onTap: () => setState(() => _role = UserRole.customer),
                    ),
                    const SizedBox(height: FixitSpacing.md),
                    _RoleCard(
                      icon: Icons.handyman_outlined,
                      title: l10n.roleProTitle,
                      body: l10n.roleProBody,
                      selected: _role == UserRole.professional,
                      onTap: () => setState(() => _role = UserRole.professional),
                    ),
                    const SizedBox(height: FixitSpacing.lg),
                    Align(
                      alignment: Alignment.center,
                      child: Text(l10n.languageLabel, style: theme.textTheme.labelLarge),
                    ),
                    const SizedBox(height: FixitSpacing.sm),
                    const Center(child: SizedBox(width: 280, child: LanguageToggle())),
                  ],
                ),
              ),
              _BottomDock(
                child: ActionButton(label: l10n.continueLabel, onPressed: _continue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomDock extends StatelessWidget {
  const _BottomDock({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
        border: const Border(top: BorderSide(color: Color(0x33C5C6CD))),
      ),
      child: child,
    );
  }
}

/// Selectable role card. Selected: green border, mint tint, check badge.
class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final radius = BorderRadius.circular(FixitRadius.card);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            selected ? FixitColors.mint.withValues(alpha: 0.1) : Colors.transparent,
            theme.colorScheme.surfaceContainerLowest,
          ),
          borderRadius: radius,
          border: Border.all(color: selected ? primary : FixitColors.outlineSoft, width: selected ? 2 : 1),
          boxShadow: [
            BoxShadow(
              color: selected ? const Color(0x14006C49) : const Color(0x080B192C),
              blurRadius: selected ? 20 : 16,
              offset: Offset(0, selected ? 4 : 6),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: EdgeInsets.all(selected ? 17 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: selected ? FixitColors.mint.withValues(alpha: 0.4) : FixitColors.surfaceTint,
                          borderRadius: BorderRadius.circular(FixitRadius.card),
                        ),
                        child: Icon(icon, size: 24, color: selected ? primary : FixitColors.textPrimary),
                      ),
                      const Spacer(),
                      _RadioMark(selected: selected),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(title, style: theme.textTheme.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(
                    body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      height: 21 / 13,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? FixitColors.primary : Colors.white,
        border: selected ? null : Border.all(color: FixitColors.outline.withValues(alpha: 0.6), width: 2),
      ),
      child: selected ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
    );
  }
}
