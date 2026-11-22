/// Formats Nepali rupee amounts with South Asian digit grouping:
/// the last three digits, then groups of two (1,25,000 not 125,000).
abstract final class Npr {
  static const _devanagariDigits = ['०', '१', '२', '३', '४', '५', '६', '७', '८', '९'];

  /// Groups an integer: 125000 -> "1,25,000".
  static String group(int value) {
    final negative = value < 0;
    final digits = value.abs().toString();
    if (digits.length <= 3) return negative ? '-$digits' : digits;

    final last3 = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    final grouped = '${parts.join(',')},$last3';
    return negative ? '-$grouped' : grouped;
  }

  /// "रु 1,25,000". When [nepaliDigits] is true: "रु १,२५,०००".
  static String format(num amount, {bool nepaliDigits = false}) {
    final text = 'रु ${group(amount.round())}';
    return nepaliDigits ? toNepaliDigits(text) : text;
  }

  /// "रु 1,500 – 2,500" for a price range.
  static String range(num min, num max, {bool nepaliDigits = false}) {
    final text = 'रु ${group(min.round())} – ${group(max.round())}';
    return nepaliDigits ? toNepaliDigits(text) : text;
  }

  static String toNepaliDigits(String text) =>
      text.replaceAllMapped(RegExp(r'\d'), (m) => _devanagariDigits[int.parse(m[0]!)]);
}
