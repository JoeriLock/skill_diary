import 'package:flutter_test/flutter_test.dart';
import 'package:practice_diary/data/day_key.dart';

void main() {
  test('round-trips day keys', () {
    expect(dayKey(DateTime(2026, 3, 7, 23, 59)), '2026-03-07');
    expect(parseDayKey('2026-03-07'), DateTime(2026, 3, 7));
  });

  test('rejects invalid keys', () {
    expect(tryParseDayKey('2026-02-30'), isNull);
    expect(tryParseDayKey('2026-2-3'), isNull);
    expect(tryParseDayKey('nope'), isNull);
  });

  test('addDays keeps midnight across DST', () {
    // Europe switches to summer time on the last Sunday of March.
    expect(addDays(DateTime(2026, 3, 28), 2), DateTime(2026, 3, 30));
    expect(addDays(DateTime(2026, 1, 1), -7), DateTime(2025, 12, 25));
  });

  test('month grid starts on Monday and covers the month', () {
    final grid = monthGridDays(DateTime(2026, 12));
    expect(grid, hasLength(42));
    expect(grid.first, DateTime(2026, 11, 30)); // Dec 1 2026 is a Tuesday
    expect(grid.first.weekday, DateTime.monday);
    expect(grid, contains(DateTime(2026, 12, 31)));
  });
}
