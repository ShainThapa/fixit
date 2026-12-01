import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/offers.dart';
import '../../../common/format.dart';
import '../../../common/status_screens.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../../booking/booking_draft.dart';
import '../../bookings/presentation/booking_widgets.dart';
import '../../rewards/presentation/rewards_screen.dart';
import '../../store/presentation/shop_screen.dart';
import 'home_widgets.dart';

/// Customer home (Figma "Customer Home"): greeting + address, search,
/// offer banner, active booking, rewards, expiring warranties, services,
/// popular services and repair essentials.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final lang = context.lang;
    final now = DateTime.now();
    final bookings = ref.watch(myBookingsProvider).value ?? const <Booking>[];
    final records = ref.watch(myRecordsProvider).value ?? const <ServiceRecord>[];
    final rewards = ref.watch(rewardsSummaryProvider).value;
    final products = ref.watch(productsProvider).value ?? const <Product>[];
    final promo = ref.watch(activePromosProvider).value?.firstOrNull;

    // The booking to surface: in progress first, else the next upcoming.
    final active =
        bookings.where((b) => b.tab == BookingTab.active).firstOrNull ??
        (bookings.where((b) => b.tab == BookingTab.upcoming).toList()
              ..sort((a, b) => a.scheduledStart.compareTo(b.scheduledStart)))
            .firstOrNull;
    final expiring = records
        .where((r) => r.warrantyActive(now) && r.warrantyExpiresAt.difference(now).inDays < 7)
        .toList();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref
              ..invalidate(categoriesProvider)
              ..invalidate(myAddressesProvider)
              ..invalidate(myRecordsProvider)
              ..invalidate(rewardsSummaryProvider)
              ..invalidate(welcomeOfferProvider)
              ..invalidate(popularServicesProvider)
              ..invalidate(productsProvider)
              ..invalidate(myBookingsProvider);
            await ref.read(myBookingsProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              GreetingHeader(
                actions: [
                  CircleIconButton(
                    icon: Icons.search,
                    tooltip: l10n.search,
                    filled: true,
                    onPressed: () => context.push(Routes.search),
                  ),
                  const NotificationBell(),
                ],
              ),
              const WelcomeOfferCard(),
              const SizedBox(height: 16),
              TextField(
                readOnly: true,
                onTap: () => context.push(Routes.search),
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: const Icon(Icons.tune, size: 20),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(FixitRadius.control),
                    borderSide: const BorderSide(color: FixitColors.outlineSoft),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _OfferBanner(promo: promo),
              if (active != null) ...[const SizedBox(height: 16), _ActiveBookingCard(booking: active)],
              const SizedBox(height: 16),
              FixitCard(
                onTap: () => context.go(Routes.rewards),
                child: Row(
                  children: [
                    const IconTile(icon: Icons.stars_rounded),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                l10n.fixitRewards,
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              StatusPill(
                                label: l10n.rewardsPoints(rewards?.balance ?? 0),
                                foreground: FixitColors.onMint,
                                background: FixitColors.mint.withValues(alpha: 0.5),
                              ),
                            ],
                          ),
                          Text(
                            rewards == null
                                ? l10n.rewardsStrip
                                : '${tierLabel(context, rewards.tier)} · ${l10n.rewardsStrip}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(l10n.redeem, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
                    Icon(Icons.chevron_right, color: theme.colorScheme.primary),
                  ],
                ),
              ),
              if (expiring.isNotEmpty) ...[
                const SizedBox(height: 16),
                FixitCard(
                  color: FixitPalette.of(context).warningContainer,
                  borderColor: FixitPalette.of(context).warningBorder,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.shield_outlined, color: FixitPalette.of(context).warning),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.warrantiesExpiringTitle,
                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      for (final r in expiring)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(localized(r.serviceName, r.serviceNameNe, lang)),
                          subtitle: Text(l10n.warrantyEndsOn(context.longDate(r.warrantyExpiresAt))),
                          trailing: TextButton(
                            onPressed: () => context.push(r.canClaim(now) ? Routes.claim(r.id) : Routes.record(r.id)),
                            child: Text(r.canClaim(now) ? l10n.claim : l10n.view),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: FixitSpacing.lg),
              SectionTitle(
                title: l10n.categoriesTitle,
                action: l10n.seeAll,
                onAction: () => context.push(Routes.search),
              ),
              const SizedBox(height: FixitSpacing.sm),
              AsyncSection<List<Category>>(
                value: ref.watch(categoriesProvider),
                skeletonHeight: 180,
                onRetry: () => ref.invalidate(categoriesProvider),
                data: (categories) =>
                    categories.isEmpty ? Text(l10n.noCategories) : _CategoryGrid(categories: categories, lang: lang),
              ),
              _PopularServices(),
              if (products.isNotEmpty) ...[
                const SizedBox(height: FixitSpacing.lg),
                SectionTitle(
                  title: l10n.repairEssentials,
                  subtitle: l10n.repairEssentialsBody,
                  action: l10n.shopAll,
                  onAction: () => context.go(Routes.store),
                ),
                const SizedBox(height: FixitSpacing.sm),
                LayoutBuilder(
                  builder: (context, c) {
                    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
                    final columns = (c.maxWidth / (165 * scale)).floor().clamp(1, 4);
                    final width = (c.maxWidth - 12 * (columns - 1)) / columns;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final p in products.where((p) => p.inStock).take(4))
                          SizedBox(
                            height: 120 + 140 * scale,
                            child: ProductCard(product: p, width: width),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OfferBanner extends StatelessWidget {
  const _OfferBanner({required this.promo});
  final PromoCode? promo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = promo;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF0B7A55), Color(0xFF005437)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusPill(
            label: l10n.specialOffer,
            icon: Icons.bolt,
            foreground: FixitColors.mint,
            background: Colors.white.withValues(alpha: 0.12),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.offerTitle,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            p == null
                ? l10n.offerBody
                : l10n.offerPromo(p.code, p.percent ? '${context.digits(p.amount)}%' : context.npr(p.amount)),
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: FixitColors.ink, foregroundColor: Colors.white),
                onPressed: () => context.push(Routes.search),
                icon: const Icon(Icons.north_east, size: 16),
                label: Text(l10n.bookNow),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
                ),
                onPressed: () => context.go(Routes.store),
                child: Text(l10n.shopEssentials),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActiveBookingCard extends StatelessWidget {
  const _ActiveBookingCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final b = booking;
    return FixitCard(
      onTap: () => context.push(Routes.booking(b.id)),
      borderColor: FixitColors.primary.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  b.tab == BookingTab.active ? l10n.activeBooking : l10n.nextBooking,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              BookingStatusPill(status: b.status),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconTile(icon: categoryIcon(b.categoryIcon), size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localized(b.serviceName, b.serviceNameNe, context.lang),
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      [
                        context.window(b.scheduledStart, b.scheduledEnd),
                        if (b.pro != null) b.pro!.fullName,
                      ].join(' · '),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (b.canTrack) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => context.push(Routes.track(b.id)),
                icon: const Icon(Icons.near_me_outlined, size: 18),
                label: Text(l10n.liveTracking),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PopularServices extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final popular = ref.watch(popularServicesProvider).value ?? const <PopularService>[];
    if (popular.isEmpty) return const SizedBox.shrink();
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: FixitSpacing.lg),
        SectionTitle(
          title: l10n.popularServices,
          subtitle: l10n.popularServicesBody,
          action: l10n.seeAll,
          onAction: () => context.push(Routes.search),
        ),
        const SizedBox(height: FixitSpacing.sm),
        SizedBox(
          height: 120 + 120 * scale,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: popular.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final p = popular[i];
              return SizedBox(
                width: 220,
                child: FixitCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 96,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(colors: [Color(0xFFDCFCE7), Color(0xFFB9F2D6)]),
                        ),
                        child: Stack(
                          children: [
                            Center(child: Icon(categoryIcon(p.icon), size: 44, color: FixitColors.primary)),
                            if (p.rating != null) Positioned(right: 8, top: 8, child: RatingPill(rating: p.rating!)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.service.localizedName(context.lang),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      l10n.fromPrice(context.npr(p.service.priceMin)),
                                      style: theme.textTheme.labelLarge?.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  FilledButton(
                                    style: FilledButton.styleFrom(backgroundColor: FixitColors.primary),
                                    onPressed: () {
                                      ref.read(bookingDraftProvider.notifier).start(p.service);
                                      context.push(Routes.bookDescribe);
                                    },
                                    child: Text(l10n.book),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// 4-across round icon buttons (fewer columns when text is scaled up).
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories, required this.lang});
  final List<Category> categories;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final textScaler = MediaQuery.textScalerOf(context);
    final labelStyle = theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500, letterSpacing: 0.24);
    // Two label lines at the user's text size, so large text never overflows.
    final labelHeight = textScaler.scale(labelStyle?.fontSize ?? 12) * (labelStyle?.height ?? 1.34);
    const circle = 56.0;
    final tileHeight = circle + 6 + labelHeight * 2 + 4;
    return LayoutBuilder(
      builder: (context, constraints) {
        final minTileWidth = 76 * textScaler.scale(1).clamp(1.0, 2.0);
        final columns = (constraints.maxWidth / minTileWidth).floor().clamp(2, 6);
        return GridView(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: FixitSpacing.md,
            crossAxisSpacing: FixitSpacing.sm,
            mainAxisExtent: tileHeight,
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final c in categories)
              Semantics(
                button: true,
                child: InkWell(
                  onTap: () => context.push(Routes.book(c.id)),
                  borderRadius: BorderRadius.circular(FixitRadius.control),
                  child: Column(
                    children: [
                      Container(
                        width: circle,
                        height: circle,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: primary.withValues(alpha: 0.1),
                          border: Border.all(color: primary.withValues(alpha: 0.2)),
                        ),
                        child: Icon(categoryIcon(c.icon), size: 22, color: primary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        c.localizedName(lang),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
