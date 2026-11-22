import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// English / नेपाली switch. Usable before sign-in.
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(settingsProvider.select((s) => s.language));
    return SegmentedButton<AppLanguage>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: AppLanguage.en, label: Text(context.l10n.english)),
        ButtonSegment(value: AppLanguage.ne, label: Text(context.l10n.nepali)),
      ],
      selected: {language},
      onSelectionChanged: (s) => ref.read(settingsProvider.notifier).setLanguage(s.first),
    );
  }
}

/// Language + theme + sign out, shared by the customer and pro screens.
class SettingsSection extends ConsumerWidget {
  const SettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.settingsTitle, style: textTheme.titleMedium),
        const SizedBox(height: FixitSpacing.md),
        Text(l10n.languageLabel, style: textTheme.labelLarge),
        const SizedBox(height: FixitSpacing.sm),
        const LanguageToggle(),
        const SizedBox(height: FixitSpacing.md),
        Text(l10n.appearance, style: textTheme.labelLarge),
        const SizedBox(height: FixitSpacing.sm),
        SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem)),
            ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight)),
            ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
          ],
          selected: {themeMode},
          onSelectionChanged: (s) => ref.read(settingsProvider.notifier).setThemeMode(s.first),
        ),
        const SizedBox(height: FixitSpacing.lg),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout),
            label: Text(l10n.signOut),
          ),
        ),
      ],
    );
  }
}
