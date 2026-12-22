import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/utils/time_of_day_x.dart';

void main() {
  final now = DateTime(2026, 12, 18, 14, 35, 12);

  test('a new date gets the current time, not midnight', () {
    expect(
      pickedDay(DateTime(2026, 12, 16), now: now),
      DateTime(2026, 12, 16, 14, 35),
    );
  });

  test('editing keeps the time the transaction had', () {
    expect(
      pickedDay(
        DateTime(2026, 12, 10),
        previous: DateTime(2026, 12, 12, 9, 5),
        now: now,
      ),
      DateTime(2026, 12, 10, 9, 5),
    );
  });

  test('a bare day before (midnight) is not a time to keep', () {
    expect(
      pickedDay(
        DateTime(2026, 12, 10),
        previous: DateTime(2026, 12, 12),
        now: now,
      ),
      DateTime(2026, 12, 10, 14, 35),
    );
  });

  test('midnight means no known time', () {
    expect(DateTime(2026, 12, 12).hasTimeOfDay, isFalse);
    expect(DateTime(2026, 12, 12, 0, 1).hasTimeOfDay, isTrue);
  });
}
