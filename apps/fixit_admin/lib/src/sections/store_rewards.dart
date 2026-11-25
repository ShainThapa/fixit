import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/admin_api.dart';
import '../ui/kit.dart';
import '../ui/product_photo.dart';

int? _int(String? v) => v == null || v.trim().isEmpty ? null : int.tryParse(v.trim());
String? _txt(String? v) => v == null || v.trim().isEmpty ? null : v.trim();

// --------------------------------------------------------------- catalogue --

/// Categories, services, price ranges, warranty days and icons. Changes show
/// in the apps without a release.
class CatalogueSection extends ConsumerStatefulWidget {
  const CatalogueSection({super.key});

  @override
  ConsumerState<CatalogueSection> createState() => _CatalogueSectionState();
}

class _CatalogueSectionState extends ConsumerState<CatalogueSection> {
  int? _cat;

  Future<void> _editCategory(J? c) async {
    final v = await editDialog(
      context,
      title: c == null ? 'New category' : 'Edit ${c.s('name')}',
      fields: [
        field('name', 'Name', c?['name']),
        field('name_ne', 'Name (Nepali)', c?['name_ne']),
        field('slug', 'Slug', c?['slug']),
        field('icon', 'Material icon name (e.g. plumbing)', c?['icon'] ?? 'home_repair_service'),
        field('sort_order', 'Order', c?['sort_order'] ?? 0, number: true),
      ],
      switches: [(key: 'active', label: 'Active', value: c?.b('active') ?? true)],
    );
    if (v == null || !mounted) return;
    await act(
      context,
      ref,
      () => ref.read(adminApiProvider).upsert('categories', {
        'id': ?c?['id'],
        'name': v['name'],
        'name_ne': _txt(v['name_ne']),
        'slug': v['slug']!.isEmpty ? v['name']!.toLowerCase().replaceAll(' ', '_') : v['slug'],
        'icon': v['icon'],
        'sort_order': _int(v['sort_order']) ?? 0,
        'active': v['active'] == 'true',
      }),
      done: 'Category saved',
      invalidate: [categoriesAdminProvider],
    );
  }

  Future<void> _editService(J? s, int categoryId) async {
    final v = await editDialog(
      context,
      title: s == null ? 'New service' : 'Edit ${s.s('name')}',
      fields: [
        field('name', 'Name', s?['name']),
        field('name_ne', 'Name (Nepali)', s?['name_ne']),
        field('price_min', 'Price from (NPR)', s?['price_min'] ?? 500, number: true),
        field('price_max', 'Price to (NPR)', s?['price_max'] ?? 1500, number: true),
        field('fixit_team_price', 'Fixit Team price (NPR, blank = same range)', s?['fixit_team_price'], number: true),
        field('default_warranty_days', 'Default warranty (days)', s?['default_warranty_days'] ?? 30, number: true),
        field('quick_chips', 'Quick-pick chips (comma separated)', s?.strings('quick_chips').join(', ')),
        field('sort_order', 'Order', s?['sort_order'] ?? 0, number: true),
      ],
      switches: [(key: 'active', label: 'Active', value: s?.b('active') ?? true)],
    );
    if (v == null || !mounted) return;
    await act(
      context,
      ref,
      () => ref.read(adminApiProvider).upsert('services', {
        'id': ?s?['id'],
        'category_id': categoryId,
        'name': v['name'],
        'name_ne': _txt(v['name_ne']),
        'price_min': _int(v['price_min']) ?? 0,
        'price_max': _int(v['price_max']) ?? 0,
        'fixit_team_price': _int(v['fixit_team_price']),
        'default_warranty_days': _int(v['default_warranty_days']) ?? 30,
        'quick_chips': [
          for (final c in v['quick_chips']!.split(','))
            if (c.trim().isNotEmpty) c.trim(),
        ],
        'sort_order': _int(v['sort_order']) ?? 0,
        'active': v['active'] == 'true',
      }),
      done: 'Service saved',
      invalidate: [servicesAdminProvider],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesAdminProvider);
    final services = ref.watch(servicesAdminProvider).value ?? const <J>[];
    return AsyncView<List<J>>(
      value: cats,
      onRetry: () => ref.invalidate(categoriesAdminProvider),
      data: (cats) {
        final sel = cats.where((c) => c.i('id') == _cat).firstOrNull ?? cats.firstOrNull;
        final list = services.where((s) => s.i('category_id') == sel?.i('id')).toList();
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                'Catalogue',
                'Categories, services, price ranges and warranty defaults.',
                actions: [
                  FilledButton.icon(
                    onPressed: () => _editCategory(null),
                    icon: const Icon(Icons.add),
                    label: const Text('Category'),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in cats)
                    InputChip(
                      label: Text('${c.s('name')}${c.b('active') ? '' : ' (hidden)'}'),
                      selected: c.i('id') == sel?.i('id'),
                      onSelected: (_) => setState(() => _cat = c.i('id')),
                      onDeleted: () => _editCategory(c),
                      deleteIcon: const Icon(Icons.edit, size: 16),
                      deleteButtonTooltipMessage: 'Edit category',
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (sel != null)
                AdminTable(
                  rows: list,
                  csvName: 'services-${sel.s('slug')}',
                  onTap: (s) => _editService(s, sel.i('id')),
                  actions: [
                    FilledButton.tonalIcon(
                      onPressed: () => _editService(null, sel.i('id')),
                      icon: const Icon(Icons.add),
                      label: const Text('Service'),
                    ),
                  ],
                  columns: [
                    Col('Service', (r) => r.s('name'), flex: 3),
                    Col('Nepali', (r) => r.s('name_ne'), flex: 3),
                    Col('From', (r) => r.i('price_min'), numeric: true, cell: (r) => Text(npr(r.i('price_min')))),
                    Col('To', (r) => r.i('price_max'), numeric: true, cell: (r) => Text(npr(r.i('price_max')))),
                    Col('Team price', (r) => r['fixit_team_price'], numeric: true),
                    Col(
                      'Warranty',
                      (r) => r.i('default_warranty_days'),
                      numeric: true,
                      cell: (r) => Text('${r.i('default_warranty_days')} d'),
                    ),
                    Col(
                      'Active',
                      (r) => r.b('active') ? 'Yes' : 'No',
                      cell: (r) => Chipish(r.b('active') ? 'active' : 'off'),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

// ------------------------------------------------------------------- store --

class StoreSection extends ConsumerStatefulWidget {
  const StoreSection({super.key});

  @override
  ConsumerState<StoreSection> createState() => _StoreSectionState();
}

class _StoreSectionState extends ConsumerState<StoreSection> {
  bool _orders = false;
  String? _order;

  Future<void> _editProduct(J? p, List<J> cats) async {
    final photo = ValueNotifier<String?>(p?.sn('image_path'));
    final v = await editDialog(
      context,
      title: p == null ? 'New product' : 'Edit ${p.s('name')}',
      top: ProductPhotoField(path: photo),
      fields: [
        field('name', 'Name', p?['name']),
        field('name_ne', 'Name (Nepali)', p?['name_ne']),
        field('description', 'Description', p?['description'], multiline: true),
        field(
          'category_id',
          'Category id (${cats.map((c) => '${c.i('id')} = ${c.s('name')}').join(', ')})',
          p?['category_id'] ?? cats.firstOrNull?['id'],
          number: true,
        ),
        field('price', 'Price (NPR)', p?['price'], number: true),
        field('stock', 'Stock', p?['stock'] ?? 0, number: true),
        field('low_stock_at', 'Low-stock alert at', p?['low_stock_at'] ?? 5, number: true),
      ],
      switches: [(key: 'active', label: 'Listed in the store', value: p?.b('active') ?? true)],
    );
    final imagePath = photo.value;
    photo.dispose();
    if (v == null || !mounted) return;
    await act(
      context,
      ref,
      () => ref.read(adminApiProvider).upsert('products', {
        'id': ?p?['id'],
        'name': v['name'],
        'name_ne': _txt(v['name_ne']),
        'description': _txt(v['description']),
        'category_id': _int(v['category_id']),
        'price': _int(v['price']) ?? 0,
        'stock': _int(v['stock']) ?? 0,
        'low_stock_at': _int(v['low_stock_at']) ?? 5,
        'image_path': imagePath,
        'active': v['active'] == 'true',
      }),
      done: 'Product saved',
      invalidate: [productsAdminProvider],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(productCatsAdminProvider).value ?? const <J>[];
    String catName(J p) => cats.where((c) => c.i('id') == p.i('category_id')).firstOrNull?.s('name') ?? '';
    final orders = ref.watch(ordersAdminProvider).value ?? const <J>[];
    final order = orders.where((o) => o.id == _order).firstOrNull;
    return MasterDetail(
      onCloseDetail: () => setState(() => _order = null),
      master: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader('Store', 'Parts and products, stock alerts and order fulfilment.'),
          SegmentedButton<bool>(
            segments: [
              const ButtonSegment(value: false, label: Text('Products')),
              ButtonSegment(
                value: true,
                label: Text(
                  'Orders (${orders.where((o) => const {'placed', 'packed', 'out_for_delivery'}.contains(o.s('status'))).length} open)',
                ),
              ),
            ],
            selected: {_orders},
            onSelectionChanged: (s) => setState(() => _orders = s.first),
          ),
          const SizedBox(height: 12),
          if (!_orders)
            AsyncView<List<J>>(
              value: ref.watch(productsAdminProvider),
              onRetry: () => ref.invalidate(productsAdminProvider),
              data: (products) => AdminTable(
                rows: products,
                csvName: 'products',
                onTap: (p) => _editProduct(p, cats),
                actions: [
                  FilledButton.tonalIcon(
                    onPressed: () => _editProduct(null, cats),
                    icon: const Icon(Icons.add),
                    label: const Text('Product'),
                  ),
                ],
                filters: [
                  (label: 'Low stock', test: (p) => p.i('stock') <= p.i('low_stock_at')),
                  (label: 'Hidden', test: (p) => !p.b('active')),
                ],
                columns: [
                  Col(
                    'Photo',
                    (r) => r.has('image_path') ? 'Yes' : 'No',
                    flex: 1,
                    cell: (r) => ProductThumb(path: r.sn('image_path')),
                  ),
                  Col('Product', (r) => r.s('name'), flex: 4),
                  Col('Category', catName, flex: 2),
                  Col('Price', (r) => r.i('price'), numeric: true, cell: (r) => Text(npr(r.i('price')))),
                  Col(
                    'Stock',
                    (r) => r.i('stock'),
                    numeric: true,
                    cell: (r) {
                      final low = r.i('stock') <= r.i('low_stock_at');
                      return Text(
                        '${r.i('stock')}${low ? '  ⚠ low' : ''}',
                        style: TextStyle(
                          color: low ? FixitColors.error : null,
                          fontWeight: low ? FontWeight.w700 : null,
                        ),
                      );
                    },
                  ),
                  Col('Listed', (r) => r.b('active') ? 'Yes' : 'No', flex: 1),
                ],
              ),
            )
          else
            AdminTable(
              rows: orders,
              csvName: 'orders',
              selectedId: _order,
              onTap: (o) => setState(() => _order = o.id),
              filters: [
                (label: 'Open', test: (o) => const {'placed', 'packed', 'out_for_delivery'}.contains(o.s('status'))),
                (label: 'Delivered', test: (o) => o.s('status') == 'delivered'),
              ],
              columns: [
                Col('Order', (r) => r.s('ref')),
                Col('Customer', (r) => r.o('profiles').s('full_name'), flex: 3),
                Col('Placed', (r) => r.t('created_at'), cell: (r) => Text(fmtDateTime(r.t('created_at'))), flex: 3),
                Col('Items', (r) => r.l('order_items').length, numeric: true, flex: 1),
                Col('Total', (r) => r.i('total'), numeric: true, cell: (r) => Text(npr(r.i('total')))),
                Col('Payment', (r) => titleCase(r.s('payment_method'))),
                Col('Status', (r) => r.s('status'), cell: (r) => Chipish(r.s('status'))),
              ],
            ),
        ],
      ),
      detail: !_orders || order == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Panel(
                  title: order.s('ref'),
                  trailing: Chipish(order.s('status')),
                  child: Column(
                    children: [
                      Kv('Customer', '${order.o('profiles').s('full_name')} · ${order.o('profiles').s('phone')}'),
                      for (final i in order.l('order_items'))
                        Kv('${i.i('qty')} × ${i.s('name')}', npr(i.i('qty') * i.i('unit_price'))),
                      Kv('Subtotal', npr(order.i('subtotal'))),
                      Kv('Delivery', npr(order.i('delivery_fee'))),
                      Kv('Discount / points', '${npr(order.i('discount'))} / ${order.i('points_redeemed')} pts'),
                      Kv('Total', npr(order.i('total')), bold: true),
                      Kv('Payment', titleCase(order.s('payment_method'))),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Panel(
                  title: 'Update status',
                  subtitle: 'The customer is notified; points are added on delivery',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in ['packed', 'out_for_delivery', 'delivered', 'cancelled'])
                        OutlinedButton(
                          onPressed:
                              order.s('status') == s || const {'delivered', 'cancelled'}.contains(order.s('status'))
                              ? null
                              : () => act(
                                  context,
                                  ref,
                                  () => ref.read(adminApiProvider).update('orders', {'status': s}, 'id', order.id),
                                  done: 'Order marked ${titleCase(s)}',
                                  invalidate: [ordersAdminProvider],
                                ),
                          child: Text(titleCase(s)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------- rewards/promos --

class RewardsSection extends ConsumerWidget {
  const RewardsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final api = ref.read(adminApiProvider);

    Future<void> editRule(J r) async {
      final v = await editDialog(
        context,
        title: titleCase(r.s('key')),
        fields: [
          field('points', 'Points', r['points'], number: true),
          field('per_amount', 'Per NPR amount (blank = flat)', r['per_amount'], number: true),
        ],
      );
      if (v == null || !context.mounted) return;
      await act(
        context,
        ref,
        () => api.update(
          'reward_rules',
          {'points': _int(v['points']), 'per_amount': _int(v['per_amount'])},
          'key',
          r.s('key'),
        ),
        done: 'Rule saved',
        invalidate: [rewardRulesProvider],
      );
    }

    Future<void> editPromo(J? p) async {
      final v = await editDialog(
        context,
        title: p == null ? 'New promo code' : 'Edit ${p.s('code')}',
        fields: [
          field('code', 'Code (UPPERCASE)', p?['code']),
          field('kind', 'Kind: percent or fixed', p?['kind'] ?? 'percent'),
          field('amount', 'Amount (% or NPR)', p?['amount'], number: true),
          field('max_discount', 'Max discount NPR (optional)', p?['max_discount'], number: true),
          field('usage_limit', 'Usage limit (optional)', p?['usage_limit'], number: true),
          field('expires_at', 'Expires (YYYY-MM-DD, optional)', p?.t('expires_at')?.toIso8601String().substring(0, 10)),
        ],
        switches: [(key: 'active', label: 'Active', value: p?.b('active') ?? true)],
      );
      if (v == null || !context.mounted) return;
      await act(
        context,
        ref,
        () => api.upsert('promo_codes', {
          'code': v['code']!.toUpperCase(),
          'kind': v['kind'] == 'fixed' ? 'fixed' : 'percent',
          'amount': _int(v['amount']),
          'max_discount': _int(v['max_discount']),
          'usage_limit': _int(v['usage_limit']),
          'expires_at': _txt(v['expires_at']),
          'active': v['active'] == 'true',
        }, onConflict: 'code'),
        done: 'Promo saved',
        invalidate: [promosProvider],
      );
    }

    Future<void> editReward(J? r) async {
      final v = await editDialog(
        context,
        title: r == null ? 'New reward' : 'Edit reward',
        fields: [
          field('title', 'Title', r?['title']),
          field('title_ne', 'Title (Nepali)', r?['title_ne']),
          field('description', 'Description', r?['description']),
          field('kind', 'Use on: booking or store', r?['kind'] ?? 'booking'),
          field('value', 'Value (NPR off)', r?['value'], number: true),
          field('points_cost', 'Points cost', r?['points_cost'], number: true),
          field('min_tier', 'Minimum tier (blank, silver or gold)', r?['min_tier']),
          field('sort_order', 'Order', r?['sort_order'] ?? 0, number: true),
        ],
        switches: [(key: 'active', label: 'Active', value: r?.b('active') ?? true)],
      );
      if (v == null || !context.mounted) return;
      await act(
        context,
        ref,
        () => api.upsert('reward_catalog', {
          'id': ?r?['id'],
          'title': v['title'],
          'title_ne': _txt(v['title_ne']),
          'description': _txt(v['description']),
          'kind': v['kind'] == 'store' ? 'store' : 'booking',
          'value': _int(v['value']),
          'points_cost': _int(v['points_cost']),
          'min_tier': _txt(v['min_tier']),
          'sort_order': _int(v['sort_order']) ?? 0,
          'active': v['active'] == 'true',
        }),
        done: 'Reward saved',
        invalidate: [rewardCatalogAdminProvider],
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader('Rewards & promotions', 'Point rules and tiers, vouchers and promo codes.'),
          Panel(
            title: 'Point rules and tiers',
            child: AsyncView<List<J>>(
              value: ref.watch(rewardRulesProvider),
              onRetry: () => ref.invalidate(rewardRulesProvider),
              data: (rules) => Column(
                children: [
                  for (final r in rules)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(titleCase(r.s('key'))),
                      subtitle: Text(r.s('description')),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            r.has('per_amount')
                                ? '${r.i('points')} pt / NPR ${r.i('per_amount')}'
                                : '${r.i('points')} pts',
                          ),
                          IconButton(
                            tooltip: 'Edit',
                            onPressed: () => editRule(r),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Panel(
            title: 'Promo codes',
            child: AdminTable(
              rows: ref.watch(promosProvider).value ?? const [],
              csvName: 'promo-codes',
              idOf: (r) => r.s('code'),
              onTap: editPromo,
              actions: [
                FilledButton.tonalIcon(
                  onPressed: () => editPromo(null),
                  icon: const Icon(Icons.add),
                  label: const Text('Promo'),
                ),
              ],
              columns: [
                Col('Code', (r) => r.s('code')),
                Col('Discount', (r) => r.s('kind') == 'percent' ? '${r.i('amount')}%' : npr(r.i('amount'))),
                Col('Max', (r) => r['max_discount'], numeric: true),
                Col('Used', (r) => '${r.i('used_count')} / ${r['usage_limit'] ?? '∞'}'),
                Col('Expires', (r) => r.t('expires_at'), cell: (r) => Text(fmtDate(r.t('expires_at')))),
                Col(
                  'Active',
                  (r) => r.b('active') ? 'Yes' : 'No',
                  cell: (r) => Chipish(r.b('active') ? 'active' : 'off'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Panel(
            title: 'Reward vouchers',
            child: AdminTable(
              rows: ref.watch(rewardCatalogAdminProvider).value ?? const [],
              csvName: 'reward-catalog',
              onTap: editReward,
              idOf: (r) => r.s('id'),
              actions: [
                FilledButton.tonalIcon(
                  onPressed: () => editReward(null),
                  icon: const Icon(Icons.add),
                  label: const Text('Reward'),
                ),
              ],
              columns: [
                Col('Reward', (r) => r.s('title'), flex: 4),
                Col('Use on', (r) => titleCase(r.s('kind'))),
                Col('Value', (r) => r.i('value'), numeric: true, cell: (r) => Text(npr(r.i('value')))),
                Col('Cost', (r) => r.i('points_cost'), numeric: true, cell: (r) => Text('${r.i('points_cost')} pts')),
                Col('Tier', (r) => r.s('min_tier', 'any')),
                Col(
                  'Active',
                  (r) => r.b('active') ? 'Yes' : 'No',
                  cell: (r) => Chipish(r.b('active') ? 'active' : 'off'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- payouts --

class PayoutsSection extends ConsumerWidget {
  const PayoutsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView<J>(
      value: ref.watch(payoutsProvider),
      onRetry: () => ref.invalidate(payoutsProvider),
      data: (d) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader('Payouts', 'What each independent professional is owed (mock "mark as paid").'),
            Panel(
              title: 'Due now',
              subtitle: 'Total ${npr(d.l('due').fold<int>(0, (s, x) => s + x.i('net')))}',
              child: AdminTable(
                rows: d.l('due'),
                csvName: 'payouts-due',
                idOf: (r) => r.s('pro_id'),
                columns: [
                  Col('Professional', (r) => r.s('name'), flex: 3),
                  Col('Since', (r) => r.s('since', 'first job')),
                  Col('Jobs', (r) => r.i('jobs'), numeric: true, flex: 1),
                  Col('Gross', (r) => r.i('gross'), numeric: true, cell: (r) => Text(npr(r.i('gross')))),
                  Col('Commission', (r) => r.i('commission'), numeric: true, cell: (r) => Text(npr(r.i('commission')))),
                  Col(
                    'Net owed',
                    (r) => r.i('net'),
                    numeric: true,
                    cell: (r) => Text(npr(r.i('net')), style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  Col(
                    '',
                    (r) => null,
                    flex: 2,
                    cell: (r) => FilledButton(
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text('Pay ${r.s('name')} ${npr(r.i('net'))}?'),
                            content: const Text(
                              'This is a mock payout: it records the payment and notifies the professional.',
                            ),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                              FilledButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Mark as paid'),
                              ),
                            ],
                          ),
                        );
                        if (ok != true || !context.mounted) return;
                        await act(
                          context,
                          ref,
                          () => ref.read(adminApiProvider).rpc('admin_mark_paid', {'p_pro': r.s('pro_id')}),
                          done: 'Payout recorded',
                          invalidate: [payoutsProvider],
                        );
                      },
                      child: const Text('Mark as paid'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Panel(
              title: 'History',
              child: AdminTable(
                rows: d.l('history'),
                csvName: 'payout-history',
                columns: [
                  Col('Professional', (r) => r.s('name'), flex: 3),
                  Col('Period', (r) => '${r.s('period_start')} → ${r.s('period_end')}', flex: 3),
                  Col('Net', (r) => r.i('net'), numeric: true, cell: (r) => Text(npr(r.i('net')))),
                  Col('Paid', (r) => r.t('paid_at'), cell: (r) => Text(fmtDate(r.t('paid_at')))),
                  Col('By', (r) => r.s('paid_by_name', '—')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
