import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/status_screens.dart';
import '../../settings/presentation/language_toggle.dart';

/// Professional dashboard (P1): verification status and settings.
/// Requests, availability and active jobs arrive in P2.
class ProHomeScreen extends ConsumerWidget {
  const ProHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final profile = ref.watch(currentProfileProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.proDashboardTitle)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(currentProfessionalProvider);
          await ref.read(currentProfessionalProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.all(FixitSpacing.lg),
          children: [
            Text(
              l10n.greeting(profile?.firstName ?? ''),
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: FixitSpacing.lg),
            AsyncSection<Professional?>(
              value: ref.watch(currentProfessionalProvider),
              onRetry: () => ref.invalidate(currentProfessionalProvider),
              data: (pro) => pro == null ? const SizedBox.shrink() : _VerificationCard(pro: pro),
            ),
            const SizedBox(height: FixitSpacing.xl),
            const SettingsSection(),
          ],
        ),
      ),
    );
  }
}

class _VerificationCard extends StatelessWidget {
  const _VerificationCard({required this.pro});
  final Professional pro;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final status = pro.verificationStatus;
    // Icon + text, never colour alone (WCAG).
    final (icon, color) = switch (status) {
      VerificationStatus.approved => (Icons.verified, FixitColors.success),
      VerificationStatus.rejected => (Icons.cancel_outlined, FixitColors.error),
      VerificationStatus.needsInfo => (Icons.info_outline, FixitColors.warning),
      _ => (Icons.hourglass_top, FixitColors.warning),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(FixitSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.brightness == Brightness.dark ? null : color),
                const SizedBox(width: FixitSpacing.sm),
                Text(l10n.verificationTitle, style: theme.textTheme.titleMedium),
                const Spacer(),
                if (pro.proType == ProType.fixitTeam)
                  Tooltip(
                    message: l10n.fixitTeamBadgeLong,
                    child: Chip(
                      avatar: const Icon(Icons.shield, size: 18),
                      label: Text(l10n.fixitTeamBadge),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: FixitSpacing.sm),
            Text(status.label(l10n)),
            if (pro.verificationNote != null) ...[
              const SizedBox(height: FixitSpacing.xs),
              Text(pro.verificationNote!, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
