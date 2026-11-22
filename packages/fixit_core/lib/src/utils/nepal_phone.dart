/// Nepal mobile number helpers.
///
/// Mobile numbers are 10 digits starting with 97 or 98 (NTC and Ncell),
/// optionally written with the +977 country code.
abstract final class NepalPhone {
  static final _mobile = RegExp(r'^9[78]\d{8}$');

  /// Strips spaces, dashes and the +977 / 977 / 00977 prefix.
  static String normalize(String input) {
    var digits = input.replaceAll(RegExp(r'[\s\-()]'), '');
    for (final prefix in ['+977', '00977', '977']) {
      if (digits.startsWith(prefix) && digits.length > 10) {
        digits = digits.substring(prefix.length);
        break;
      }
    }
    return digits;
  }

  static bool isValidMobile(String input) => _mobile.hasMatch(normalize(input));

  /// E.164 form for storage, e.g. `+9779841234567`. Returns null if invalid.
  static String? toE164(String input) {
    final local = normalize(input);
    return _mobile.hasMatch(local) ? '+977$local' : null;
  }
}
