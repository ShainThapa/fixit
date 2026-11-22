import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/status_screens.dart';

/// Admins who sign in to the mobile app are pointed to the admin console.
class StaffOnlyScreen extends ConsumerWidget {
  const StaffOnlyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: MessageView(
          icon: Icons.admin_panel_settings_outlined,
          title: l10n.staffOnlyTitle,
          body: l10n.staffOnlyBody,
          action: OutlinedButton(
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            child: Text(l10n.signOut),
          ),
        ),
      ),
    );
  }
}
