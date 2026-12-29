/// Amounts in the Indian style: 125000 becomes "1,25,000".
extension AmountFormat on int {
  String get grouped {
    final digits = abs().toString();
    final sign = this < 0 ? '-' : '';
    if (digits.length <= 3) return '$sign$digits';
    final head = digits
        .substring(0, digits.length - 3)
        .replaceAllMapped(RegExp(r'\B(?=(\d{2})+$)'), (_) => ',');
    return '$sign$head,${digits.substring(digits.length - 3)}';
  }

  String get rupees => '₹$grouped';
}

extension DateFormat on DateTime {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// "8 Jan"
  String get dayMonth => '$day ${_months[month - 1]}';

  /// "8 Jan 2027"
  String get readable => '$dayMonth $year';

  /// "8 Jan 2027, 2:32 PM"
  String get withTime {
    final clock = '${(hour + 11) % 12 + 1}:${'$minute'.padLeft(2, '0')}';
    return '$readable, $clock ${hour < 12 ? 'AM' : 'PM'}';
  }

  /// "4 Jan’27", as on the website.
  String get short => '$dayMonth’${'${year % 100}'.padLeft(2, '0')}';

  String get weekdayName => const [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', //
    'Friday', 'Saturday', 'Sunday',
  ][weekday - 1];

  DateTime get dateOnly => DateTime(year, month, day);

  /// Adds calendar days, unaffected by daylight-saving changes.
  DateTime addDays(int days) => DateTime(year, month, day + days);

  /// Whole calendar days from this date to [other].
  int daysUntil(DateTime other) => DateTime.utc(
    other.year,
    other.month,
    other.day,
  ).difference(DateTime.utc(year, month, day)).inDays;
}

/// "1 night", "3 nights".
String plural(int count, String word, [String? many]) =>
    '$count ${count == 1 ? word : many ?? '${word}s'}';

String guestLabel(int adults, int children) => [
  plural(adults, 'adult'),
  if (children > 0) plural(children, 'child', 'children'),
].join(', ');

/// "7–10 Jan", or "30 Jan – 2 Feb" across months.
String dateRange(DateTime start, DateTime end) =>
    start.month == end.month && start.year == end.year
    ? '${start.day}–${end.dayMonth}'
    : '${start.dayMonth} – ${end.dayMonth}';
