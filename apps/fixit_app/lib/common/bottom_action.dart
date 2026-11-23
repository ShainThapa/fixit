import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';

/// A screen's primary action, pinned to the bottom thumb zone under a
/// scrolling [body]. Sits above the keyboard when it opens.
class BottomActionLayout extends StatelessWidget {
  const BottomActionLayout({super.key, required this.body, required this.action});

  final Widget body;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: body),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            FixitSpacing.lg,
            FixitSpacing.sm,
            FixitSpacing.lg,
            FixitSpacing.lg,
          ),
          child: SizedBox(width: double.infinity, child: action),
        ),
      ],
    );
  }
}
