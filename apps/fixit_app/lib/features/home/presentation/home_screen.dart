import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/status_screens.dart';

/// Maps the catalogue's icon names (set by the admin) to Material icons.
IconData categoryIcon(String name) => switch (name) {
  'plumbing' => Icons.plumbing,
  'electrical_services' => Icons.electrical_services,
  'cleaning_services' => Icons.cleaning_services,
  'carpenter' => Icons.carpenter,
  'kitchen' => Icons.kitchen,
  'local_shipping' => Icons.local_shipping,
  _ => Icons.home_repair_service,
};

/// Customer home: greeting, address, search, categories, warranties, rewards.
/// The active-booking card arrives with bookings in P2.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final lang = ref.watch(settingsProvider.select((s) => s.language)).name;
    final profile = ref.watch(currentProfileProvider).value;
    final addresses = ref.watch(myAddressesProvider);
    final areas = ref.watch(serviceAreasProvider).value ?? const [];

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(categoriesProvider);
            ref.invalidate(myAddressesProvider);
            await ref.read(categoriesProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.all(FixitSpacing.md),
            children: [
              Text(
                l10n.greeting(profile?.firstName ?? ''),
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: FixitSpacing.xs),
              // Current address (selector arrives with address management in P2).
              addresses.maybeWhen(
                data: (list) {
                  if (list.isEmpty) return const SizedBox.shrink();
                  final a = list.first;
                  final area = areas.where((x) => x.id == a.areaId).firstOrNull;
                  final where = [
                    if (area != null) area.localizedName(lang),
                    a.district.label(l10n),
                  ].join(', ');
                  return Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 18, color: theme.colorScheme.primary),
                      const SizedBox(width: FixitSpacing.xs),
                      Expanded(
                        child: Text(
                          '$where · ${a.landmark}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
              const SizedBox(height: FixitSpacing.md),
              TextField(
                readOnly: true,
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              const SizedBox(height: FixitSpacing.lg),
              Text(l10n.categoriesTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: FixitSpacing.sm),
              AsyncSection<List<Category>>(
                value: ref.watch(categoriesProvider),
                skeletonHeight: 220,
                onRetry: () => ref.invalidate(categoriesProvider),
                data: (categories) => _CategoryGrid(categories: categories, lang: lang),
              ),
              const SizedBox(height: FixitSpacing.lg),
              _InfoCard(
                icon: Icons.shield_outlined,
                title: l10n.warrantiesExpiringTitle,
                body: l10n.noWarrantiesExpiring,
              ),
              const SizedBox(height: FixitSpacing.md),
              _InfoCard(
                icon: Icons.stars_outlined,
                title: l10n.rewardsTitle,
                body: l10n.rewardsPoints(0),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories, required this.lang});
  final List<Category> categories;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // 3 columns on phones, more on tablets/web.
        final columns = (constraints.maxWidth / 130).floor().clamp(2, 6);
        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: FixitSpacing.sm,
          crossAxisSpacing: FixitSpacing.sm,
          childAspectRatio: 0.95,
          children: [
            for (final c in categories)
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  // Opens the service list in P2 (booking flow).
                  onTap: () {},
                  child: Padding(
                    padding: const EdgeInsets.all(FixitSpacing.sm),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(categoryIcon(c.icon), size: 36, color: theme.colorScheme.primary),
                        const SizedBox(height: FixitSpacing.sm),
                        Text(
                          c.localizedName(lang),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(FixitSpacing.md),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: FixitSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: FixitSpacing.xs),
                  Text(body, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
