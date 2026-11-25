import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:nepali_utils/nepali_utils.dart';

/// Display formatting that follows the app language: NPR with Nepali digit
/// grouping, AD dates with an optional Bikram Sambat (BS) label.
extension FixitFormat on BuildContext {
  String get lang => Localizations.localeOf(this).languageCode;
  bool get isNepali => lang == 'ne';

  /// "रु 1,25,000" (Nepali digits in Nepali).
  String npr(num amount) => Npr.format(amount, nepaliDigits: isNepali);

  String nprRange(num min, num max) => min == max ? npr(min) : Npr.range(min, max, nepaliDigits: isNepali);

  /// Plain number with Nepali digits when needed.
  String digits(Object n) => isNepali ? Npr.toNepaliDigits('$n') : '$n';

  /// "23 Nov"
  String shortDate(DateTime d) => DateFormat.MMMd(lang).format(d);

  /// "Mon, 23 Nov 2026"
  String longDate(DateTime d) => DateFormat.yMMMEd(lang).format(d);

  /// "3:00 PM"
  String time(DateTime d) => DateFormat.jm(lang).format(d);

  /// "Today", "Tomorrow" or "Wed, 25 Nov".
  String dayLabel(DateTime d, {DateTime? now}) {
    final today = DateUtils.dateOnly(now ?? DateTime.now());
    final diff = DateUtils.dateOnly(d).difference(today).inDays;
    if (diff == 0) return l10n.today;
    if (diff == 1) return l10n.tomorrow;
    if (diff == -1) return l10n.yesterday;
    return DateFormat.MMMEd(lang).format(d);
  }

  /// "Today, 3:00 PM – 5:00 PM"
  String window(DateTime start, DateTime end) => '${dayLabel(start)}, ${time(start)} – ${time(end)}';

  /// Bikram Sambat date, e.g. "8 Mangsir 2083" / "२०८३ मंसिर ८".
  String bs(DateTime d) {
    try {
      final language = isNepali ? Language.nepali : Language.english;
      return NepaliDateFormat.yMMMMd(language).format(d.toNepaliDateTime());
    } on Object {
      return '';
    }
  }
}
