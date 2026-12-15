import 'package:apply_track/features/proposals/domain/calendar_date.dart';

const List<String> _months = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// `1234.5` -> `$1,234.50`, `1200.0` -> `$1,200`.
/// The server stores a number only, so the currency sign is a display choice.
String formatBudget(double value) {
  final whole = value == value.roundToDouble();
  final parts = value.toStringAsFixed(whole ? 0 : 2).split('.');
  final digits = parts.first;
  final out = StringBuffer(r'$');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      out.write(',');
    }
    out.write(digits[i]);
  }
  if (parts.length > 1) {
    out
      ..write('.')
      ..write(parts[1]);
  }
  return out.toString();
}

/// `2026-12-31` -> `31 Dec 2026`. No locale, so it looks the same everywhere.
String formatCalendarDate(CalendarDate date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';

/// The budget as text for an input: `1500` or `1234.50`. No sign, no commas.
String formatBudgetInput(double value) {
  final whole = value == value.roundToDouble();
  return value.toStringAsFixed(whole ? 0 : 2);
}

/// The win rate (0.0 to 1.0) as a whole percent.
///
/// It rounds to the nearest number. But 0 and 100 are only for a real 0 or
/// a real 1: 199 won and 1 lost gives 99, not 100.
int winRatePercent(double rate) {
  final percent = (rate * 100).round();
  if (rate <= 0 || rate >= 1) {
    return percent;
  }
  if (percent < 1) {
    return 1;
  }
  if (percent > 99) {
    return 99;
  }
  return percent;
}

/// `0.75` -> `75%`. Null (nothing decided yet) gives a dash.
String formatWinRate(double? rate) =>
    rate == null ? '\u2014' : '${winRatePercent(rate)}%';

/// The text a screen reader says: `Win rate 75 percent`, or
/// `No win rate yet` when nothing is decided.
String winRateLabel(double? rate) => rate == null
    ? 'No win rate yet'
    : 'Win rate ${winRatePercent(rate)} percent';
