import 'dart:convert';

import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The store cart: product id → quantity, saved on the device so it
/// survives restarts. Prices always come from the server at checkout.
class CartController extends Notifier<Map<String, int>> {
  static const _key = 'store.cart';

  @override
  Map<String, int> build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(_key);
    if (raw == null) return const {};
    try {
      return Map<String, int>.from(jsonDecode(raw) as Map);
    } on Object {
      return const {};
    }
  }

  void _save(Map<String, int> next) {
    state = next;
    ref.read(sharedPreferencesProvider).setString(_key, jsonEncode(next));
  }

  void add(Product p, [int qty = 1]) {
    if (!p.inStock) return;
    final current = state[p.id] ?? 0;
    final capped = (current + qty).clamp(1, p.stock < 50 ? p.stock : 50);
    _save({...state, p.id: capped});
  }

  void setQty(String productId, int qty) {
    if (qty <= 0) return remove(productId);
    _save({...state, productId: qty});
  }

  void remove(String productId) => _save({...state}..remove(productId));

  void clear() => _save(const {});
}

final cartProvider = NotifierProvider<CartController, Map<String, int>>(CartController.new);

/// Cart lines joined with the latest product data (unavailable items drop).
final cartLinesProvider = Provider<List<CartLine>>((ref) {
  final cart = ref.watch(cartProvider);
  final products = ref.watch(productsProvider).value ?? const <Product>[];
  return [
    for (final e in cart.entries)
      if (products.where((p) => p.id == e.key).firstOrNull case final p?) CartLine(product: p, qty: e.value),
  ];
});

final cartCountProvider = Provider<int>((ref) => ref.watch(cartLinesProvider).fold(0, (n, l) => n + l.qty));
final cartSubtotalProvider = Provider<int>((ref) => ref.watch(cartLinesProvider).fold(0, (n, l) => n + l.total));
