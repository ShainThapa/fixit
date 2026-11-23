import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Fixit wordmark with the shield icon.
class FixitLogo extends StatelessWidget {
  const FixitLogo({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: context.l10n.appName,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_user, size: size, color: colors.primary),
          const SizedBox(height: FixitSpacing.sm),
          Text(
            context.l10n.appName,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w700, color: colors.primary),
          ),
        ],
      ),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FixitLogo(size: 72),
            const SizedBox(height: FixitSpacing.sm),
            Text(context.l10n.tagline, textAlign: TextAlign.center),
            const SizedBox(height: FixitSpacing.xl),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

/// Shown when the session or profile can't be loaded (e.g. offline at start).
class StartupErrorScreen extends ConsumerWidget {
  const StartupErrorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: MessageView(
          icon: Icons.cloud_off_outlined,
          title: l10n.errorGeneric,
          body: l10n.errorOffline,
          action: FilledButton(
            onPressed: () {
              ref.invalidate(authStateProvider);
              ref.invalidate(currentProfileProvider);
            },
            child: Text(l10n.retry),
          ),
          secondary: TextButton(
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            child: Text(l10n.signOut),
          ),
        ),
      ),
    );
  }
}

class ConfigMissingScreen extends StatelessWidget {
  const ConfigMissingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: MessageView(
          icon: Icons.settings_suggest_outlined,
          title: context.l10n.configMissingTitle,
          body: context.l10n.configMissingBody,
        ),
      ),
    );
  }
}

/// Centered icon + title + body + optional actions. Used for empty, error
/// and informational states.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.action,
    this.secondary,
  });

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(FixitSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: FixitSpacing.md),
            Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
            if (body != null) ...[
              const SizedBox(height: FixitSpacing.sm),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: FixitSpacing.lg), action!],
            if (secondary != null) ...[const SizedBox(height: FixitSpacing.sm), secondary!],
          ],
        ),
      ),
    );
  }
}

/// Renders an [AsyncValue] with a skeleton while loading and an
/// error-with-retry state, so every data-backed section behaves the same.
class AsyncSection<T> extends StatelessWidget {
  const AsyncSection({
    super.key,
    required this.value,
    required this.data,
    required this.onRetry,
    this.skeletonHeight = 96,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;
  final double skeletonHeight;

  @override
  Widget build(BuildContext context) {
    return switch (value) {
      AsyncData(:final value) => data(value),
      AsyncError() => Card(
        child: Padding(
          padding: const EdgeInsets.all(FixitSpacing.md),
          child: Row(
            children: [
              const Icon(Icons.error_outline),
              const SizedBox(width: FixitSpacing.sm),
              Expanded(child: Text(context.l10n.errorGeneric)),
              TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
            ],
          ),
        ),
      ),
      _ => Skeleton(height: skeletonHeight),
    };
  }
}

/// A plain placeholder block shown while content loads.
class Skeleton extends StatelessWidget {
  const Skeleton({super.key, this.height = 96});
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loading,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(FixitRadius.card),
        ),
      ),
    );
  }
}
