import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../../home/presentation/home_widgets.dart';
import 'booking_widgets.dart';

/// My Bookings (Figma): In progress · Upcoming · Completed · Cancelled,
/// with a link to all service records and the household history.
class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  BookingTab? _tab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bookings = ref.watch(myBookingsProvider);
    final all = bookings.value ?? const <Booking>[];
    int count(BookingTab t) => all.where((b) => b.tab == t).length;
    final openCount = count(BookingTab.active) + count(BookingTab.upcoming);
    final tab =
        _tab ??
        (count(BookingTab.active) > 0
            ? BookingTab.active
            : count(BookingTab.upcoming) > 0
            ? BookingTab.upcoming
            : BookingTab.past);
    final list = all.where((b) => b.tab == tab).toList();
    if (tab == BookingTab.upcoming) list.sort((a, b) => a.scheduledStart.compareTo(b.scheduledStart));

    final tabs = [
      (BookingTab.active, l10n.tabInProgress),
      (BookingTab.upcoming, l10n.tabUpcoming),
      (BookingTab.past, l10n.tabCompleted),
      (BookingTab.cancelled, l10n.tabCancelled),
    ];

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref
              ..invalidate(myRecordsProvider)
              ..invalidate(myBookingsProvider);
            await ref.read(myBookingsProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              const GreetingHeader(actions: [NotificationBell()]),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.myBookings,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                        Text(
                          l10n.myBookingsBody,
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  if (openCount > 0)
                    StatusPill(label: l10n.activeTasks(openCount), foreground: const Color(0xFF3B5BA9)),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final (t, label) in tabs)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: tab == t,
                          onSelected: (_) => setState(() => _tab = t),
                          showCheckmark: false,
                          shape: const StadiumBorder(),
                          selectedColor: FixitColors.ink,
                          labelStyle: TextStyle(color: tab == t ? Colors.white : null, fontWeight: FontWeight.w600),
                          label: Text('$label  ${context.digits(count(t))}'),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              switch (bookings) {
                AsyncData() when list.isEmpty => EmptyState(
                  icon: Icons.event_available_outlined,
                  title: switch (tab) {
                    BookingTab.active => l10n.noActiveBookings,
                    BookingTab.upcoming => l10n.noUpcomingBookings,
                    BookingTab.past => l10n.noPastBookings,
                    BookingTab.cancelled => l10n.noCancelledBookings,
                  },
                  action: tab == BookingTab.cancelled ? null : l10n.bookService,
                  onAction: () => context.go(Routes.home),
                ),
                AsyncData() => Column(
                  children: [
                    for (final b in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: BookingCard(booking: b),
                      ),
                  ],
                ),
                AsyncError(:final error) => ErrorRetry(error: error, onRetry: () => ref.invalidate(myBookingsProvider)),
                _ => const SkeletonList(count: 2, height: 220),
              },
              const SizedBox(height: 8),
              SectionTitle(
                title: l10n.completedWarranties,
                action: l10n.allRecords,
                onAction: () => context.push(Routes.records),
              ),
              const SizedBox(height: 8),
              FixitCard(
                color: FixitPalette.of(context).panel,
                onTap: () => context.push(Routes.householdHistory),
                child: Row(
                  children: [
                    const IconTile(icon: Icons.home_work_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.householdHistory,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(l10n.householdHistoryBody, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
