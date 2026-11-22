import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NepalPhone', () {
    test('accepts 98/97 mobiles with or without +977', () {
      for (final n in [
        '9841234567',
        '9712345678',
        '+977 984-123-4567',
        '009779801234567',
        '9779801234567',
      ]) {
        expect(NepalPhone.isValidMobile(n), isTrue, reason: n);
      }
    });

    test('rejects landlines, short numbers and other prefixes', () {
      for (final n in ['014412345', '984123456', '98412345678', '9612345678', 'abcdefghij', '']) {
        expect(NepalPhone.isValidMobile(n), isFalse, reason: n);
      }
    });

    test('toE164 adds +977', () {
      expect(NepalPhone.toE164('984 123 4567'), '+9779841234567');
      expect(NepalPhone.toE164('123'), isNull);
    });
  });

  group('Npr', () {
    test('uses South Asian grouping', () {
      expect(Npr.group(0), '0');
      expect(Npr.group(999), '999');
      expect(Npr.group(1000), '1,000');
      expect(Npr.group(125000), '1,25,000');
      expect(Npr.group(12345678), '1,23,45,678');
      expect(Npr.group(-1500), '-1,500');
    });

    test('formats with the rupee sign and optional Nepali digits', () {
      expect(Npr.format(125000), 'रु 1,25,000');
      expect(Npr.format(1500, nepaliDigits: true), 'रु १,५००');
      expect(Npr.range(800, 1500), 'रु 800 – 1,500');
    });
  });

  group('BookingStatus transitions', () {
    test('happy path is allowed in order', () {
      const path = [
        BookingStatus.requested,
        BookingStatus.accepted,
        BookingStatus.onTheWay,
        BookingStatus.arrived,
        BookingStatus.inProgress,
        BookingStatus.completed,
        BookingStatus.closed,
      ];
      for (var i = 0; i < path.length - 1; i++) {
        expect(
          path[i].canTransitionTo(path[i + 1]),
          isTrue,
          reason: '${path[i]} -> ${path[i + 1]}',
        );
      }
    });

    test('Fixit Team fallback paths are allowed', () {
      expect(BookingStatus.requested.canTransitionTo(BookingStatus.awaitingDispatch), isTrue);
      expect(BookingStatus.expired.canTransitionTo(BookingStatus.awaitingDispatch), isTrue);
      expect(BookingStatus.accepted.canTransitionTo(BookingStatus.awaitingDispatch), isTrue);
      expect(BookingStatus.awaitingDispatch.canTransitionTo(BookingStatus.accepted), isTrue);
    });

    test('skipping steps or leaving terminal states is rejected', () {
      expect(BookingStatus.requested.canTransitionTo(BookingStatus.completed), isFalse);
      expect(BookingStatus.accepted.canTransitionTo(BookingStatus.inProgress), isFalse);
      expect(BookingStatus.inProgress.canTransitionTo(BookingStatus.cancelledByCustomer), isFalse);
      expect(BookingStatus.closed.isTerminal, isTrue);
      expect(BookingStatus.cancelledByCustomer.isTerminal, isTrue);
    });

    test('every status has a transition entry', () {
      for (final s in BookingStatus.values) {
        expect(() => s.canTransitionTo(BookingStatus.closed), returnsNormally);
      }
    });
  });

  group('Profile JSON', () {
    test('parses snake_case rows from Postgres', () {
      final p = Profile.fromJson({
        'id': 'u1',
        'role': 'super_admin',
        'full_name': 'Sita Sharma',
        'language': 'ne',
        'status': 'active',
        'onboarded_at': '2026-11-01T10:00:00Z',
      });
      expect(p.role, UserRole.superAdmin);
      expect(p.role.isStaff, isTrue);
      expect(p.firstName, 'Sita');
      expect(p.isOnboarded, isTrue);
    });
  });
}
