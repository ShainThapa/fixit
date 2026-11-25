import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  EarningJob job(DateTime at, int gross, int commission) => EarningJob(
    recordId: 'r$gross',
    bookingId: 'b$gross',
    invoiceNo: 'FX',
    completedAt: at,
    serviceName: 'x',
    gross: gross,
    commission: commission,
  );

  group('EarningsSummary', () {
    final today = DateTime(2026, 11, 23, 15);
    final s = EarningsSummary(
      jobs: [
        job(DateTime(2026, 11, 23, 10), 2000, 300),
        job(DateTime(2026, 11, 20, 10), 1000, 150),
        job(DateTime(2026, 10, 1, 10), 5000, 750),
      ],
      payouts: [
        Payout(
          periodStart: DateTime(2026, 9, 24),
          periodEnd: DateTime(2026, 10, 1),
          gross: 5000,
          commission: 750,
          net: 4250,
          paidAt: DateTime(2026, 10, 3),
        ),
      ],
    );

    test('net = gross − commission, per period', () {
      final week = s.between(today.subtract(const Duration(days: 6)), today);
      expect(EarningsSummary.grossOf(week), 3000);
      expect(EarningsSummary.netOf(week), 2550);
      expect(EarningsSummary.commissionOf(week), 450);
    });

    test('pending settlement excludes jobs covered by the last paid payout', () {
      expect(s.pendingSettlement(), 2550);
    });

    test('last seven days has one bar per day, oldest first', () {
      final days = s.lastSevenDays(today);
      expect(days, hasLength(7));
      expect(days.first.day, DateTime(2026, 11, 17));
      expect(days.last.net, 1700);
      expect(days[3].net, 850, reason: 'Nov 20');
    });
  });

  test('availability ranges round-trip to the SQL shape', () {
    final r = AvailabilityRange.fromJson({
      'weekday': 1,
      'start_time': '09:30:00',
      'end_time': '18:00:00',
      'max_bookings_day': 3,
    });
    expect(r.start, 570);
    expect(r.toJson(), {'weekday': 1, 'start': '09:30', 'end': '18:00', 'max': 3});
    expect(r.copyWith(end: 500).valid, isFalse);
  });

  test('job steps follow the status machine', () {
    ProJob j(BookingStatus s, {OfferStatus? offer, DateTime? expires}) => ProJob(
      id: 'j',
      ref: 'BK',
      status: s,
      serviceId: 1,
      serviceName: 'x',
      categoryIcon: '',
      categoryName: 'x',
      scheduledStart: DateTime(2026),
      scheduledEnd: DateTime(2026),
      customer: const CustomerCard(id: 'c', firstName: 'A'),
      offerStatus: offer,
      offerExpiresAt: expires,
    );
    final now = DateTime(2026, 11, 23, 12);
    expect(j(BookingStatus.accepted).nextStep, BookingStatus.onTheWay);
    expect(j(BookingStatus.inProgress).nextStep, BookingStatus.completed);
    expect(j(BookingStatus.completed).nextStep, isNull);
    expect(j(BookingStatus.onTheWay).canHandBack, isTrue);
    expect(j(BookingStatus.arrived).canHandBack, isFalse);
    expect(
      j(
        BookingStatus.requested,
        offer: OfferStatus.pending,
        expires: now.add(const Duration(minutes: 5)),
      ).isOpenRequest(now),
      isTrue,
    );
    expect(
      j(
        BookingStatus.requested,
        offer: OfferStatus.pending,
        expires: now.subtract(const Duration(minutes: 1)),
      ).isOpenRequest(now),
      isFalse,
    );
  });

  test('dashboard parses Fixit Team and verification state', () {
    final d = ProDashboard.fromJson({'pro_type': 'fixit_team', 'verification_status': 'needs_info', 'new_requests': 2});
    expect(d.isFixitTeam, isTrue);
    expect(d.approved, isFalse);
    expect(d.canSubmit, isTrue);
    expect(d.newRequests, 2);
  });
}
