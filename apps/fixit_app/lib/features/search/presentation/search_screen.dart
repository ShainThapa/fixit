import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../../booking/booking_draft.dart';

/// Searches services and store products (both in English and Nepali).
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _q = '';

  bool _match(String en, String? ne) {
    final q = _q.trim().toLowerCase();
    return en.toLowerCase().contains(q) || (ne ?? '').contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final services = ref.watch(allServicesProvider).value ?? const <Service>[];
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final products = ref.watch(productsProvider).value ?? const <Product>[];
    final hasQuery = _q.trim().length >= 2;

    final matchedServices = hasQuery
        ? services.where((s) {
            final c = categories.where((c) => c.id == s.categoryId).firstOrNull;
            return _match(s.name, s.nameNe) ||
                (c != null && _match(c.name, c.nameNe)) ||
                s.quickChips.any((x) => _match(x, null));
          }).toList()
        : const <Service>[];
    final matchedProducts = hasQuery ? products.where((p) => _match(p.name, p.nameNe)).toList() : const <Product>[];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
              child: Row(
                children: [
                  CircleIconButton(icon: Icons.arrow_back, tooltip: l10n.back, onPressed: () => context.pop()),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      autofocus: true,
                      onChanged: (v) => setState(() => _q = v),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l10n.searchHint,
                        prefixIcon: const Icon(Icons.search, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: !hasQuery
                  ? ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(l10n.trySearching, style: theme.textTheme.titleSmall),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final c in categories)
                              ActionChip(
                                avatar: Icon(categoryIcon(c.icon), size: 18),
                                label: Text(c.localizedName(context.lang)),
                                onPressed: () => context.push(Routes.book(c.id)),
                              ),
                          ],
                        ),
                      ],
                    )
                  : matchedServices.isEmpty && matchedProducts.isEmpty
                  ? EmptyState(icon: Icons.search_off, title: l10n.noResults(_q.trim()))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      children: [
                        if (matchedServices.isNotEmpty) ...[
                          SectionTitle(title: l10n.servicesTitle),
                          for (final s in matchedServices)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: IconTile(
                                icon: categoryIcon(
                                  categories.where((c) => c.id == s.categoryId).firstOrNull?.icon ?? '',
                                ),
                                size: 40,
                              ),
                              title: Text(s.localizedName(context.lang)),
                              subtitle: Text(context.nprRange(s.priceMin, s.priceMax)),
                              trailing: FilledButton(
                                onPressed: () {
                                  ref.read(bookingDraftProvider.notifier).start(s);
                                  context.push(Routes.bookDescribe);
                                },
                                child: Text(l10n.book),
                              ),
                            ),
                        ],
                        if (matchedProducts.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          SectionTitle(title: l10n.productsTitle),
                          for (final p in matchedProducts)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const IconTile(icon: Icons.inventory_2_outlined, size: 40),
                              title: Text(localized(p.name, p.nameNe, context.lang)),
                              subtitle: Text(context.npr(p.price)),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => context.push(Routes.product(p.id)),
                            ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
