import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/fixit_ui.dart';
import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../cart_controller.dart';
import 'shop_screen.dart';

/// Product details: image, stock, price, quantity, highlights, add to cart,
/// and a "Need a pro to install?" link into booking.
class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({super.key, required this.productId});
  final String productId;

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final products = ref.watch(productsProvider);
    final categories = ref.watch(productCategoriesProvider).value ?? const <ProductCategory>[];
    final product = products.value?.where((p) => p.id == widget.productId).firstOrNull;
    final cartCount = ref.watch(cartCountProvider);

    if (product == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              PageHeader(title: l10n.product),
              Expanded(
                child: products.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : EmptyState(icon: Icons.inventory_2_outlined, title: l10n.productUnavailable),
              ),
            ],
          ),
        ),
      );
    }
    final catIndex = categories.indexWhere((c) => c.id == product.categoryId);
    final category = catIndex < 0 ? null : categories[catIndex];
    final name = localized(product.name, product.nameNe, context.lang);
    final max = product.stock < 50 ? product.stock : 50;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: l10n.product,
              actions: [
                CircleIconButton(
                  icon: Icons.shopping_cart_outlined,
                  tooltip: l10n.cart,
                  badge: cartCount,
                  onPressed: () => context.push(Routes.cart),
                ),
              ],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  FixitCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (category != null)
                              Expanded(
                                child: Text(
                                  localized(category.name, category.nameNe, context.lang),
                                  style: theme.textTheme.labelMedium,
                                ),
                              )
                            else
                              const Spacer(),
                            StockPill(product: product),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ProductImage(product: product, height: 200, iconIndex: catIndex < 0 ? 0 : catIndex),
                        const SizedBox(height: 12),
                        Text(name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                        if ((product.description ?? '').isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(product.description!, style: theme.textTheme.bodyMedium),
                        ],
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: FixitPalette.of(context).panel,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l10n.unitPrice, style: theme.textTheme.labelSmall),
                                    Text(
                                      context.npr(product.price),
                                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                                    ),
                                  ],
                                ),
                              ),
                              if (product.inStock)
                                QtyStepper(
                                  value: _qty.clamp(1, max),
                                  max: max,
                                  onChanged: (v) => setState(() => _qty = v),
                                ),
                            ],
                          ),
                        ),
                        if (product.inStock)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: SummaryRow(
                              label: l10n.subtotal,
                              value: context.npr(product.price * _qty.clamp(1, max)),
                              valueColor: theme.colorScheme.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Highlight(
                    icon: Icons.local_shipping_outlined,
                    title: l10n.deliveryHighlight,
                    body: l10n.deliveryHighlightBody,
                  ),
                  _Highlight(
                    icon: Icons.verified_outlined,
                    title: l10n.genuineHighlight,
                    body: l10n.genuineHighlightBody,
                  ),
                  _Highlight(
                    icon: Icons.handyman_outlined,
                    title: l10n.addToJobHighlight,
                    body: l10n.addToJobHighlightBody,
                  ),
                  const SizedBox(height: 8),
                  FixitCard(
                    color: FixitPalette.of(context).panel,
                    child: Row(
                      children: [
                        const IconTile(icon: Icons.plumbing),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.needProInstall,
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(l10n.needProInstallBody, style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                        OutlinedButton(onPressed: () => context.go(Routes.home), child: Text(l10n.bookPro)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            BottomDock(
              child: ActionButton(
                label: product.inStock ? l10n.addToCart : l10n.outOfStock,
                arrow: false,
                onPressed: product.inStock
                    ? () {
                        ref.read(cartProvider.notifier).add(product, _qty.clamp(1, max));
                        showSnack(context, l10n.addedToCart(name));
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FixitCard(
        color: FixitPalette.of(context).panel,
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                  Text(body, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
