import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/presentation/language_toggle.dart';

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).value;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.navProfile)),
      body: ListView(
        padding: const EdgeInsets.all(FixitSpacing.lg),
        children: [
          if (profile != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                radius: 28,
                child: Text(profile.firstName.isEmpty ? '?' : profile.firstName[0]),
              ),
              title: Text(profile.fullName, style: theme.textTheme.titleMedium),
              subtitle: Text(profile.phone ?? ''),
            ),
          const Divider(height: FixitSpacing.xl),
          const SettingsSection(),
          const SizedBox(height: FixitSpacing.lg),
          Text(context.l10n.privacyNotice, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
