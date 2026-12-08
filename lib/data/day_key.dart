/// Clips are filed under a local calendar day, stored as `YYYY-MM-DD` text.
///
/// Text (not a timestamp) so a clip recorded at 23:59 never drifts to another
/// day through time-zone or DST conversion, and so range queries are plain
/// string comparisons.
library;

String _two(int n) => n.toString().padLeft(2, '0');

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

/// Parses a day key; returns null when it is not a valid `YYYY-MM-DD` date.
DateTime? tryParseDayKey(String key) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(key);
  if (m == null) return null;
  final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
  final date = DateTime(y, mo, d);
  if (date.year != y || date.month != mo || date.day != d) return null;
  return date;
}

DateTime parseDayKey(String key) =>
    tryParseDayKey(key) ?? (throw FormatException('Not a day key', key));

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Adds calendar days; safe across DST changes, unlike `add(Duration(days:))`.
DateTime addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

DateTime monthOf(DateTime d) => DateTime(d.year, d.month);

DateTime addMonths(DateTime month, int n) =>
    DateTime(month.year, month.month + n);

int daysInMonth(DateTime month) => DateTime(month.year, month.month + 1, 0).day;

/// The 6×7 grid of days shown for [month], weeks starting on Monday.
List<DateTime> monthGridDays(DateTime month) {
  final first = DateTime(month.year, month.month);
  final start = addDays(first, -(first.weekday - DateTime.monday));
  return [for (var i = 0; i < 42; i++) addDays(start, i)];
}
