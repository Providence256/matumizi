import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/features/overview/application/reports_service.dart';
import 'package:matumizi/src/features/overview/presentation/overview_providers.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  DateTime selected() => container.read(selectedMonthProvider);
  SelectedMonthController controller() =>
      container.read(selectedMonthProvider.notifier);

  test('starts on the current month', () {
    expect(selected(), currentMonth());
  });

  test('goes back, and keeps the first day of the month', () {
    controller().select(DateTime(2025, 3, 17));
    expect(selected(), DateTime(2025, 3));
  });

  test('never goes past the current month', () {
    final now = currentMonth();
    controller().select(DateTime(now.year, now.month + 3));
    expect(selected(), now);
  });
}
