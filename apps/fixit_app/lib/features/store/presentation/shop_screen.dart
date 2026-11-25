import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../../home/presentation/home_widgets.dart';
import '../cart_controller.dart';

enum ProductSort { popular, priceLow, priceHigh, name }

/// Shop Essentials (Figma): search, category chips, delivery banner,
/// in-stock filter + sort, 2-column product grid, floating cart bar.
class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  int? _category;
  bool _inStockOnly = false;
  ProductSort _sort = ProductSort.popular;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final products = ref.watch(productsProvider);
    final categories = ref.watch(productCategoriesProvider).value ?? const <ProductCategory>[];
    final cartCount = ref.watch(cartCountProvider);
    final subtotal = ref.watch(cartSubtotalProvider);
    final delivery = ref.watch(deliveryRulesProvider).value;

    List<Product> visible(List<Product> all) {
      final q = _query.trim().toLowerCase();
      final list = all.where((p) {
        if (_category != null && p.categoryId != _category) return false;
        if (_inStockOnly && !p.inStock) return false;
        if (q.isNotEmpty && !p.name.toLowerCase().contains(q) && !(p.nameNe ?? '').contains(q)) return false;
        return true;
      }).toList();
      switch (_sort) {
        case ProductSort.priceLow:
          list.sort((a, b) => a.price.compareTo(b.price));
        case ProductSort.priceHigh:
          list.sort((a, b) => b.price.compareTo(a.price));
        case ProductSort.name:
          list.sort((a, b) => a.name.compareTo(b.name));
        case ProductSort.popular:
          // In-stock first, then by stock turnover proxy (lower stock sells more).
          list.sort((a, b) => (b.inStock ? 1 : 0).compareTo(a.inStock ? 1 : 0));
      }
      return list;
    }

    int categoryIndex(int id) => categories.indexWhere((c) => c.id == id).clamp(0, 99);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(productsProvider);
                await ref.read(productsProvider.future);
              },
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    sliver: SliverList.list(
                      children: [
                        GreetingHeader(
                          overline: l10n.shopEssentials,
                          actions: [
                            CircleIconButton(
                              icon: Icons.receipt_long_outlined,
                              tooltip: l10n.myOrders,
                              onPressed: () => context.push(Routes.orders),
                            ),
                            CircleIconButton(
                              icon: Icons.shopping_cart_outlined,
                              tooltip: l10n.cart,
                              badge: cartCount,
                              onPressed: () => context.push(Routes.cart),
                            ),
                            const NotificationBell(),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          onChanged: (v) => setState(() => _query = v),
                          decoration: InputDecoration(
                            hintText: l10n.searchProducts,
                            prefixIcon: const Icon(Icons.search, size: 20),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 40,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _CategoryChip(
                                label: l10n.allProducts,
                                selected: _category == null,
                                onTap: () => setState(() => _category = null),
                              ),
                              for (final c in categories)
                                _CategoryChip(
                                  label: localized(c.name, c.nameNe, context.lang),
                                  selected: _category == c.id,
                                  onTap: () => setState(() => _category = c.id),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        _DeliveryBanner(freeAbove: delivery?.freeAbove),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.showingItems(visible(products.value ?? const []).length),
                                style: theme.textTheme.labelMedium,
                              ),
                            ),
                            FilterChip(
                              label: Text(l10n.inStockOnly),
                              selected: _inStockOnly,
                              onSelected: (v) => setState(() => _inStockOnly = v),
                            ),
                            const SizedBox(width: 6),
                            PopupMenuButton<ProductSort>(
                              tooltip: l10n.sortBy,
                              initialValue: _sort,
                              onSelected: (s) => setState(() => _sort = s),
                              itemBuilder: (context) => [
                                PopupMenuItem(value: ProductSort.popular, child: Text(l10n.sortPopular)),
                                PopupMenuItem(value: ProductSort.priceLow, child: Text(l10n.sortPriceLow)),
                                PopupMenuItem(value: ProductSort.priceHigh, child: Text(l10n.sortPriceHigh)),
                                PopupMenuItem(value: ProductSort.name, child: Text(l10n.sortName)),
                              ],
                              child: const SizedBox.square(dimension: 48, child: Icon(Icons.tune)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                  switch (products) {
                    AsyncData(:final value) when visible(value).isEmpty => SliverToBoxAdapter(
                      child: EmptyState(icon: Icons.inventory_2_outlined, title: l10n.noProductsFound),
                    ),
                    AsyncData(:final value) => SliverPadding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, cartCount > 0 ? 96 : 24),
                      sliver: ProductGrid(products: visible(value), iconIndexOf: categoryIndex),
                    ),
                    AsyncError(:final error) => SliverToBoxAdapter(
                      child: ErrorRetry(error: error, onRetry: () => ref.invalidate(productsProvider)),
                    ),
                    _ => const SliverPadding(
                      padding: EdgeInsets.all(16),
                      sliver: SliverToBoxAdapter(child: SkeletonList(count: 3, height: 180)),
                    ),
                  },
                ],
              ),
            ),
            if (cartCount > 0)
              Positioned(
                left: 16,
                right: 16,
                bottom: 8,
                child: CartBar(count: cartCount, subtotal: subtotal),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: primary,
        labelStyle: TextStyle(color: selected ? Colors.white : null, fontWeight: FontWeight.w600),
        shape: const StadiumBorder(),
      ),
    );
  }
}

class _DeliveryBanner extends StatelessWidget {
  const _DeliveryBanner({required this.freeAbove});
  final int? freeAbove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(colors: [Color(0xFF0B7A55), Color(0xFF006C49)]),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusPill(
                  label: l10n.fastDelivery,
                  icon: Icons.bolt,
                  foreground: FixitColors.onMint,
                  background: FixitColors.mint,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.deliveryBannerTitle,
                  style: theme.textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  freeAbove == null ? l10n.deliveryBannerBody : l10n.freeDeliveryAbove(context.npr(freeAbove!)),
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.local_shipping_outlined, color: FixitColors.mint),
          ),
        ],
      ),
    );
  }
}

/// Two-column product cards (more columns on wide screens).
class ProductGrid extends ConsumerWidget {
  const ProductGrid({super.key, required this.products, required this.iconIndexOf});
  final List<Product> products;
  final int Function(int categoryId) iconIndexOf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.crossAxisExtent / (170 * scale)).floor().clamp(1, 4);
        return SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 120 + 140 * scale,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) => ProductCard(product: products[i], iconIndex: iconIndexOf(products[i].categoryId)),
            childCount: products.length,
          ),
        );
      },
    );
  }
}

class ProductCard extends ConsumerWidget {
  const ProductCard({super.key, required this.product, this.iconIndex = 0, this.width});
  final Product product;
  final int iconIndex;
  final double? width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final inCart = ref.watch(cartProvider)[product.id] ?? 0;
    return SizedBox(
      width: width,
      child: FixitCard(
        padding: const EdgeInsets.all(10),
        onTap: () => context.push(Routes.product(product.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ProductImage(product: product, height: 110, iconIndex: iconIndex),
                Positioned(left: 6, top: 6, child: StockPill(product: product)),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                localized(product.name, product.nameNe, context.lang),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
              ),
            ),
            const Divider(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.npr(product.price),
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton.filled(
                  tooltip: inCart > 0 ? l10n.inCartCount(inCart) : l10n.addToCart,
                  // No snackbar: it would cover the floating cart bar, and the
                  // button itself turns into the in-cart count.
                  onPressed: product.inStock ? () => ref.read(cartProvider.notifier).add(product) : null,
                  style: IconButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    fixedSize: const Size.square(40),
                  ),
                  icon: inCart > 0
                      ? Text(
                          context.digits(inCart),
                          style: TextStyle(fontWeight: FontWeight.w700, color: theme.colorScheme.onPrimary),
                        )
                      : const Icon(Icons.add, size: 20),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class StockPill extends StatelessWidget {
  const StockPill({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!product.inStock) {
      return StatusPill(label: l10n.outOfStock, foreground: FixitColors.error, background: const Color(0xFFFFE4E4));
    }
    if (product.lowStock) {
      return StatusPill(
        label: l10n.lowStock(product.stock),
        foreground: const Color(0xFF8A5300),
        background: const Color(0xFFFFF1D6),
      );
    }
    return StatusPill(
      label: l10n.inStock,
      foreground: FixitColors.onMint,
      background: FixitColors.mint.withValues(alpha: 0.7),
    );
  }
}

/// Floating "2 items in cart • रु 870   [View cart →]" bar.
class CartBar extends StatelessWidget {
  const CartBar({super.key, required this.count, required this.subtotal});
  final int count;
  final int subtotal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Material(
      color: FixitColors.ink,
      borderRadius: BorderRadius.circular(16),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: FixitColors.primary, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.cartSummary(count, context.npr(subtotal)),
                style: theme.textTheme.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),
            FilledButton(
              onPressed: () => context.push(Routes.cart),
              style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: FixitColors.ink),
              child: Text(l10n.viewCart),
            ),
          ],
        ),
      ),
    );
  }
}
