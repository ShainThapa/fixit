// A small unit test to try out. Run it from packages/fixit_core with:
//   flutter test test/utils_edge_cases_test.dart
//
// Each test follows Arrange -> Act -> Assert:
//   1. set up the input, 2. call the function, 3. check the result with expect().
import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NepalPhone.normalize', () {
    test('strips spaces, dashes and brackets', () {
      // Arrange
      const input = '(984) 123-4567';

      // Act
      final result = NepalPhone.normalize(input);

      // Assert
      expect(result, '9841234567');
    });

    test('removes each kind of country-code prefix', () {
      expect(NepalPhone.normalize('+9779841234567'), '9841234567');
      expect(NepalPhone.normalize('009779841234567'), '9841234567');
      expect(NepalPhone.normalize('9779841234567'), '9841234567');
    });

    test('leaves a short number that starts with 977 alone', () {
      // "977..." is only treated as a country code when the number is
      // longer than 10 digits, so this is kept as-is (and is invalid).
      expect(NepalPhone.normalize('9771234'), '9771234');
      expect(NepalPhone.isValidMobile('9771234'), isFalse);
    });

    test('toE164 is null for numbers that are not Nepali mobiles', () {
      expect(NepalPhone.toE164('014412345'), isNull); // Kathmandu landline
      expect(NepalPhone.toE164('+1 415 555 0100'), isNull); // US number
    });
  });

  group('Npr', () {
    test('rounds decimals to the nearest rupee', () {
      expect(Npr.format(1499.4), 'रु 1,499');
      expect(Npr.format(1499.5), 'रु 1,500');
    });

    test('groups very large amounts in lakhs and crores', () {
      expect(Npr.group(100000), '1,00,000'); // 1 lakh
      expect(Npr.group(10000000), '1,00,00,000'); // 1 crore
    });

    test('negative amounts keep the minus sign with Nepali digits', () {
      expect(Npr.format(-2500, nepaliDigits: true), 'रु -२,५००');
    });

    test('price range can use Nepali digits', () {
      expect(Npr.range(800, 1500, nepaliDigits: true), 'रु ८०० – १,५००');
    });

    test('toNepaliDigits only touches digits', () {
      expect(Npr.toNepaliDigits('Job #42, 3 hrs'), 'Job #४२, ३ hrs');
    });
  });
}
