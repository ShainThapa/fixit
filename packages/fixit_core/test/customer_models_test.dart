import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  RewardsSummary summary(List<int> points) => RewardsSummary(
    ledger: [for (final p in points) LedgerEntry(points: p, reason: 'x', at: DateTime(2026))],
    rules: const [
      RewardRule(key: 'tier_silver', points: 500),
      RewardRule(key: 'tier_gold', points: 1500),
    ],
  );

  group('RewardsSummary', () {
    test('balance sums the ledger; tiers follow lifetime earned', () {
      final s = summary([400, 200, -300]);
      expect(s.balance, 300);
      expect(s.lifetimeEarned, 600);
      expect(s.tier, RewardTier.silver, reason: 'spending does not drop a tier');
      expect(s.nextTier, RewardTier.gold);
      expect(s.pointsToNextTier, 900);
      expect(s.tierProgress, closeTo(0.1, 0.001));
    });

    test('gold is the top tier', () {
      final s = summary([2000]);
      expect(s.tier, RewardTier.gold);
      expect(s.nextTier, isNull);
      expect(s.tierProgress, 1);
    });
  });

  group('ServiceRecord warranty', () {
    ServiceRecord record(DateTime expires, {List<WarrantyClaim> claims = const []}) => ServiceRecord(
      id: 'r',
      bookingId: 'b',
      bookingRef: 'BK-1',
      invoiceNo: 'FX-2026-000001',
      serviceId: 1,
      serviceName: 'Leaking tap',
      categoryId: 1,
      categoryIcon: 'plumbing',
      categoryName: 'Plumbing',
      pro: const ProCard(id: 'p', fullName: 'Ram'),
      completedAt: DateTime(2026, 11, 1),
      warrantyExpiresAt: expires,
      total: 600,
      claims: claims,
    );
    final now = DateTime(2026, 11, 23, 12);

    test('days left rounds up and stops at zero', () {
      expect(record(DateTime(2026, 11, 24, 6)).warrantyDaysLeft(now), 1);
      expect(record(DateTime(2026, 12, 3, 12)).warrantyDaysLeft(now), 10);
      expect(record(DateTime(2026, 11, 20)).warrantyDaysLeft(now), 0);
    });

    test('a claim is allowed only while active and with no open claim', () {
      expect(record(DateTime(2026, 12, 1)).canClaim(now), isTrue);
      expect(record(DateTime(2026, 11, 1)).canClaim(now), isFalse);
      const open = WarrantyClaim(id: 'c', status: ClaimStatus.submitted, description: 'leak');
      const done = WarrantyClaim(id: 'd', status: ClaimStatus.resolved, description: 'leak');
      expect(record(DateTime(2026, 12, 1), claims: [open]).canClaim(now), isFalse);
      expect(record(DateTime(2026, 12, 1), claims: [done]).canClaim(now), isTrue);
    });
  });

  test('promo discount matches place_order(): percent, cap, never above subtotal', () {
    const pct = PromoCode(code: 'FIXIT10', percent: true, amount: 10, maxDiscount: 300);
    expect(pct.discountFor(2000), 200);
    expect(pct.discountFor(5000), 300);
    const fixed = PromoCode(code: 'WELCOME100', percent: false, amount: 100);
    expect(fixed.discountFor(80), 80);
  });

  test('booking tabs and allowed actions follow the status', () {
    Booking b(BookingStatus s) => Booking(
      id: 'b',
      ref: 'BK-1',
      status: s,
      serviceId: 1,
      serviceName: 'x',
      categoryId: 1,
      categoryIcon: '',
      categoryName: 'x',
      scheduledStart: DateTime(2026),
      scheduledEnd: DateTime(2026),
    );
    expect(b(BookingStatus.onTheWay).tab, BookingTab.active);
    expect(b(BookingStatus.awaitingDispatch).tab, BookingTab.upcoming);
    expect(b(BookingStatus.completed).tab, BookingTab.past);
    expect(b(BookingStatus.cancelledByCustomer).tab, BookingTab.cancelled);
    expect(b(BookingStatus.requested).cancelHasFee, isFalse, reason: 'free until accepted');
    expect(b(BookingStatus.accepted).cancelHasFee, isTrue);
    expect(b(BookingStatus.inProgress).canCancel, isFalse);
    expect(b(BookingStatus.onTheWay).canTrack, isTrue);
    expect(b(BookingStatus.arrived).canReschedule, isFalse);
  });

  test('maintenance suggestion counts whole months', () {
    final s = MaintenanceSuggestion(
      serviceId: 1,
      categoryId: 1,
      serviceName: 'Water tank cleaning',
      lastDone: DateTime(2025, 12, 28),
      dueAt: DateTime(2026, 6, 28),
      intervalMonths: 6,
    );
    expect(s.monthsAgo(DateTime(2026, 11, 23)), 10);
    expect(s.monthsAgo(DateTime(2026, 11, 28)), 11);
  });

  test('pro card parses both badge shapes from the API', () {
    final a = ProCard.fromJson({
      'id': 'p',
      'full_name': 'Ram Thapa',
      'badges': ['id_verified', 'police_cleared'],
    });
    expect(a.badges.map((b) => b.type), [BadgeType.idVerified, BadgeType.policeCleared]);
    final b = ProCard.fromJson({
      'id': 'p',
      'full_name': 'Ram Thapa',
      'pro_type': 'fixit_team',
      'badges': [
        {'badge': 'trade_certified', 'checked_at': '2026-08-01T10:00:00Z', 'reference_no': null},
      ],
    });
    expect(b.isFixitTeam, isTrue);
    expect(b.badges.single.checkedAt, isNotNull);
    expect(b.initials, 'RT');
  });
}
