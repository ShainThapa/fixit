import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/status_screens.dart';

/// A tab whose feature is scheduled for a later build phase (see docs/PLAN.md).
class PlaceholderTab extends StatelessWidget {
  const PlaceholderTab({super.key, required this.title, required this.icon, required this.phase});

  final String title;
  final IconData icon;
  final String phase;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: MessageView(icon: icon, title: title, body: context.l10n.comingInPhase(phase)),
    );
  }
}
